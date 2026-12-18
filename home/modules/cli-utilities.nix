{
  config,
  pkgs,
  ...
}:

let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
in
{
  home.packages = [
    config.programs.git.package
    pkgs.gh
    # KNOWLEDGE: secret-tool reaches the local Secret Service over D-Bus.
    (noNetwork pkgs.libsecret)
    pkgs.git-lfs

    config.programs.ssh.package

    # EXPLANATION: Yazi uses file for MIME detection.
    (noNetwork pkgs.file)
    (noNetwork pkgs.jq)

    config.programs.direnv.package

    # DECLARATION: Use CUDA on this NVIDIA host for SRT transcription without
    # a separate Python stack.
    (pkgs.whisper-cpp.override {
      cudaSupport = true;
    })

    config.programs.nushell.package
    config.programs.starship.package
    pkgs.local.nur
    pkgs.page
    # EXPLANATION: Yazi uses ouch for archive previews.
    (noNetwork pkgs.ouch)
    (noNetwork pkgs.vimv)
    (noNetwork pkgs.scc)
    (noNetwork pkgs.local.tree)
    (noNetwork pkgs.gnused)
    pkgs.macchina
    (noNetwork pkgs.clipcat)
    pkgs.rqbit

    pkgs.local.imageflow
    pkgs.local.oximedia
    (noNetwork pkgs.wiremix)

    pkgs.scowl
  ];
}
