{ pkgs, config, ... }:

{
  environment.systemPackages = with pkgs; [
    btop
    curl
    exfatprogs
    fastfetch
    git
    just
    linuxHeaders
    multipath-tools
    ncdu
    nix-output-monitor
    nvd
    p7zip
    sbctl
    statix
    statix
    unrar
    unstable.openseachest
    usbutils
    usbeehive
    vulnix
  ];
}
