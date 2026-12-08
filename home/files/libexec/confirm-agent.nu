#!/usr/bin/env nu

# Authenticate the current user before starting an agent outside the sandbox.
# The checked process and launched executable retain the caller's UID.
def --wrapped main [
    ...args: string # Arguments passed unchanged to the packaged agent executable.
]: nothing -> nothing {
    let pkcheck = "@pkcheck@"
    let executable = "@executable@"
    let result = (
        ^$pkcheck --action-id @action@ --process $nu.pid --allow-user-interaction --enable-internal-agent
        | complete
    )
    if $result.exit_code != 0 {
        print --stderr "Agent launch was not authorized."
        exit $result.exit_code
    }

    exec $executable ...$args
}
