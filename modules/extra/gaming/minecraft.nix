{ inputs, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    prismlauncher
    jprofiler
    visualvm
    inputs.hytale.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
