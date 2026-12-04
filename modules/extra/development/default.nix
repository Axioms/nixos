{ pkgs, config, ... }:

{

  imports = [
    ./vscode.nix
    ./zed.nix
  ];

  nixpkgs.config.android_sdk.accept_license = true;
  environment.systemPackages = with pkgs; [
    android-tools
    arduino-core
    arduino-ide
    arduino-language-server
    bruno
    deadnix
    filezilla
    git
    godot
    just
    kdePackages.isoimagewriter
    meld
    nil
    niv
    nixd
    nixfmt
    octave
    optnix
    postman
    qFlipper
    rust-bin.stable.latest.default
    rust-bin.stable.latest.rust-src
    scrcpy
    sdrpp
    solvespace
    unstable.hyprls
  ];
  home-manager.users."${config.system.PrimaryUser}" = {
    programs = {
      direnv = {
        enable = true;
        enableBashIntegration = true; # see note on other shells below
        nix-direnv.enable = true;
      };
    };
  };
}
