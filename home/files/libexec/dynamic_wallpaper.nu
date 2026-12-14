#!@nu@

const UNIT = "dynamic-wallpaper.service"
const WALLPAPER_DIRECTORY = "@wallpaperDirectory@"

const VIDEO_EXTENSIONS = [
    mp4
    mkv
    webm
    mov
    avi
    m4v
    mpg
    mpeg
    ogv
]

def main []: nothing -> nothing {
    let state = (
        # nu-lint-ignore: remove_hat_not_builtin
        ^@systemctl@ --user show --property=ActiveState --value $UNIT
        | complete
    )
    let is_running = $state.exit_code == 0 and ($state.stdout | str trim) in [
        active
        activating
        deactivating
        reloading
    ]
    if $is_running {
        let stopped = (
            # nu-lint-ignore: remove_hat_not_builtin
            ^@systemctl@ --user stop $UNIT
            | complete
        )
        if $stopped.exit_code != 0 {
            error make {
                msg: ($stopped.stderr | str trim)
                label: {
                    text: "stopping dynamic wallpaper service"
                    span: (metadata $UNIT).span
                }
            }
        }
        return
    }

    if not ($WALLPAPER_DIRECTORY | path exists) {
        error make {
            msg: $"Wallpaper directory does not exist: ($WALLPAPER_DIRECTORY)"
            label: {
                text: "configured video directory"
                span: (metadata $WALLPAPER_DIRECTORY).span
            }
        }
    }

    let videos = (
        glob ($WALLPAPER_DIRECTORY | path join "**" "*")
        | where {|video| (($video | path parse).extension | str lowercase) in $VIDEO_EXTENSIONS }
    )
    if ($videos | is-empty) {
        error make {
            msg: $"No video files found in ($WALLPAPER_DIRECTORY)"
            label: {
                text: "configured video directory"
                span: (metadata $WALLPAPER_DIRECTORY).span
            }
        }
    }

    let video = $videos | shuffle | first
    let arguments = [
        "--user"
        "--unit=dynamic-wallpaper"
        "--collect"
        "--no-block"
        "--property=Type=exec"
        "--property=Restart=no"
        "--property=KillMode=control-group"
        "--property=TimeoutStopSec=5s"
        "--"
        # systemd-run treats the substituted executable and following values as the service command.
        @mpvpaper@
        # Keep mpvpaper in the foreground so systemd can supervise and stop it.
        # Use bottom above background-layer swaybg, but beneath normal windows.
        "-l", "bottom"
        "-p"
        "-o"
        "no-audio --loop --no-resume-playback --no-save-position-on-quit --hwdec=auto-safe --profile=fast"
        DP-3
        $video
    ]
    let started = (
        # nu-lint-ignore: remove_hat_not_builtin
        ^@systemdRun@ ...$arguments
        | complete
    )
    if $started.exit_code != 0 {
        error make {
            msg: (($started.stderr + $started.stdout) | str trim)
            label: {
                text: "starting dynamic wallpaper service"
                span: (metadata $video).span
            }
        }
    }
}
