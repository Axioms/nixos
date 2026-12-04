{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    birdtray
    bitwarden-desktop # TODO: Use Stable
    cinny-desktop
    cloudflare-speed-cli
    deskflow
    distrobox
    drawy
    element-desktop
    exfatprogs
    fastfetch
    fluffychat
    gdk-pixbuf
    guvcview
    jellyfin-desktop
    jq
    kdePackages.ark
    kdePackages.filelight
    kdePackages.kcalc
    kdePackages.kcmutils
    kdePackages.kmix
    kdePackages.dolphin
    linuxHeaders
    mission-center
    mpv
    ncdu
    nextcloud-client
    nvtopPackages.full
    obsidian # TODO: Use Stable
    p7zip
    proton-vpn
    qpwgraph
    sbctl
    statix
    statix
    streamcontroller
    syncthingtray
    unrar
    unstable.cloudflare-speed-cli
    unstable.grayjay
    unstable.openseachest
    unstable.sone
    unstable.streamcontroller
    unstable.wiremix
    usbutils
    usbeehive
    veracrypt
    vesktop
    wl-clicker
  ];

  programs = {
    nix-ld.enable = true;
    partition-manager.enable = true;
    localsend = {
      enable = true;
      openFirewall = true;
    };
  };

  environment.etc."xdg/openvfs/config.json".source = "${pkgs.openvfs}/etc/xdg/openvfs/config.json";
}
