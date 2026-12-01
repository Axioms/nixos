{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    birdtray
    bitwarden-desktop # TODO: Use Stable
    deskflow
    jellyfin-desktop
    kdePackages.ark
    kdePackages.filelight
    kdePackages.kcmutils
    kdePackages.dolphin
    mission-center
    mpv
    kdePackages.kmix
    qpwgraph
    nextcloud-client
    nvtopPackages.full
    proton-vpn
    unstable.sone
    unstable.streamcontroller
    distrobox
    syncthingtray
    vesktop
    #ventoy-bin-full
    veracrypt
    wl-clicker
    unstable.wiremix
    jq
    unstable.grayjay
    obsidian # TODO: Use Stable
    guvcview
    drawy
    kdePackages.kcalc
    element-desktop
    fluffychat
    cinny-desktop
    gdk-pixbuf
    unstable.cloudflare-speed-cli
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
