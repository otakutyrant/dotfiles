{
  lib,
  makeWrapper,
  symlinkJoin,
}:

/**
  Wrap selected executables from a package with Qt's Fcitx input method.
*/
{
  package,
  executables,
  extraWrapperArgs ? [ ],
}:

# Sway implements text-input-v3 and input-method-v2, and Qt Wayland supports
# text-input-v3. That protocol has feature gaps in Qt (for example, it cannot
# query input direction), so selected applications keep using Fcitx's Qt
# module. Keep the override local to those executables instead of changing
# every process in the session.
symlinkJoin {
  name = "${lib.getName package}-with-fcitx-qt";
  paths = [ package ];
  nativeBuildInputs = [ makeWrapper ];

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  postBuild = ''
    for executable in ${lib.escapeShellArgs executables}; do
      if [[ ! -x "$out/bin/$executable" ]]; then
        echo "wrap-with-fcitx-qt: $out/bin/$executable is not executable" >&2
        exit 1
      fi

      wrapProgram "$out/bin/$executable" --set QT_IM_MODULE fcitx ${lib.escapeShellArgs extraWrapperArgs}
    done

    # Most desktop entries use a command from PATH. WPS instead embeds its
    # original Nix store path, which would bypass the wrappers above. Copy only
    # affected entries out of the symlink tree and point them at this package.
    if [[ -d "$out/share/applications" ]]; then
      for desktopEntry in "$out"/share/applications/*.desktop; do
        [[ -e "$desktopEntry" ]] || continue
        if grep -Fq '${package}/bin/' "$desktopEntry"; then
          cp --remove-destination "$(readlink -f "$desktopEntry")" "$desktopEntry"
          substituteInPlace "$desktopEntry" \
            --replace-fail '${package}/bin/' "$out/bin/"
        fi
      done
    fi
  '';

  inherit (package) meta;
}
