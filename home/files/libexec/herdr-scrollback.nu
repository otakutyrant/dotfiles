# View the focused Herdr pane's ANSI scrollback in the Neovim pager.

def main []: nothing -> string {
    let pane = $env.HERDR_ACTIVE_PANE_ID?
    if $pane == null or ($env.HERDR_SOCKET_PATH? == null) {
        print --stderr "No focused Herdr pane is available."
        exit 1
    }

    let capture = (
        ^"@herdr@" pane read $pane --source recent --lines 100000 --format ansi
        | complete
    )
    if $capture.exit_code != 0 {
        print --stderr $capture.stderr
        exit $capture.exit_code
    }

    # Use this popup's terminal even when Herdr was started from Neovim.
    hide-env --ignore-errors NVIM
    # Herdr can end on an ANSI reset, and Page needs the final newline.
    let output = if ($capture.stdout | str ends-with (char newline)) {
        $capture.stdout
    } else {
        $capture.stdout + (char newline)
    }
    $output | ^"@page@" -n "Herdr scrollback"
}
