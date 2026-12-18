{
  config,
  lib,
  pkgs,
  ...
}:

let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
in
{
  # DECLARATION: Enable Sway as a system login session. User-facing helper
  # packages live in Home Manager, while NixOS provides the compositor and
  # session integration.
  programs.sway = {
    enable = true;
    # KNOWLEDGE: Sway 1.12 re-applies output constraints when GTK repositions
    # a layer-shell popup, keeping Ironbar's sliding tray submenus on-screen
    # above a bottom bar.
    package = pkgs.sway;
    extraPackages = [ ];
    extraOptions = [ "--unsupported-gpu" ];
  };

  # DECLARATION: Keep login readable at native resolution without starting
  # user services.
  services.displayManager.regreet = {
    enable = true;
    # #WORKAROUND: Patch ReGreet's GTK layout because its settings do not support a shared left column.
    # Date: 2026-12-18
    # Status: https://github.com/rharish101/ReGreet/pull/181 Open; d36dd8e passes local upstream hooks and private headless Sway tests. CI action_required; await merge and release.
    # KNOWLEDGE: GTK CSS cannot reparent the independent overlays. Verify
    # clock, form and power styling before dropping the layout patch.
    package = pkgs.regreet.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ../files/greetd/regreet-layout.patch ];
    });
    font = {
      package = pkgs.local.sarasa-fixed-sc;
      name = "Sarasa Fixed SC";
      size = 16;
    };
    extraCss = ../files/greetd/regreet.css;
    settings = {
      GTK.application_prefer_dark_theme = true;
      background = {
        # KNOWLEDGE: Snapshot the selected Nutstore artwork into the store so
        # login does not depend on the home directory or the sync client
        # being available.
        path = "${../files/greetd/wallpaper.png}";
        fit = "Cover";
      };
      appearance.greeting_msg = "";
      widget.clock = {
        format = "%H:%M\n%A %d %B";
        resolution = "1s";
      };
    };
  };

  environment.etc."greetd/sway-config".source = pkgs.replaceVars ../files/greetd/sway-config {
    regreet = lib.getExe config.services.displayManager.regreet.package;
    swaymsg = "${pkgs.sway}/bin/swaymsg";
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.dbus}/bin/dbus-run-session ${pkgs.sway}/bin/sway --unsupported-gpu --config /etc/greetd/sway-config";
      user = "greeter";
    };
  };

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    # KNOWLEDGE: Use Wayland text-input coordinates instead of X11
    # coordinates so the candidate panel follows the cursor across rotated
    # displays.
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      # KNOWLEDGE: Include the zhwiki vocabulary imported by the extended
      # Rime dictionary.
      (fcitx5-rime.override {
        rimeDataPkgs = [
          rime-data
          rime-zhwiki
        ];
      })
      fcitx5-gtk
    ];
  };

  # DECLARATION: Avoid installing NixOS's unrelated default font bundle
  # alongside Sarasa.
  fonts.enableDefaultPackages = false;

  fonts.packages = with pkgs; [
    # DECLARATION: Reserve Zhongdou for punctuation and Sarasa for text.
    local.zhongdou-sans
    local.sarasa-fixed-sc
    local.blobmoji
    # DECLARATION: Install only the icon glyphs needed by nvim-web-devicons.
    nerd-fonts.symbols-only
  ];

  # DECLARATION: Use Sarasa Fixed SC across generic text families.
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Sarasa Fixed SC" ];
    serif = [ "Sarasa Fixed SC" ];
    monospace = [
      "Sarasa Fixed SC"
      "Symbols Nerd Font Mono"
    ];
    # KNOWLEDGE: Blobmoji keeps the upstream Noto Color Emoji family name for
    # application compatibility, even though this local package supplies the
    # glyphs.
    emoji = [ "Noto Color Emoji" ];
  };

  # KNOWLEDGE: Emoji fonts include ASCII digits for keycaps. Override the
  # generic alias after it loads and clear color and language preferences so
  # ordinary digits use Sarasa.
  fonts.fontconfig.confPackages = [
    (pkgs.writeTextFile {
      name = "fontconfig-text-before-emoji";
      destination = "/etc/fonts/conf.d/99-text-before-emoji.conf";
      text = ''
        <?xml version='1.0'?>
        <!DOCTYPE fontconfig SYSTEM 'urn:fontconfig:fonts.dtd'>
        <fontconfig>
          <match target="pattern">
            <test name="family" compare="eq">
              <string>Noto Color Emoji</string>
            </test>
            <edit name="family" mode="assign" binding="strong">
              <string>Sarasa Fixed SC</string>
            </edit>
            <edit name="family" mode="append" binding="strong">
              <string>Noto Color Emoji</string>
            </edit>
            <edit name="color" mode="delete"/>
            <edit name="lang" mode="delete"/>
          </match>
        </fontconfig>
      '';
    })
  ];

  # KNOWLEDGE: Prefer Zhongdou punctuation only for sans-serif. Text Editor
  # explicitly requests this family for prose; terminals keep Sarasa as their
  # monospace primary font so a punctuation-only face cannot determine their
  # cell size.
  fonts.fontconfig.localConf = ''
    <?xml version='1.0'?>
    <!DOCTYPE fontconfig SYSTEM 'urn:fontconfig:fonts.dtd'>
    <fontconfig>
    <match target="pattern">
      <test name="family" compare="eq">
        <string>sans-serif</string>
      </test>
      <edit name="family" mode="prepend" binding="strong">
        <string>Zhongdou Sans</string>
      </edit>
    </match>
    </fontconfig>
  '';

  # KNOWLEDGE: Steam needs system-level graphics integration, udev rules, and
  # libraries.
  programs.steam.enable = true;

  # DECLARATION: Install LocalSend while leaving firewall scope to
  # networking.nix's Wi-Fi rule.
  programs.localsend = {
    enable = true;
    openFirewall = false;
  };

  # KNOWLEDGE: Install Clash Verge through NixOS because service and TUN
  # modes require a privileged helper that cannot be configured solely
  # through Home Manager.
  programs.clash-verge = {
    enable = true;
    serviceMode = true;
    tunMode = true;
    autoStart = true;
  };

  # KNOWLEDGE: greetd inherits login's PAM configuration. A matching password
  # unlocks GNOME Keyring at login. The GCR prompter handles a different
  # password.
  services.gnome.gnome-keyring.enable = true;
  services.libinput.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.tumbler.enable = true;
  services.zeitgeist.enable = true;

  # EXPLANATION: Supply the packaged picker through the portal unit's
  # executable search path.
  systemd.user.services.xdg-desktop-portal-wlr.path = [ (noNetwork pkgs.rofi) ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      # EXPLANATION: The wlroots backend handles Sway screen sharing and
      # screenshots.
      xdg-desktop-portal-wlr
    ];
    wlr.settings.screencast = {
      chooser_type = "dmenu";
      chooser_cmd = "rofi -dmenu -p 'Select a source to share'";
    };
    config.common.default = [ "gtk" ];
  };
}
