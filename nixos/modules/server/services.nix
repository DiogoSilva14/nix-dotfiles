{ pkgs, ... }:
{
  services.openssh.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  services.glances = {
    enable = true;
    openFirewall = false;
    extraArgs = [ "-w" "--bind" "127.0.0.1" ];
  };

  system.autoUpgrade = {
    enable = true;
    flake = "/home/dps/nix-dotfiles/";
    flags = [
      "--print-build-logs"
    ];
    dates = "00:00";
    randomizedDelaySec = "5min";
  };

  systemd.services.nixos-upgrade = {
    serviceConfig.ExecStopPost = [
      "${pkgs.writeShellScript "nixos-upgrade-finished" ''
        if [ "$SERVICE_RESULT" = "success" ]; then
          ${pkgs.ntfy-sh}/bin/ntfy publish \
            --title "NixOS update successful" \
            https://ntfy.tiohome.world/dps_alerts \
            "The NixOS automated update was successful"
        else
          ${pkgs.ntfy-sh}/bin/ntfy publish \
              --title "NixOS update failed" \
              --priority 5 \
              https://ntfy.tiohome.world/dps_alerts \
              "The NixOS automated update failed"
        fi
      ''}"
    ];
  };

  environment.etc."gitconfig".text = ''
    [safe]
        directory = /home/dps/nix-dotfiles
  '';

  imports = [ ./containers/bundle.nix ];
}
