# Desktop login and systemd already receive home.sessionPath. Retain this
# idempotent fallback for Nushell started outside those entry points, without
# making graphical applications depend on an interactive shell running first.
$env.PATH = (@sessionPath@ | append $env.PATH | uniq)

# #WORKAROUND: Use the packaged Prisma schema engine when it is on the Nushell PATH.
# Date: 2026-12-18
# Status: https://github.com/prisma/orm/pull/30440 Merged into v7 after stable 7.10.1. A synthetic npm-local 7.10.1 migration required the pinned or explicitly selected engine; preview 7.11.0-dev.18 auto-selected its checksum-verified Debian OpenSSL 3 engine and generated the same SQL without the override. Retain the fallback until the fix ships in a stable release and passes the same test.
# Prisma's stable npm CLI lacks precompiled NixOS schema engines.
if ($env.PRISMA_SCHEMA_ENGINE_BINARY? | is-empty) {
    let schema_engine = (which schema-engine | get path)
    if (($schema_engine | length) > 0) {
        $env.PRISMA_SCHEMA_ENGINE_BINARY = ($schema_engine | first)
    }
}

# Nested shells can inherit GH_TOKEN from a shell started before this change.
hide-env --ignore-errors GH_TOKEN
