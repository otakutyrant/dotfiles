{
  bubblewrap,
  lib,
  makeWrapper,
  symlinkJoin,
}:

/**
  Wrap every executable in a package with a private network namespace.

  The filesystem remains available so the package retains its ordinary local
  file behavior. This blocks direct network sockets, but host Unix sockets may
  still provide access to network-capable services.

  Bubblewrap creates a user namespace for an unprivileged caller, applies
  no_new_privs, and marks bind mounts nosuid. A helper that relies on setuid or
  file capabilities therefore cannot gain its host privileges. Do not wrap
  programs whose core operation needs such a helper, including Linux-PAM clients
  such as screen lockers that call `/run/wrappers/bin/unix_chkpwd` to read
  `/etc/shadow`, and tools that escalate through `pkexec`, `run0`,
  `fusermount`, or `newuidmap`.
*/
package:

symlinkJoin {
  name = "${lib.getName package}-without-network";
  paths = map (output: package.${output}) (package.meta.outputsToInstall or [ "out" ]);
  nativeBuildInputs = [ makeWrapper ];

  # no-bash-allow: Nix stdenv runs this wrapper phase through its shell interface.
  postBuild = ''
    if [[ ! -d "$out/bin" ]]; then
      echo "no-network: package has no bin directory" >&2
      exit 1
    fi

    wrapped=0
    for executable in "$out"/bin/*; do
      if [[ ! -f "$executable" || ! -x "$executable" ]]; then
        continue
      fi

      executableName="$(basename "$executable")"
      rm -- "$executable"
      makeWrapper ${bubblewrap}/bin/bwrap "$executable" \
        --add-flags "--unshare-net" \
        --add-flags "--bind / /" \
        --add-flags "--proc /proc" \
        --add-flags "--dev-bind /dev /dev" \
        --add-flags "-- ${package}/bin/$executableName"
      wrapped=$((wrapped + 1))
    done

    if [[ "$wrapped" -eq 0 ]]; then
      echo "no-network: package has no executable files in bin" >&2
      exit 1
    fi

    # KNOWLEDGE: Desktop entries with store-absolute Exec or TryExec paths
    # otherwise bypass the profile wrappers when launched by the application
    # menu.
    if [[ -d "$out/share/applications" ]]; then
      for desktopEntry in "$out"/share/applications/*.desktop; do
        [[ -e "$desktopEntry" ]] || continue
        if grep -Fq '${package}/bin/' "$desktopEntry"; then
          desktopSource="$(readlink -f "$desktopEntry")"
          unlink "$desktopEntry"
          cp "$desktopSource" "$desktopEntry"
          substituteInPlace "$desktopEntry" \
            --replace-fail '${package}/bin/' "$out/bin/"
        fi
      done
    fi
  '';

  meta = package.meta // {
    outputsToInstall = [ "out" ];
  };
}
