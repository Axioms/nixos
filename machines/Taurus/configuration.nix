{
  config,
  lib,
  pkgs,
  ...
}:

let
  vars = import ./vars.nix;
in
{
  imports = [
    ./hardware.nix
    ./diskio.nix
    ../../modules/core
    ../../modules/core/metrics
    ../../modules/core/buildServer/server.nix
    ../../users/axiom
    ../../users/nix-worker
  ];

  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
    extra-system-features = [ "agenix-rekey" ];
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
  };

  systemd.targets.multi-user.enable = true;
  system.PrimaryUser = "axiom";
  users = {
    users.${vars.username} = {
      openssh.authorizedKeys.keys = [ vars.sshKey ];
    };
  };

  alloy.settings = {
    prometheusDomain = "prometheus.axioms.dev";
    lokiDomain = "loki.axioms.dev";
  };

  cockpit.origins = [
    "https://Taurus.local.axioms.dev"
  ];

  age.rekey = {
    hostPubkey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC28eKhMGEoI+fBoFjSin5hY6kisIs/Nyinz8oKiizKUPv/iW5MevEv62CfAkL/B2V8Avf5zfzdvDO8P6QPSoDMrF95SLKihpM9pltrArbbtG6TlQeQv9jPXK9fakR0CMqDxhZ7tq5uIqKbnjFzHQ6uWDKVA7wpWqSzvMafZb2xpSMN9psGP6zPKiWuaQ5psfZ8AWBoBADkjISxWoMxt23jFPntWUIo2Jaa3eC4CGPt3RjDOWJaZ72VIq6HNFcBFKuyWCjsRtaG1uPoZGNyZgozjwB9EAB+/1AHReaHQef8cJJE8JHjsO4DuPwjmp50CPQ6b9D4ZA6WMba5s39o1dr7J8wiSVRW10LEyXk1Su5Zi+pa65t/hGuKN4Yyhz5kiWcDm+5erPn53ZpeBSf+YmgSSyO+s+2w1F/RmQn4Br4fZHYv+vt5EtZYiMrjCqLBGvfB/LTUsOOeM/x4fvEKuCJR9FTdA34cS+0lV2MEcKBZAJBmXoZUcx2GZtAECza2vF8YM8+X3MeO0uFecCKZZQXzGfXiCTsEbqwmKsvzAQKRbTr0am81jPjGHB4ULMsJZBWusjyP0mJ7vxvk8CO38DRcdLQRPwROUJVx8iJKyxN4RAb4UZFDrlQCGzPg10b9ziLajtoWCUISuHTUL09CpxeonsHrzWDvXsb9BDmFhcv69w== root@Taurus";
  };
  # Enable passwordless sudo.
  security.sudo.extraRules = [
    {
      users = [ "axiom" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # Disable autologin.
  services.getty.autologinUser = null;
  networking = {
    hostName = vars.hostname;
    firewall.allowedTCPPorts = [ 22 ];
    networkmanager.enable = true;
  };

  tailscale.extraSetFlags = [
    "--accept-dns=false"
    "--login-server=https://tailscale.axioms.dev"
    "--operator=${config.system.PrimaryUser}"
    "--ssh"
  ];
  # Disable documentation for minimal install.
  documentation.enable = false;
  system.stateVersion = "24.11";
}
