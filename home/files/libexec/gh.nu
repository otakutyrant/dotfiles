#!@nu@ --no-config-file

# Keep the private GitHub token in the environment of gh alone.

def --wrapped main [
    ...args: string # Arguments forwarded to GitHub CLI.
] {
    let lookup = (^"@secretTool@" lookup service github role private-repos | complete)
    let token = $lookup.stdout | str trim
    if $lookup.exit_code != 0 or ($token | is-empty) {
        error make {
            msg: "GitHub private token unavailable in GNOME Keyring (service github, role private-repos)"
        }
    }

    $env.GH_TOKEN = $token
    exec "@gh@" ...$args
}
