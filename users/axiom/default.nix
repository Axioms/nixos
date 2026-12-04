{
  pkgs,
  ...
}:

{
  imports = [
    ../../modules/extra/tmux.nix
  ];
  programs.zsh.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users = {
    groups = {
      libvirtd.members = [ "axiom" ];
      axiom = {
        members = [ "axiom" ];
        name = "axiom";
        gid = 1000;
      };
      plugdev = {
        members = [ "axiom" ];
        name = "plugdev";
      };
    };
    users.axiom = {
      isNormalUser = true;
      shell = pkgs.zsh;
      description = "axiom";
      group = "axiom";
      extraGroups = [
        "audio"
        "docker"
        "input"
        "kvm"
        "libvirt"
        "libvirt-qemu"
        "networkmanager"
        "pipewire"
        "qemu"
        "rtkit"
        "sshuser"
        "tty"
        "usbmux"
        "wheel"
      ];
    };
  };

  home-manager.users.axiom = _: {
    programs.zsh.enable = true;

    dconf.settings = {
      "org/virt-manager/virt-manager/connections" = {
        autoconnect = [ "qemu:///system" ];
        uris = [ "qemu:///system" ];
      };
    };
    programs.home-manager.enable = true;
    #programs.bash.enable = true;
    # The state version is required and should stay at the version you
    # originally installed.
    home.stateVersion = "24.11";
  };
}
