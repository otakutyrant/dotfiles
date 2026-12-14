#!@nu@ --no-config-file

# Select a Codex model for its native CLI.
def --wrapped main [
    ...args: string # Arguments forwarded to Codex.
] {
    # Let Codex parse its native options, including its own sandbox mode.
    exec "@executable@" --model "@model@" --config "model_reasoning_effort=@effort@" ...$args
}
