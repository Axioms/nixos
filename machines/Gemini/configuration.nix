{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware.nix
    ../../modules/core
    ../../users/axiom
    ../../users/nix-worker
  ];
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
  };

  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
    extra-system-features = [ "agenix-rekey" ];
  };

    systemd.targets.multi-user.enable = true;
  system.PrimaryUser = "axiom";

  networking.hostName = "Gemini";
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  networking.networkmanager.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."axiom" = {
    isNormalUser = true;
    description = "axiom";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      kdePackages.kate
      #  thunderbird
    ];
  };
  tailscale.extraSetFlags = [
    "--accept-dns=false"
    "--login-server=https://tailscale.axioms.dev"
    "--operator=${config.system.PrimaryUser}"
    "--ssh"
  ];
  system.stateVersion = "26.11";

}
