{ config, pkgs, ... }:
{
  services.restic.backups.volumes-hetzner = {
    paths = [
      "/data/containers/"
    ];

    repository = "/data/share/restic-containers";
    passwordFile = config.sops.secrets.restic-password.path;

    initialize = true;

    timerConfig = {
      OnCalendar = "04:00";
      Persistent = true;
    };

    backupPrepareCommand = ''
      if ! ${pkgs.coreutils}/bin/ls /data/share >/dev/null 2>&1; then
        echo "ERROR: /data/share is unavailable; aborting backup."
        exit 1
      fi
    '';

    pruneOpts = [
      "--keep-last 5"
    ];
  };
}
