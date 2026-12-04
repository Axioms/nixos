{
  pkgs,
  ...
}:

{
  # Enable the KDE Plasma Desktop Environment.
  services.desktopManager.plasma6.enable = true;
  services.desktopManager.plasma6.enableQt5Integration = true;

  environment.systemPackages = with pkgs; [
    kdePackages.baloo
    kdePackages.baloo-widgets
    kdePackages.breeze
    kdePackages.breeze-gtk
    kdePackages.breeze-icons
    kdePackages.dolphin
    kdePackages.dolphin-plugins
    kdePackages.kdeplasma-addons
    kdePackages.kservice
    kdePackages.plasma-workspace
    kdePackages.sddm-kcm
    kdePackages.wallpaper-engine-plugin
    kde-rounded-corners
    tela-icon-theme
  ];
}
