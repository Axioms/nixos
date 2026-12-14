_:

{
  programs.dconf.enable = true;
  home-manager = {
    useGlobalPkgs = true;
    backupFileExtension = "bak";
  };
}
