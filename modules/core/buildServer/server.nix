{ pkgs, config, ... }:

{
  imports = [
    ./attic.nix
    ./garage.nix
  ];

  users.users.nix-worker = {
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBCsTelaj2QNA0zqbTm64q8Y7NLF91Ec5184hOLgBFKNcfBdXb34Fn5Xp72vxDboyabdvqkg2JA7TLaa2Qkb7FgEQMhIzGPmEOqJC0fc1PrJEqOAWLRbemIArj2dpvdcIZQ== root@Virgo"
    ];
  };
  users.groups.nix-worker = { };
  nix = {
    nrBuildUsers = 64;
    settings = {
      trusted-users = [ "nix-worker" ];

      min-free = 10 * 1024 * 1024;
      max-free = 200 * 1024 * 1024;

      max-jobs = "auto";
      cores = 0;
    };
  };

  systemd.services.nix-daemon.serviceConfig = {
    MemoryAccounting = true;
    MemoryMax = "90%";
    OOMScoreAdjust = 500;
  };

  boot.binfmt.emulatedSystems = [
    "x86_64-linux"
  ];
}
