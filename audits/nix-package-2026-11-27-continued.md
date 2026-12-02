# Continued audit: `package/nix` 2.34.9

Date: 2026-11-27. Status: **partial**. Host release `nixos-26.05`; supplier
stable `nixpkgs` locked at `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. Current
NixOS evaluation selects
`/nix/store/5np0yidzrnyjbb243hvgqpgpss865p0n-nix-2.34.9`, whose NAR was
remeasured as `sha256-X5mix2xNPouzUKrkhoMG8+RFqrpeii7Nc4Dx75ChOUU=`. This
matches the [prior partial review](nix-package-2026-11-17.md). The pinned source
`/nix/store/jmm4j1jgrcdsgvigsjgsnxg2iz5p1vvm-source` was realized through the
trusted launcher, with NAR
`sha256-ZJwg/qG4M1Impy774HKMZ3Hsq7vlBJy7sXl1fI9QDXI=`. Current dotfiles checkout
`37360702005f8fad244f642d02464af81a354e4f`; dedicated workspace
`~/tmp/dotfiles-audit-nix-20261127` is retained.

The source is untrusted and was inspected as data; no `AGENTS.md` was present.
Root `meson.build` and `flake.nix` were checked for malicious control behavior
before further review. A bounded worker ran through
`codex-sandbox --no-nix-daemon exec`, reading prior evidence and 12
security-relevant files in daemon peer authorization, build sandboxing,
substitution signatures, and selected scanner leads. It found **no confirmed
high or critical issue** in that read-only scope. The prior review's live Nix
configuration checks remain the evidence for `sandbox = true`,
`sandbox-fallback = false`, and `trusted-users = root`; this continuation did
not retest runtime daemon behavior. Noncritical observations were skipped in
aggregate.

Cppcheck 2.18.3 scanned the pinned C++ source directories `src/libstore`,
`src/libexpr`, and `src/libutil` inside the trusted generic sandbox. It produced
63 diagnostics: 14 errors (eight syntax errors, six unknown macros), 11
warnings, and 38 information notices. The parser and branch-limit notices
restrict static coverage. The warning about a `sockaddr_un` to `sockaddr` cast
at `derivation-builder.cc:1185` concerns the conventional `accept` API call; it
did not establish a high severity defect. Other warnings were not confirmed high
or critical. See
[scanner evidence](nix-package-2026-11-27-continued-scanner.txt) and
[raw Cppcheck XML](nix-package-2026-11-27-continued-cppcheck.xml).

Cppcheck does not provide dependency-advisory coverage. The prior Trivy scan of
the installed output recognized zero dependency inputs, and this continuation
did not obtain a supported advisory scan for the linked C++ components. It also
did not verify source-to-binary equivalence or runtime daemon authorization
under adversarial clients. Therefore the original partial status remains. No
source or configuration changed. Next step: use a vulnerability scanner with
exact native dependency/closure identity and validate binary provenance and
daemon behavior within an isolated test environment.
