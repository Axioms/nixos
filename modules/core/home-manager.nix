{ inputs, ... }:

{
  programs.dconf.enable = true;
  home-manager = {
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "bak";
  };
}
