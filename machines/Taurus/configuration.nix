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
    ../../modules/core/buildServer/server.nix
    ../../users/axiom
    ../../users/nix-worker
  ];

  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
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

  time.timeZone = vars.timezone;
  i18n.defaultLocale = vars.locale;
  system.PrimaryUser = "axiom";
  users = {
    mutableUsers = false;
    users.${vars.username} = {
      isNormalUser = true;
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      openssh.authorizedKeys.keys = [ vars.sshKey ];
    };
  };

  # Enable passwordless sudo.
  security.sudo.extraRules = [
    {
      users = [ vars.username ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  environment.systemPackages = with pkgs; [
    curl
    git
    vim
    wget
  ];

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
    };
  };

  # Disable autologin.
  services.getty.autologinUser = null;
  networking = {
    hostName = vars.hostname;
    firewall.allowedTCPPorts = [ 22 ];
    networkmanager.enable = true;
  };
  # Disable documentation for minimal install.
  documentation.enable = false;
  system.stateVersion = "24.11";
}
