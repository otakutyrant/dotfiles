#!@nu@ --no-config-file

const NAME = "@name@"
const MODEL = "@model@"
const EXECUTABLE = "@executable@"

def launch [task: list<string>, args: list<string>, no_nix_daemon: bool] {
    let prompt = $task.0?
    mut options = [--verify-public]
    if $no_nix_daemon {
        $options ++= [--no-nix-daemon]
    }
    if $NAME == gemini {
        $options ++= [--antigravity]
    } else if "@xdgRoot@" != "" {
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

    if $NAME == gemini and ($args | any {|arg| $arg =~ '^--?settings($|=)' }) {
        error make {msg: "gemini uses Antigravity's managed Gemini provider settings"}
    }

    if $NAME in [kimi grok] and ($args | any {|arg| $arg =~ '^(-m|--model($|=))' }) {
        error make {msg: $"($NAME) uses ($MODEL); remove model-selection flags"}
    }

    let command = match $NAME {
        kimi => {

            # KNOWLEDGE: Kimi applies the environment override to inference
            # even when its saved configuration or resumed session has a
            # different effort.
            let runner = [
                "@env@"
                "KIMI_CODE_NO_AUTO_UPDATE=1"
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
            # KNOWLEDGE: OpenCode's TUI reads the model from configuration;
            # only run accepts a model flag in the installed OpenCode
            # release.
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
                "GROK_DISABLE_AUTOUPDATER=1"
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
                $EXECUTABLE
                --settings
                "@antigravitySettings@"
                --model
                $MODEL
                ...$args
            ]
            if $prompt == null { $runner } else { [...$runner --print $prompt] }
        }
    }
    exec "@nu@" --no-config-file "@sandbox@" ...$options ...$command
}

# Start the selected agent in Bubblewrap.
def --wrapped main [--no-nix-daemon, ...args: string] {
    launch [] $args $no_nix_daemon
}

# Run one task and exit. Sandbox-backed launches require a public GitHub checkout.
def --wrapped "main exec" [prompt: string, --no-nix-daemon, ...args: string] {
    launch [$prompt] $args $no_nix_daemon
}
