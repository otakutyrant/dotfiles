#!@nu@ --no-config-file

# Start Antigravity with its managed settings and a Keyring credential.
def --wrapped main [
    ...args: string # Arguments forwarded to Antigravity CLI.
] {
    hide-env --ignore-errors GEMINI_API_KEY
    if $args.0? not-in [-h --help -v --version help] {
        let lookup = (^"@secretTool@" lookup service gemini role antigravity | complete)
        let key = $lookup.stdout | str trim
        if $lookup.exit_code != 0 or ($key | is-empty) {
            error make {
                msg: "Antigravity requires a Gemini API key in GNOME Keyring (service gemini, role antigravity)"
            }
        }
        $env.GEMINI_API_KEY = $key
    }

    mkdir "@cacheDirectory@"

    # KNOWLEDGE: Antigravity resolves .gemini under HOME. Remap only that
    # subtree so Git and project tools retain their home directory.
    const gemini = "@legacyDirectory@"
    exec "@bwrap@" --dev-bind / / --bind "@stateDirectory@" $gemini --bind "@sharedConfig@" ($gemini | path join config) --bind "@cacheDirectory@" ($gemini | path join antigravity-cli cache) -- "@agy@" ...$args
}
