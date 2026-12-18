# KNOWLEDGE: Shells started outside desktop login and systemd can lack the
# session paths.
$env.PATH = (@sessionPath@ | append $env.PATH | uniq)

# #WORKAROUND: Use the packaged Prisma schema engine when it is on the Nushell PATH.
# Date: 2026-12-18
# Status: https://github.com/prisma/orm/pull/30440 Merged into v7 after stable 7.10.1. A synthetic npm-local 7.10.1 migration required the pinned or explicitly selected engine; preview 7.11.0-dev.18 auto-selected its checksum-verified Debian OpenSSL 3 engine and generated the same SQL without the override. Retain the fallback until the fix ships in a stable release and passes the same test.
if ($env.PRISMA_SCHEMA_ENGINE_BINARY? | is-empty) {
    let schema_engine = (which schema-engine | get path)
    if (($schema_engine | length) > 0) {
        $env.PRISMA_SCHEMA_ENGINE_BINARY = ($schema_engine | first)
    }
}

# DECLARATION: Keep GitHub credentials scoped to the gh wrapper, even in
# nested shells.
hide-env --ignore-errors GH_TOKEN
