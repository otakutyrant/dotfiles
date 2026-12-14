#!@nu@ --no-config-file

# Force the caller to select an explicit Codex launcher.
def --wrapped main [
    ..._args: string # Any Codex arguments still receive the model-selection error.
] {
    print --stderr "Choose a Codex model with luna, terra, or sol."
    exit 2
}
