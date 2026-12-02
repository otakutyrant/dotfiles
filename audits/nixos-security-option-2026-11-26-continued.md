# NixOS security option — continuation

- Entity: `module/nixos/options/security.nix` (P0).
- Current host release and supplier: `nixos-26.05`, stable `nixpkgs` revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Trusted checkout: `~/tmp/dotfiles-audit-nixos-security-20261126`, commit
  `756390439992d84555f901c2edc1730c1e127aa2`.
- Module SHA-256:
  `0ea06542750e91d25e63c6b6bb49d0aaeb10ee9f330e438263a37877c1f70cb6`, unchanged
  from the [earlier review](nixos-security-module-2026-11-17.md).
- Outcome: **partial**. The effective NixOS policy was evaluated, and the
  selected controller rules passed a syntax check. No critical issue was
  identified. Nix policy had no effective external security-scanner coverage;
  the current session did not expose a `/dev/uinput` node for live permission
  validation.

The required trusted `codex-sandbox --no-nix-daemon exec` worker inspected the
checkout controls and prior report as data, evaluated relevant NixOS options,
and realized the selected `game-devices-udev-rules` 1.0 output in its private
Nix store. It reached the Codex usage limit before writing its own report or
completing a new scanner run. The evaluation was independently repeated from the
trusted dotfiles checkout; exact values and command outcomes are retained in
[evaluation evidence](nixos-security-option-2026-11-26-continued-eval-success.json).
The relevant effective values are `security.sudo.enable = true`,
`wheelNeedsPassword = true`, `security.polkit.enable = true`, a swaylock PAM
stack with `pam_unix` and `pam_deny`, and the selected controller-rule output
`/nix/store/4yad9v8y4p3jyd66qszmbx6rfxl701rp-game-devices-udev-rules-1.0`. The
generated udev rules include the declared `uinput` group grant; the controller
package contains 27 rule files. The installed rule directory was verified with
`udevadm verify` inside the trusted generic sandbox: 27 passed, zero failed.
This validates syntax, not least privilege. The earlier Trivy secret scan
remains valid for the unchanged module but did not parse Nix policy; see
[scanner evidence](nixos-security-option-2026-11-26-continued-scanner.txt).

## H1 — Broad virtual-input grant (high, conditional)

`nixos/options/security.nix` declares
`KERNEL=="uinput", GROUP="uinput", MODE="0660", OPTIONS+="static_node=uinput"`.
The evaluated user definition includes `otakutyrant` in `uinput`, and
`boot.kernelModules` includes `uinput`. Once a matching device node exists and
the user logs into a session with that supplementary group, any process under
that account can create virtual input events, including keystrokes, without a
separate compositor consent decision. A compromised ordinary user process could
therefore act across applications in the session. This is the same underlying
grant recorded as H1 in the
[wdotool definition audit](wdotool-definition-2026-11-18.md), not a second
independent vulnerability. It is an intentional configuration capability; no
injection was attempted.

Read-only host checks during this continuation showed `uinput` loaded and the
account listed in `getent group uinput`, but the current process had only
`users nogroup` and `/dev/uinput` was absent. Thus this audit does not claim the
grant is currently usable in this session. The narrower direction is to remove
global group access or mediate the specific input operation. Acceptance requires
checking the effective node ownership, mode/ACL and supplementary groups after
activation and login, then confirming unrelated user processes cannot write the
node.

## Limits and next step

No live privilege action, keypress injection, PAM login, polkit authorization,
or upstream executable was run. Selected `sudo`, `polkit`, and `linux-pam`
binaries have separate package audit entries. The attempted Semgrep realization
was interrupted before any scan; it supplies no coverage. A Nix-aware security
policy scan or equivalent targeted independent check, plus post-activation
`/dev/uinput` permission evidence, is still needed to close this entity.
Noncritical observations were skipped in aggregate.
