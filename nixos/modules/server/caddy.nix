{ config, pkgs, ... }:
let
  domain = "tiohome.world";
in
{
  services.caddy = {
    enable = true;

    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/caddy-dns/desec@v1.1.0" ];
      hash = "sha256-HrLRezw+q5+dRdJS662686n7xsImSxNb3UqlSo61R8E=";
    };

    virtualHosts."*.${domain}".extraConfig = ''
      tls {
        dns desec {
          token {env.DESEC_TOKEN}
        }

        propagation_delay 2m
        propagation_timeout 5m

        resolvers 1.1.1.1 1.0.0.1
      }

      @immich host immich.${domain}
      handle @immich { reverse_proxy 127.0.0.1:2283 }

      @bazarr host bazarr.${domain}
      handle @bazarr { reverse_proxy 127.0.0.1:6767 }

      @prowlarr host prowlarr.${domain}
      handle @prowlarr { reverse_proxy 127.0.0.1:9696 }

      @sonarr host sonarr.${domain}
      handle @sonarr { reverse_proxy 127.0.0.1:8989 }

      @radarr host radarr.${domain}
      handle @radarr { reverse_proxy 127.0.0.1:7878 }

      @couchdb host couchdb.${domain}
      handle @couchdb { reverse_proxy 127.0.0.1:5984 }

      @homeassistant host homeassistant.${domain}
      handle @homeassistant { reverse_proxy 127.0.0.1:8123 }

      @jellyfin host jellyfin.${domain}
      handle @jellyfin { reverse_proxy 127.0.0.1:8096 }

      @nextcloud host nextcloud.${domain}
      handle @nextcloud { reverse_proxy 127.0.0.1:8080 }

      @qbittorrent host qbittorrent.${domain}
      handle @qbittorrent { reverse_proxy 127.0.0.1:8090 }

      @glances host glances.${domain}
      handle @glances { reverse_proxy 127.0.0.1:61208 }

      @homepage host homepage.${domain}
      handle @homepage { reverse_proxy 127.0.0.1:3000 }

      @ntfy host ntfy.${domain}
      handle @ntfy { reverse_proxy 127.0.0.1:2586 }

      handle {
        abort
      }
    '';
  };

  systemd.services.caddy.serviceConfig.EnvironmentFile = "${config.sops.secrets.desec_token.path}";
}
