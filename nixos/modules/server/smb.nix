{ config, ... }:
let
  mount_opts = [
      "x-systemd.automount"
      "x-systemd.idle-timeout=60"
      "x-systemd.device-timeout=5s"
      "x-systemd.mount-timeout=5s"
      "credentials=${config.sops.secrets.smb_env.path}"
      "nofail"
      "mfsymlinks"
  ];
in
{
  fileSystems."/data/share" = {
    device = "//100.86.81.18/dps_share";
    fsType = "cifs";
    options = mount_opts ++ [ "uid=1000,gid=100" ];
  };

  fileSystems."/data/share_nextcloud" = {
    device = "//100.86.81.18/dps_share/nextcloud-data";
    fsType = "cifs";
    options = mount_opts ++ [
      "uid=33,gid=33"
      "file_mode=0770"
      "dir_mode=0770"
    ];
  };
}
