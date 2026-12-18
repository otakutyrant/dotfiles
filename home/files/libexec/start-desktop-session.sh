#!/bin/sh
# no-bash-script-allow: Approved POSIX desktop-session entry sources the shared login environment.
set -eu

# KNOWLEDGE: Separate Sway exec directives race with publication of the
# display environment. Source only the public login environment here.
. "@environmentFile@"
@dbusUpdate@ --systemd @environmentNames@ PATH DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP
@systemctl@ --user start sway-session.target
@systemctl@ --user start xdg-autostart-if-no-desktop-manager.target
