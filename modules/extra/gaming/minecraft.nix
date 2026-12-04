{ inputs, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    inputs.hytale.packages.${pkgs.stdenv.hostPlatform.system}.default
    prismlauncher
  ];
}
