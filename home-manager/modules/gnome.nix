{ config, pkgs, lib, ... }:
let
  wallpaperDir = ./wallpapers;
  setWallpaper = pkgs.writeShellScript "set-wallpaper" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.findutils pkgs.glib ]}
    img=$(find ${wallpaperDir} -type f \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' \) | shuf -n1)
    uri="file://$img"
    gsettings set org.gnome.desktop.background picture-uri "$uri"
    gsettings set org.gnome.desktop.background picture-uri-dark "$uri"
    gsettings set org.gnome.desktop.screensaver picture-uri "$uri"
  '';
in
{
  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface".color-scheme = "prefer-dark";
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = [
          "appindicatorsupport@rgcjonas.gmail.com"
          "tiling-assistant@leleat-on-github"
          "marcs14@gmail.com"
        ];
        favorite-apps = [
          "com.brave.Browser.desktop"
          "firefox.desktop"
          "org.gnome.Nautilus.desktop"
          "kitty.desktop"
          "spotify.desktop"
          "md.obsidian.Obsidian.desktop"
          "obsidian.desktop"
        ];
      };

      "org/gnome/desktop/background" = {
        picture-uri-dark = "file://${./wallpapers/wallpaper.jpg}";
        picture-options = "scaled";
        primary-color = "#000000";
        secondary-color = "#000000";
        color-shading-type = "solid";
      };

      "org/gnome/desktop/screensaver" = {
        picture-uri = "file://${./wallpapers/wallpaper.jpg}";
        picture-options = "scaled";
        lock-delay = lib.gvariant.mkInt32 900;
      };

      "org/gnome/desktop/session" = {
        idle-delay = lib.gvariant.mkInt32 300;
      };

      "org/gnome/desktop/interface" = {
        show-battery-percentage = true;
      };

      "org/gnome/shell/keybindings" = {
        show-screenshot-ui = [];
      };

      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
        ];
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        binding = "<Super>t";
        command = "${config.programs.kitty.package}/bin/kitty";
        name = "Shell";
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
        binding = "Print";
        command = "script --command \"${pkgs.flameshot}/bin/flameshot gui \" /dev/null";
        name = "Flameshot";
      };
    };
  };

  systemd.user.services.set-wallpaper = {
    Unit.Description = "Set a random wallpaper";
    Service = {
      Type = "oneshot";
      ExecStart = "${setWallpaper}";
    };
  };

  systemd.user.timers.set-wallpaper = {
    Unit.Description = "Periodically change wallpaper";
    Timer = {
      OnBootSec = "1min";
      OnUnitActiveSec = "5min";
      Unit = "set-wallpaper.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  home.packages = with pkgs; [
    gnomeExtensions.tiling-assistant
    gnomeExtensions.appindicator
    gnomeExtensions.power-tracker
  ];
}
