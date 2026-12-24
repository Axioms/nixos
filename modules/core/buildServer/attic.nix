#Attic: cache server, metadata, and tokens
{
  config,
  pkgs,
  inputs,
  ...
}:

let
  atticApiHost = "cache.taurus.axiom.local";
  atticBootstrapCache = "attic";
  atticClient = "${pkgs.attic-client}/bin/attic";
  atticEnvFile = "/run/attic/atticd-env";
  atticBootstrap = pkgs.writeShellScript "attic-bootstrap" (
    builtins.replaceStrings
      [
        "ATTICCLIENT"
        "atticBootstrapCache"
      ]
      [
        "${atticClient}"
        "${atticBootstrapCache}"
      ]
      (builtins.readFile ./AtticBootStrap.sh)
  );
in
{
  age.secrets.attic_token_rs256_secret_base64 = {
    mode = "0400";
    owner = "root";
    group = "root";
    rekeyFile = "${inputs.secrets}/Taurus/Attic/jwt_secret.age";
  };
  system.activationScripts."atticd-secrets" = ''
    configFile="${atticEnvFile}"
    atticToken=$(cat "${config.age.secrets.attic_token_rs256_secret_base64.path}")
    KeyId=$(cat "${config.age.secrets.garage_attic_key_id.path}")
    AccessKey=$(cat "${config.age.secrets.garage_attic_secret_key.path}")

    echo "ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=$atticToken" > "$configFile"
    echo "AWS_ACCESS_KEY_ID=$KeyId" >> "$configFile"
    echo "AWS_SECRET_ACCESS_KEY=$AccessKey" >> "$configFile"
    chmod 0400 "$configFile"
  '';

  services = {
    postgresql = {
      ensureDatabases = [ "atticd" ];
      ensureUsers = [
        {
          name = "atticd";
          ensureDBOwnership = true;
        }
      ];
    };
    atticd = {
      enable = true;
      package = pkgs.attic-server;
      environmentFile = atticEnvFile;
      settings = {
        listen = "127.0.0.1:8080";
        allowed-hosts = [
          atticApiHost
          "${atticBootstrapCache}.${atticApiHost}"
          "127.0.0.1:8080"
          "localhost:8080"
        ];
        api-endpoint = "https://${atticApiHost}/";
        substituter-endpoint = "https://${atticApiHost}/";

        database.url = "postgres:///atticd?host=/run/postgresql&user=atticd";

        storage = {
          type = "s3";
          region = "garage";
          bucket = "attic";
          endpoint = "https://s3.example.com";
        };
      };
    };
  };

  services.nginx.virtualHosts.${atticApiHost} = {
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
      proxyPass = "http://127.0.0.1:8080";
      extraConfig = ''
        client_max_body_size 0;
        proxy_request_buffering off;
        proxy_buffering off;
      '';
    };
  };

  systemd.services.atticd = {
    after = [ "garage-bootstrap.service" ];
    requires = [ "garage-bootstrap.service" ];
  };

  systemd.services.attic-bootstrap = {
    description = "Bootstrap the initial public Attic cache";
    wantedBy = [ "multi-user.target" ];
    after = [ "atticd.service" ];
    requires = [ "atticd.service" ];
    path = with pkgs; [
      coreutils
      findutils
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = atticBootstrap;
      StateDirectory = "attic-bootstrap";
    };
  };
}
