# Desktop login and systemd already receive home.sessionPath. Retain this
# idempotent fallback for Nushell started outside those entry points, without
# making graphical applications depend on an interactive shell running first.
$env.PATH = (@sessionPath@ | append $env.PATH | uniq)

# #WORKAROUND: Use the packaged Prisma schema engine when it is on the Nushell PATH.
# Date: 2026-12-18
# Status: Pending. The pinned schema-engine is available, but project-local Prisma can bypass the nixpkgs CLI wrapper. Preserve the project's explicit engine selection before falling back to PATH.
# Prisma's downloaded schema engine is not reliable on NixOS.
if ($env.PRISMA_SCHEMA_ENGINE_BINARY? | is-empty) {
    let schema_engine = (which schema-engine | get path)
    if (($schema_engine | length) > 0) {
        $env.PRISMA_SCHEMA_ENGINE_BINARY = ($schema_engine | first)
    }
}

# Nested shells can inherit GH_TOKEN from a shell started before this change.
hide-env --ignore-errors GH_TOKEN
