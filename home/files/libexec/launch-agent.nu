#!@nu@ --no-config-file

const NAME = "@name@"
const MODEL = "@model@"
const EXECUTABLE = "@executable@"

def launch [
    task: list<string>
    args: list<string>
    sandboxed: bool
    no_nix_daemon: bool
] {
    let prompt = $task.0?
    let codex = $NAME in [luna terra sol]
    let flags = if $codex {
        ["--model" $MODEL "--config" "model_reasoning_effort=@effort@"]
    } else {
        []
    }
    if $codex and not $sandboxed and not $no_nix_daemon {
        if $prompt == null {
            exec $EXECUTABLE ...$flags ...$args
        }
        exec $EXECUTABLE ...$flags exec ...$args -- $prompt
    }

    mut options = [--verify-public]
    if $no_nix_daemon {
        $options ++= [--no-nix-daemon]
    }
    if $NAME == gemini {
        $options ++= [--gemini-key]
    }
    if "@xdgRoot@" != "" {
        $options ++= [--xdg-root "@xdgRoot@"]
    } else {
        $options ++= [--state-dir "@state@" --state-env "@stateEnv@"]
        if "@socketDir@" != "" {
            $options ++= [--private-state-subdir "@socketDir@"]
        }
    }

    if $NAME in [deepseek gemini] and ($args | any {|arg| $arg =~ '^(--$|-m|--model($|=)|--small-model($|=)|--agent($|=))' }) {
        error make {msg: $"($NAME) uses ($MODEL); remove model-selection flags"}
    }

    if $NAME in [kimi grok] and ($args | any {|arg| $arg =~ '^(-m|--model($|=))' }) {
        error make {msg: $"($NAME) uses ($MODEL); remove model-selection flags"}
    }

    let command = match $NAME {
        kimi => {

            # Kimi applies the environment override to inference even when
            # its saved configuration or resumed session has a different effort.
            let runner = [
                "@env@"
                "KIMI_MODEL_THINKING_EFFORT=@effort@"
                $EXECUTABLE
                --model
                $MODEL
            ]
            if $prompt != null {
                [
                    ...$runner
                    ...$args
                    --prompt
                    $prompt
                ]
            } else if ($args | any {|arg| $arg =~ '^(-p$|--prompt($|=))' }) {
                [...$runner ...$args]
            } else {
                [...$runner --auto ...$args]
            }
        }
        deepseek => {
            # OpenCode's TUI reads the model from configuration; only run
            # accepts a model flag in the installed OpenCode release.
            let config = {
                model: $MODEL
                small_model: $MODEL
                enabled_providers: [opencode]
            } | to json --raw
            let runner = [
                "@env@"
                "OPENCODE_DISABLE_PROJECT_CONFIG=true"
                $"OPENCODE_CONFIG_CONTENT=($config)"
                $EXECUTABLE
            ]
            if $prompt == null {
                [...$runner --standalone --auto ...$args]
            } else {
                [
                    ...$runner
                    run
                    --auto
                    ...$args
                    --model
                    $MODEL
                    --
                    $prompt
                ]
            }
        }
        grok => {
            let runner = [
                "@env@"
                "GROK_AUTO_UPDATE=0"
                $EXECUTABLE
                --always-approve
                --model
                $MODEL
            ]
            if $prompt == null {
                [...$runner ...$args]
            } else {
                [...$runner ...$args --single $prompt]
            }
        }
        gemini => {
            let runner = [
                "@env@"
                "CRUSH_GLOBAL_CONFIG=@crushConfig@"
                "CRUSH_SKILLS_DIR=@xdgRoot@/data/agents/skills"
                $EXECUTABLE
            ]
            if $prompt == null {
                [...$runner ...$args]
            } else {
                [
                    ...$runner
                    run
                    ...$args
                    --model
                    $MODEL
                    --small-model
                    $MODEL
                    --
                    $prompt
                ]
            }
        }
        _ => {
            let runner = [$EXECUTABLE --dangerously-bypass-approvals-and-sandbox ...$flags]
            if $prompt == null {
                [...$runner ...$args]
            } else {
                [...$runner exec ...$args -- $prompt]
            }
        }
    }
    exec "@nu@" --no-config-file "@sandbox@" ...$options ...$command
}

# Start the selected agent. Codex uses its native sandbox unless --sandbox is set.
def --wrapped main [--sandbox, --no-nix-daemon, ...args: string] {
    launch [] $args $sandbox $no_nix_daemon
}

# Run one task and exit. Sandbox-backed launches require a public GitHub checkout.
def --wrapped "main exec" [
    prompt: string
    --sandbox
    --no-nix-daemon
    ...args: string
] {
    launch [$prompt] $args $sandbox $no_nix_daemon
}
