{ pkgs, ... }:
{
  virtualisation.oci-containers.containers = {
    bazarr = {
      image = "linuxserver/bazarr:1.6.2";
      autoStart = true;
      ports = [ "127.0.0.1:6767:6767/tcp" ];
      volumes = [
        "/data/containers/bazarr/config:/config"
        "/data/media:/media"
      ];
      extraOptions = [ "--network=arr" ];
    };

    sonarr = {
      image = "linuxserver/sonarr:4.0.20";
      autoStart = true;
      ports = [ "127.0.0.1:8989:8989/tcp" ];
      volumes = [
        "/data/containers/sonarr/config:/config"
        "/data/media:/media"
      ];
      extraOptions = [ "--network=arr" ];
    };

    radarr = {
      image = "linuxserver/radarr:7.0.3";
      autoStart = true;
      ports = [ "127.0.0.1:7878:7878/tcp" ];
      volumes = [
        "/data/containers/radarr/config:/config"
        "/data/media:/media"
      ];
      extraOptions = [ "--network=arr" ];
    };

    prowlarr = {
      image = "linuxserver/prowlarr:3.1.0";
      autoStart = true;
      ports = [ "127.0.0.1:9696:9696/tcp" ];
      volumes = [
        "/data/containers/prowlarr/config:/config"
        "/data/media:/media"
      ];
      extraOptions = [ "--network=arr" ];
    };
  };

  systemd.services.create-arr-network = {
    wantedBy = [ "multi-user.target" ];

    serviceConfig.Type = "oneshot";

    script = ''
      ${pkgs.docker}/bin/docker network inspect arr >/dev/null 2>&1 || \
      ${pkgs.docker}/bin/docker network create arr
    '';
  };
}
