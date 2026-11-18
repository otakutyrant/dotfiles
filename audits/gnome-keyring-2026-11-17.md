# Bounded audit: package/gnome-keyring 50.0

- Date: 2026-11-17 UTC. Status: **partial**. No confirmed critical finding
  within the inspected scope.
- Installed output:
  `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0`;
  independently computed NAR hash
  `sha256-raMzMLYGBOqbq74L28bCEyUW1iqR0ukVs7NI/K9ZYgI=`.
- Dotfiles checkout: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`. The supplied
  trust classification identifies this as the user's trusted checkout.
  `AGENTS.md`, `flake.nix`, `flake.lock`, and `nurfile` were inspected as data
  first; no malicious control instruction was identified. The upstream source
  was treated as untrusted data.
- Pinned nixpkgs: `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. Its
  `pkgs/by-name/gn/gnome-keyring/package.nix` selects GNOME's 50.0 source
  tarball at `sha256-y9cgYsU8lwK8LEczmRrV8FHKaCiCswkFooKbzxqOzHw=`. The
  downloaded archive's SHA-256 hex
  `cbd72062c53c9702bc2c4733991ad5f051ca682882b30905a2829bcf1a8ecc7c` matches
  that pin. The source `meson.build` and `meson_options.txt` were inspected as
  data before extraction. No malicious manifest or install hook was identified.
  The recipe disables tests and systemd socket activation, and its post-fixup
  edits autostart visibility and, only for the default wrapped variant,
  activation paths.

## Scope and observations

The Home Manager module `home/options/services/gnome-keyring.nix` selects
`useWrappedDaemon = false` and `components = [ "secrets" ]`. Its additional
D-Bus file publishes `org.freedesktop.secrets`; the installed activation command
and the generated Home Manager systemd user unit both start
`gnome-keyring-daemon --start --foreground --components=secrets`. The installed
output has no setuid bit and `getcap` returned no file capability. The NixOS
greetd module defaults PAM keyring integration to the separate NixOS GNOME
keyring service setting; the reviewed dotfiles scope only enables the Home
Manager service, so automatic PAM unlock was not established. D-Bus first use
can prompt for the master password.

The source uses the user's XDG data directory for `keyrings`, with legacy
`~/.gnome2/keyrings` fallback. New directories are requested with mode 0700 and
new keyring files with mode 0600. The daemon's runtime control directory checks
ownership and mode 0700; its control socket verifies peer UID. Secret Service
tracks D-Bus unique senders and ties protocol sessions to them. The encrypted
keyring format uses a master password, while the session keyring is memory only.
The daemon contacts the system bus to watch logind session closure; the
inspected activation paths and source references did not identify a network
listener or network egress. Noncritical observations were skipped in aggregate
under the audit policy.

GCR was excluded as separately audited. No daemon, build, test, service, or
upstream command was run. No configuration was changed. This was static source
and installed-artifact inspection, not runtime validation. Trivy scan details
are in [scanner evidence](gnome-keyring-2026-11-17-scanner.txt); it recognized
no dependency input, so vulnerability coverage is missing. A future audit needs
a scanner or advisory mapping that covers the actual GNOME Keyring artifact and
its resolved Nix closure before claiming completed coverage. Source-to-release
comparison beyond the pinned archive checksum was not established.
