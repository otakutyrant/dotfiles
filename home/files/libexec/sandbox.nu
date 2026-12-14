#!/usr/bin/env nu

# Isolate agents with Bubblewrap and look up their public GitHub token on the host.

# Check the literal origin on the host before any repository code runs.
# GitHub visibility identifies the remote; local changes remain untrusted.
def github-origin [repository: path] {
    let metadata = $repository | path join .git
    if ($metadata | path type) != dir {
        error make {
            msg: "Start the agent at the root of a GitHub clone with its own .git directory"
        }
    }
    let valid = (^"@git@" --git-dir $metadata rev-parse --git-dir | complete)
    let origin = (
        ^"@git@" config --file ($metadata | path join config) --no-includes --get-all remote.origin.url
        | complete
    )
    if $valid.exit_code != 0 or $origin.exit_code != 0 {
        error make {msg: "The checkout must have a GitHub origin"}
    }

    let matches = (
        $origin.stdout
        | str trim
        | parse --regex '^(?:https://github\.com/|git@github\.com:|ssh://git@github\.com/)(?<slug>[a-zA-Z0-9-]+/[a-zA-Z0-9_.-]+?)(?:\.git)?/?$'
    )
    if ($matches | length) != 1 {
        error make {msg: "The checkout must have a single github.com origin"}
    }
    $matches | get 0.slug
}

def verify-public [slug: string, token: string] {
    let response = (with-env {GH_TOKEN: $token, GH_PROMPT_DISABLED: "1"} {
        ^"@gh@" api --hostname github.com $"repos/($slug)" --jq '[.visibility, .full_name] | @tsv' | complete
    })
    let expected = $"public(char tab)($slug | str lowercase)"
    if ($response.exit_code != 0) or (($response.stdout | str trim | str lowercase) != $expected) {
        error make {msg: $"gh could not verify ($slug) as a public GitHub repository"}
    }
}

# Build the common Bubblewrap sandbox used by agent-specific launchers.
def --wrapped main [
    # Mount this agent state directory read-write inside the otherwise private home.
    --state-dir: string
    # Set this environment variable to the mounted state directory inside the sandbox.
    --state-env: string
    # Replace this relative state subdirectory with a private tmpfs for runtime sockets.
    --private-state-subdir: string
    # Use one mounted root for XDG config, data, cache, and state directories.
    --xdg-root: string
    # Do not expose the host's multi-user Nix daemon to the sandbox.
    --no-nix-daemon
    # Require a public GitHub origin except when testing from /var/empty.
    --verify-public
    # Mount isolated Antigravity state and provide its Gemini API key.
    --antigravity
    # Agent executable. This is required so the generic launcher never chooses an agent implicitly.
    command: string
    # Arguments and flags passed unchanged to the agent executable.
    ...command_args: string
] {
    let repository = pwd | path expand
    # /var/empty is the standalone smoke-test workspace. It has no Git
    # metadata and is mounted read-only so test runs cannot populate it.
    let empty_workspace = $repository == "/var/empty"
    let slug = if $verify_public and not $empty_workspace { github-origin $repository }
    let workspace_mount = if $empty_workspace { "--ro-bind" } else { "--bind" }
    let github_public = (^"@secretTool@" lookup service github role public-pr | complete)
    let github_token = $github_public.stdout | str trim
    if $github_public.exit_code != 0 or ($github_token | is-empty) {
        error make {
            msg: "Sandbox requires a GitHub public token in GNOME Keyring (service github, role public-pr)"
        }
    }

    if $slug != null {
        verify-public $slug $github_token
    }

    let host_home = $env.HOME | path expand
    let user_profile = $host_home | path join ".local/state/nix/profile"
    let uid = ^id -u | str trim
    let runtime_dir = $"/run/user/($uid)"
    let term = $env.TERM? | default "xterm-256color"
    mut agent_environment = []

    # Interactive agents must retain the caller's controlling terminal. Refuse
    # to do that on kernels where legacy TIOCSTI terminal-input injection is
    # enabled; this host disables it globally with the modern kernel setting.
    let legacy_tiocsti = open --raw /proc/sys/dev/tty/legacy_tiocsti | str trim
    if $legacy_tiocsti != "0" {
        error make {msg: "Interactive sandboxing requires dev.tty.legacy_tiocsti=0"}
    }

    if ($state_env != null) and ($state_dir == null) {
        error make {msg: "--state-env requires --state-dir"}
    }
    if ($private_state_subdir != null) and ($state_dir == null) {
        error make {msg: "--private-state-subdir requires --state-dir"}
    }
    if ($xdg_root != null) and ($state_dir != null) {
        error make {msg: "--xdg-root cannot be combined with --state-dir"}
    }

    if $antigravity and (($state_dir != null) or ($xdg_root != null)) {
        error make {msg: "--antigravity supplies its own state paths"}
    }

    # Bubblewrap starts with an empty mount namespace. Expose only immutable Nix
    # packages, the selected agent state, and the current repository. Mount
    # operations are ordered deliberately: private parent filesystems must be
    # created before narrower host paths are mounted into them.
    mut arguments = [
        # Isolate user, PID, IPC, UTS, cgroup, and mount namespaces. Retain the
        # host network namespace so agents and package managers can reach the
        # internet, localhost, and the LAN. Keep the controlling terminal for
        # interactive shells; the TIOCSTI check above prevents input injection.
        "--unshare-all"
        "--share-net"
        "--die-with-parent"

        # Nix store objects are immutable. Profiles provide stable command names
        # whose symlinks resolve into the read-only store.
        "--ro-bind", "/nix/store"
        "/nix/store"

        # Hide the real home first. These empty directories are private to this
        # sandbox and disappear at exit; they satisfy XDG-aware tools without
        # revealing the host's configuration, cache, data, or state.
        "--tmpfs", "/home"
        "--dir", $host_home
        "--dir", ($host_home | path join ".cache")
        "--dir", ($host_home | path join ".config")
        "--dir", ($host_home | path join ".local")
        "--dir", ($host_home | path join ".local/share")
        "--dir", ($host_home | path join ".local/state")
        "--dir", ($host_home | path join ".local/state/nix")
        "--ro-bind", $user_profile
        $user_profile

        # Give the agent fresh temporary and runtime filesystems. In particular,
        # do not expose the host D-Bus, SSH/GPG agents, Wayland, Docker, Podman,
        # or other Unix sockets normally found below /run, /tmp, and /var/tmp.
        "--tmpfs", "/tmp"
        "--tmpfs", "/run"
        "--dir", "/run/user"
        "--dir", $runtime_dir
        "--ro-bind", "/run/current-system/sw"
        "/run/current-system/sw"

        # Bind the workspace after the private /tmp so clones there remain visible.
        $workspace_mount
        $repository
        $repository

        # Some agent command runners invoke a fixed /bin/sh before they inspect
        # the requested command or $SHELL. Keep Nushell as the advertised
        # interactive shell, but provide this POSIX compatibility path so those
        # runners can reach the system profile's immutable shell.
        "--dir", "/bin"
        "--symlink", "/run/current-system/sw/bin/sh"
        # no-bash-allow: Agent subprocess runners require this POSIX compatibility symlink.
        "/bin/sh"
        "--dir", "/var"
        "--symlink", "../tmp"
        "/var/tmp"

        # Show only processes in the sandbox's PID namespace and construct a
        # minimal device tree rather than forwarding host devices.
        "--proc", "/proc"
        "--dev", "/dev"

        # Supply only the host identity, name-service, certificate, and Nix
        # configuration files needed by ordinary command-line networking.
        "--dir", "/etc"
        "--dir", "/etc/ssl"
        "--dir", "/etc/ssl/certs"
        "--dir", "/etc/nix"
        "--ro-bind", "/etc/resolv.conf"
        "/etc/resolv.conf"
        "--ro-bind", (^readlink -f /etc/hosts | str trim)
        "/etc/hosts"
        "--ro-bind", (^readlink -f /etc/nsswitch.conf | str trim)
        "/etc/nsswitch.conf"
        "--ro-bind", (^readlink -f /etc/passwd | str trim)
        "/etc/passwd"
        "--ro-bind", (^readlink -f /etc/group | str trim)
        "/etc/group"
        "--ro-bind", (^readlink -f /etc/ssl/certs/ca-bundle.crt | str trim)
        "/etc/ssl/certs/ca-bundle.crt"
        "--ro-bind", (^readlink -f /etc/nix/nix.conf | str trim)
        "/etc/nix/nix.conf"
    ]

    mut xdg_config_home = $host_home | path join ".config"
    mut xdg_cache_home = $host_home | path join ".cache"
    mut xdg_data_home = $env.XDG_DATA_HOME? | default ($host_home | path join ".local/share")
    mut xdg_state_home = $host_home | path join ".local/state"

    if $state_dir != null {
        let expanded_state = $state_dir | path expand
        if not ($expanded_state | path exists) {
            error make {msg: $"Agent state directory does not exist: ($expanded_state)"}
        }

        # Agent state contains authentication plus mutable session history. It
        # is the only host-home content deliberately made visible and writable.
        $arguments = $arguments | append ["--bind" $expanded_state $expanded_state]

        if $state_env != null {
            $agent_environment = ["--setenv" $state_env $expanded_state]
        }

        if $private_state_subdir != null {
            let private_path = $expanded_state | path join $private_state_subdir
            if not ($private_path | path exists) {
                error make {
                    msg: $"Private state subdirectory does not exist: ($private_path)"
                }
            }
            # A tmpfs at this location prevents a sandboxed agent from reaching
            # a socket belonging to an agent instance outside the sandbox.
            $arguments = $arguments | append ["--tmpfs" $private_path]
        }
    }

    if $xdg_root != null {
        let expanded_root = $xdg_root | path expand
        if not ($expanded_root | path exists) {
            error make {msg: $"XDG root directory does not exist: ($expanded_root)"}
        }

        $xdg_config_home = $expanded_root | path join "config"
        $xdg_cache_home = $expanded_root | path join "cache"
        $xdg_data_home = $expanded_root | path join "data"
        $xdg_state_home = $expanded_root | path join "state"
        mkdir $xdg_config_home $xdg_cache_home $xdg_data_home $xdg_state_home

        # One writable XDG root keeps agent-managed data, cache, and state
        # together without exposing unrelated host XDG directories.
        $arguments = $arguments | append ["--bind" $expanded_root $expanded_root]
    }

    if $antigravity {

        # Keep Antigravity conversations and writable workspace trust separate
        # from those used by the host invocation.
        let gemini_home = $host_home | path join .gemini
        mkdir "@antigravitySandboxCache@"
        $arguments = $arguments | append [
            "--bind" "@antigravitySandboxState@"
            $gemini_home
            "--bind" "@antigravitySandboxCache@"
            ($gemini_home | path join antigravity-cli cache)
            "--ro-bind" "@antigravityConfig@/settings.json"
            "@antigravityConfig@/settings.json"
        ]
    }

    let host_data_home = $env.XDG_DATA_HOME? | default ($host_home | path join ".local/share")
    let shared_skills = $host_data_home | path join "agents/skills"
    if (($state_dir != null) or ($xdg_root != null) or $antigravity) and ($shared_skills | path exists) {
        # Make XDG-backed skill links work without exposing the rest of host data.
        let target_skills = $xdg_data_home | path join "agents/skills"
        let target_agents = $xdg_data_home | path join "agents"
        if $xdg_root != null {
            mkdir $target_agents
            mkdir $target_skills
        } else {
            $arguments = $arguments | append ["--dir" $target_agents "--dir" $target_skills]
        }
        $arguments = $arguments | append ["--ro-bind" $shared_skills $target_skills]
    }

    let host_config_home = $env.XDG_CONFIG_HOME? | default ($host_home | path join ".config")
    let opencode_host_config = $host_config_home | path join "opencode"
    if ($xdg_root != null) and ($opencode_host_config | path exists) {
        let target_opencode = $xdg_config_home | path join "opencode"
        mkdir $target_opencode

        # OpenCode reads global instructions from its XDG configuration
        # directory. Expose only the shared instruction file and skill links,
        # not the rest of the host OpenCode configuration.
        let host_instructions = $opencode_host_config | path join "AGENTS.md"
        if ($host_instructions | path exists) {
            let target = $target_opencode | path join "AGENTS.md"
            $arguments = $arguments | append ["--ro-bind" $host_instructions $target]
        }

        let host_skills = $opencode_host_config | path join "skills"
        if ($host_skills | path exists) {
            let target = $target_opencode | path join "skills"
            mkdir $target
            $arguments = $arguments | append ["--ro-bind" $host_skills $target]
        }
    }

    # The credential handoff clears the host environment before applying these
    # options. Keep host Git configuration and Secret Service access outside.
    $arguments = $arguments | append [
        "--setenv" "HOME"
        $host_home
        "--setenv" "USER"
        $env.USER
        "--setenv" "LOGNAME"
        $env.USER
        "--setenv" "SHELL"
        "/run/current-system/sw/bin/nu"
        "--setenv" "PATH"
        $"($user_profile)/bin:/run/current-system/sw/bin"
        "--setenv" "TMPDIR"
        "/tmp"
        "--setenv" "XDG_CONFIG_HOME"
        $xdg_config_home
        "--setenv" "XDG_CACHE_HOME"
        $xdg_cache_home
        "--setenv" "XDG_DATA_HOME"
        $xdg_data_home
        "--setenv" "XDG_STATE_HOME"
        $xdg_state_home
        "--setenv" "XDG_RUNTIME_DIR"
        $runtime_dir
        "--setenv" "SSL_CERT_FILE"
        "/etc/ssl/certs/ca-bundle.crt"
        "--setenv" "NIX_SSL_CERT_FILE"
        "/etc/ssl/certs/ca-bundle.crt"
        "--setenv" "TERM"
        $term
        "--setenv" "LANG"
        "C.UTF-8"
        "--setenv" "GIT_CONFIG_GLOBAL"
        "/dev/null"
        "--setenv" "GIT_CONFIG_SYSTEM"
        "/dev/null"
        "--setenv" "GIT_CONFIG_COUNT"
        "4"
        "--setenv" "GIT_CONFIG_KEY_0"
        "user.name"
        "--setenv" "GIT_CONFIG_VALUE_0"
        "otakutyrant"
        "--setenv" "GIT_CONFIG_KEY_1"
        "user.email"
        "--setenv" "GIT_CONFIG_VALUE_1"
        "otakutyrant@gmail.com"
        "--setenv" "GIT_CONFIG_KEY_2"
        "credential.https://github.com.helper"
        "--setenv" "GIT_CONFIG_VALUE_2"
        ""
        "--setenv" "GIT_CONFIG_KEY_3"
        "credential.https://github.com.helper"
        "--setenv" "GIT_CONFIG_VALUE_3"
        "!gh auth git-credential"
    ]
    $arguments = $arguments | append $agent_environment

    if not $no_nix_daemon {

        # The daemon protocol is designed for mutually untrusted local users,
        # but a trusted Nix client has powers comparable to root. Read only the
        # system configuration here: a user-level nix.conf cannot safely prove
        # what privileges the host daemon grants to the connecting UID.
        let nix_config = (
            with-env {NIX_USER_CONF_FILES: "/dev/null"} { ^nix config show }
            | lines
        )
        let trusted_users = (
            $nix_config
            | where {|line| $line | str starts-with "trusted-users = " }
            | first
            | str replace "trusted-users = " ""
            | split row " "
        )
        let user_groups = ^id -Gn | str trim | split row " "
        let client_is_trusted = $trusted_users | any {|entry|
            ($entry == "*") or ($entry == $env.USER) or (($entry | str starts-with "@") and ($user_groups | any {|group| $entry == $"@($group)" }))
        }

        if $client_is_trusted {
            error make {
                msg: $"Refusing to expose the Nix daemon because ($env.USER) is a trusted Nix user; use --no-nix-daemon"
            }
        }

        let nix_build_sandbox = (
            $nix_config
            | where {|line| $line | str starts-with "sandbox = " }
            | first
            | str replace "sandbox = " ""
        )
        if $nix_build_sandbox != "true" {
            print --stderr $"warning: the host Nix build sandbox is set to '($nix_build_sandbox)'"
        }

        # Expose only the daemon socket, not the rest of /nix/var. The daemon
        # can realize store paths but cannot reveal host-home files through its
        # protocol. Malicious repositories can still consume persistent store
        # space, CPU, network bandwidth, and build time; use --no-nix-daemon
        # when those capabilities are unnecessary.
        $arguments = $arguments | append [
            "--ro-bind" "/nix/var/nix/daemon-socket"
            "/nix/var/nix/daemon-socket"
            "--setenv" "NIX_REMOTE"
            "daemon"
        ]
    }

    # Give only the handoff process the token. Bubblewrap receives its setenv
    # option over a file descriptor so the token stays out of the process list.
    hide-env --ignore-errors GH_TOKEN GITHUB_TOKEN
    $env.DOTFILES_SANDBOX_GH_TOKEN = $github_token
    let gemini_keyring = if $antigravity {
        let lookup = (^"@secretTool@" lookup service gemini role antigravity | complete)
        let key = $lookup.stdout | str trim
        if $lookup.exit_code != 0 or ($key | is-empty) {
            error make {
                msg: "Gemini requires an API key in GNOME Keyring (service gemini, role antigravity)"
            }
        }
        {DOTFILES_SANDBOX_GEMINI_KEY: $key}
    } else {
        {}
    }
    hide-env --ignore-errors DOTFILES_SANDBOX_GEMINI_KEY
    let bwrap_arguments = $arguments
    with-env $gemini_keyring {
        ^"@python@" -I "@credentialHandoff@" ...$bwrap_arguments "--chdir" $repository "--" $command ...$command_args
    }
}
