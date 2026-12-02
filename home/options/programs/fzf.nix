{ ... }:

{
  programs.fzf = {
    enable = true; # Fuzzy search.
    defaultCommand = "fd --type f --strip-cwd-prefix --hidden --follow --exclude .git";
    fileWidget.command = "fd --type f --strip-cwd-prefix --hidden --follow --exclude .git";
  };
}
