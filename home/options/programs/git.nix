{
  config,
  lib,
  pkgs,
  ...
}:

let
  githubHelper = "!${lib.escapeShellArg "${config.home.homeDirectory}/.local/bin/gh"} auth git-credential";
in
{
  # User-wide Git settings. Home Manager renders this to ~/.config/git/config.
  programs.git = {
    enable = true;
    package = pkgs.git;
    settings = {
      alias = {
        c = "commit";
        d = "diff";
        # Keep Difftastic opt-in: ordinary `git diff` remains available when a
        # conventional patch is more useful than a syntax-aware review.
        dft = "-c diff.external=difft diff";
        ds = "-c diff.external=difft show --ext-diff";
        dl = "-c diff.external=difft log -p --ext-diff";
        s = "status";
        g = "log --name-only --graph --all --date=format-local:'%Y-%m-%d %H:%M:%S' --format='%C(auto)%h%d %cd %s'";
        l = "log --name-only";
      };
      # Use the host wrapper even when Git runs outside interactive Nushell.
      credential = {
        "https://github.com".helper = [
          ""
          githubHelper
        ];
        "https://gist.github.com".helper = [
          ""
          githubHelper
        ];
      };
      filter.lfs = {
        clean = "git-lfs clean -- %f";
        smudge = "git-lfs smudge -- %f";
        process = "git-lfs filter-process";
        required = true;
      };
      status.showStash = true;
      user = {
        name = "otakutyrant";
        email = "otakutyrant@gmail.com";
      };
    };
  };
}
