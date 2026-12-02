# GNOME Keyring Home Manager option: current-output audit

- Date: 2026-11-29 CST. Status: **completed for the current configured `secrets`
  service and SystemPrompter integration**. No confirmed high or critical
  finding in this bounded scope.
- Entity `module/home/options/services/gnome-keyring.nix`, SHA-256
  `6a93fcaf6379464b0ab2d1e1ddb27fd747503950c906028c91f82c7e9e5ae5b5`; host
  `nixos-26.05`. Current stable `nixpkgs`
  `5b31ff946309736077f0c4ee23bb85d0a0a1c181` and Home Manager
  `6480d7d8533b88c78cc6dcda395ab89cd546e450`; current lock snapshot SHA-256
  `729ba144011accc8df85eb6d4385a9b8414f49c0561f6070efe6c378be6f4747`.
- Selected GNOME Keyring `50.0`
  `/nix/store/123zwr000c55d2mjy0kdji3ravy8zl4d-gnome-keyring-50.0`, NAR
  `sha256-zwQ08TuMxdQNJwvaWZQGqzhr+FHSXOciHZZNLeZV+zc=`; selected GCR `3.41.2`
  `/nix/store/aydkdvj3pg2jmzv411ykxcwq7hbcwdz4-gcr-3.41.2`, NAR
  `sha256-F9NkZTRn1C1NahFB6/DTL9RNRjdkdFrO9plNmK2ie6I=`. These outputs differ
  from the [older partial](gnome-keyring-option-2026-11-29-continued.md), so old
  package results were treated as background, not current-output coverage.

## Configured boundary

The option sets `useWrappedDaemon = false`, enables only
`components = [ "secrets" ]`, publishes the Secret Service and GCR
SystemPrompter files into the user's D-Bus search directory, and reloads
user-bus configuration only when its socket exists. Read-only current Home
Manager evaluation confirmed the generated user service executes this exact
GNOME Keyring output with `--start --foreground --components=secrets`. The
installed Secret Service and SystemPrompter activation files point to these two
current outputs. Their actual hidden target ELFs are mode 0555; no setuid
privilege was observed. The user session bus remains the credential IPC
boundary. No system service, broad filesystem grant, network listener, or device
access is introduced by this option.

## Vulnerability evidence and applicability

[Vulnix 1.12.4 evidence](gnome-keyring-option-2026-11-29-current-scanner.txt)
records the exact current-output closure command, database retrieval time and
exit status; [JSON](gnome-keyring-option-2026-11-29-current-vulnix.json)
contains 11 matched package rows and 39 CVE version matches. The
[required bounded sandbox worker](gnome-keyring-option-2026-11-29-current-worker.md)
inspected current activation files, wrapper targets, ELF dependencies and the
high-score leads. Its stand-alone report says partial because its input JSON
lacked scanner invocation metadata; the coordinator ran and retained that scan
separately, resolving this specific evidence gap. The prior same-version
[GNOME Keyring source review](gnome-keyring-2026-11-29-continued.md) and
[GCR prompt review](gcr-2026-11-29-continued.md) provide source-path context,
without being counted as new-output binary coverage.

The scanner's Brotli 1.2.1 match for CVE-2026-111497 is outside the described
affected range, which ends at 1.2.0. The Avahi match is for a Debian-specific
hook, and zlib CVE-2026-27820 concerns a Ruby binding rather than this C
library. GLib's high match needs caller-supplied malformed introspection XML;
this selected Secret Service and prompter interface accepts typed D-Bus values,
and no untrusted XML parser route was identified. glibc high matches require
particular `scanf` format, `wordexp` flags, unusual `iconv` encoding,
reverse-DNS or deprecated DNS-print inputs; no such caller-controlled path was
established for the selected processes. SQLite matches require crafted
databases, SQL, FTS/session operations or the CLI `.recover` path; none was
established from the prompt interface. Lower observations were skipped in
aggregate. Closure membership and loaded libraries alone were not treated as
exploitable findings.

The trusted dotfiles checkout and prior upstream control files were inspected as
data; no malicious control instruction was found. The current
`~/tmp/dotfiles-audit-gnome-keyring-option-current-20261129` checkout was used
for the required `codex-sandbox --no-nix-daemon exec` worker and the scanner
through the installed trusted `sandbox` launcher. Kimi was skipped because no
independent quota evidence was available. No daemon, prompter, test, exploit,
build or live secret was executed or read. This result is limited to the
configured user `secrets` service and prompt path: runtime `dlopen` traces, all
unrelated package executables and a source-to-binary rebuild were not performed.
A changed option, selected output digest, package input or host release requires
new coverage. The dedicated workspace may be removed after archiving evidence.
