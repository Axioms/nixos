{
  pkgs,
  ...
}:

{
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users = {
    groups = {
      libvirtd.members = [ "nix-worker" ];
      nix-worker = {
        members = [ "nix-worker" ];
        name = "nix-worker";
      };
    };
    users.nix-worker = {
      useDefaultShell = true;
      isSystemUser = true;
      description = "nix-worker";
      group = "nix-worker";
      extraGroups = [
        "sshuser"
      ];
    };
  };

  home-manager.users.nix-worker = _: {
    programs.home-manager.enable = true;
    home.stateVersion = "24.11";
  };

}
