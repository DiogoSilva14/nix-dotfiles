{ config, pkgs, ... }:
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  services.tailscale.enable = true;
  boot.supportedFilesystems = [ "ntfs" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  environment.systemPackages = [ pkgs.cifs-utils ];
  fileSystems."/mnt/photography" = {
    device = "//100.86.81.18/dps_share/photography";
    fsType = "cifs";
    options = [
      "uid=1000,gid=100"
      "file_mode=0770"
      "dir_mode=0770"
      "x-systemd.automount"
      "x-systemd.idle-timeout=60"
      "x-systemd.device-timeout=5s"
      "x-systemd.mount-timeout=5s"
      "credentials=${config.sops.secrets.smb_env.path}"
      "nofail"
    ];
  };
}
