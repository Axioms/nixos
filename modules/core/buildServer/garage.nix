#Garage: S3 backend for NAR storage
{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  garageS3Host = "s3.taurus.axiom.local";
  garageZone = "est1";
  garageCapacity = "100G";

  garageBootstrap = pkgs.writeShellScript "garage-bootstrap" (
    builtins.replaceStrings
      [
        "GARAGEPACKAGE"
        "garageZone"
        "garageCapacity"
        "garage_attic_key_id_path"
        "garage_attic_secret_key_path"
      ]
      [
        "${config.services.garage.package}"
        "${garageZone}"
        "${garageCapacity}"
        "${config.age.secrets.garage_attic_key_id.path}"
        "${config.age.secrets.garage_attic_secret_key.path}"
      ]
      (builtins.readFile ./GarageBootStrap.sh)
  );
in
{
  options = {
    network-module.bridge.devices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
    };
  };
  config = {
    users.users.garage = {
      isSystemUser = true;
      group = "garage";
      description = "Garage object storage service";
    };
    users.groups.garage = { };

    age.secrets = {
      garage_rpc_secret = {
        mode = "0400";
        owner = "garage";
        group = "garage";
        rekeyFile = "${inputs.secrets}/Taurus/Garage/rpc_secret.age";
      };

      garage_admin_token = {
        mode = "0400";
        owner = "garage";
        group = "garage";
        rekeyFile = "${inputs.secrets}/Taurus/Garage/admin_token.age";

      };

      garage_metrics_token = {
        mode = "0400";
        owner = "garage";
        group = "garage";
        rekeyFile = "${inputs.secrets}/Taurus/Garage/metrics_token.age";
      };

      garage_attic_key_id = {
        rekeyFile = "${inputs.secrets}/Taurus/Garage/attic_key_id.age";
      };
      garage_attic_secret_key = {
        rekeyFile = "${inputs.secrets}/Taurus/Garage/attic_secret_key.age";

      };
    };
    services.garage = {
      enable = true;
      package = pkgs.garage_2;
      logLevel = "info";

      settings = {
        replication_factor = 1;
        db_engine = "sqlite";

        rpc_bind_addr = "127.0.0.1:3901";
        rpc_public_addr = "127.0.0.1:3901";
        rpc_secret_file = config.age.secrets.garage_rpc_secret.path;

        allow_world_readable_secrets = false;

        s3_api = {
          api_bind_addr = "127.0.0.1:3900";
          s3_region = "garage";
        };

        admin = {
          api_bind_addr = "127.0.0.1:3903";
          admin_token_file = config.age.secrets.garage_admin_token.path;
          metrics_token_file = config.age.secrets.garage_metrics_token.path;
        };
      };
    };

    systemd.services.garage.serviceConfig = {
      DynamicUser = false;
      User = "garage";
      Group = "garage";
    };

    services.nginx.virtualHosts.${garageS3Host} = {
      forceSSL = true;
      enableACME = true;
      acmeRoot = null;
      listen = [
        {
          addr = "100.64.0.1";
          port = 443;
          ssl = true;
        }
        {
          addr = "100.64.0.1";
          port = 80;
          ssl = false;
        }
      ];
      locations."/" = {
        proxyPass = "http://127.0.0.1:3900";
        extraConfig = ''
          client_max_body_size 0;
          proxy_request_buffering off;
          proxy_buffering off;
        '';
      };
    };

    systemd.services.garage-bootstrap = {
      description = "Bootstrap Garage layout and Attic bucket";
      wantedBy = [ "multi-user.target" ];
      after = [ "garage.service" ];
      requires = [ "garage.service" ];
      path = with pkgs; [
        coreutils
        gnugrep
        gnused
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = garageBootstrap;
      };
    };
  };
}
