{ pkgs, ... }:

{
  programs.kitty = {
    enable = true;
    package = pkgs.kitty;
    keybindings = {
      # KNOWLEDGE: Passing Ctrl+V through lets neo-tree open a vertical
      # split. Direct paste attempts to edit a read-only buffer and raises
      # E21.
      "ctrl+v" = "send_text all \\x16";
      "ctrl+shift+v" = "paste_from_clipboard";
    };
    settings = {
      enabled_layouts = "splits, horizontal, vertical, grid";
      scrollback_pager = "page";
      tab_bar_style = "powerline";
      tab_title_template = "{index} : {title}";
      background_opacity = "0.8";
      allow_remote_control = "yes";
      # DECLARATION: Keep the cursor blinking even after long periods of
      # inactivity.
      cursor_stop_blinking_after = "0";
      cursor = "#00ffff";
      cursor_text_color = "background";
      cursor_blink_interval = "0.5";
    };
  };
}
