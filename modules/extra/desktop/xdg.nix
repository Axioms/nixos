{
  pkgs,
  inputs,
  config,
  ...
}:
{

  environment = {
    sessionVariables.DEFAULT_BROWSER = "${inputs.zen-browser.packages.x86_64-linux.beta}/bin/zen-beta";
    pathsToLink = [
      "/share/xdg-desktop-portal"
      "/share/applications"
    ];
  };
  # Portals use echo $XDG_DATA_DIRS to find and xdg-mime or file -i
  home-manager.users."${config.system.PrimaryUser}" = {
    xdg = {
      mimeApps = {
        enable = true;
        associations.added = {
          "inode/directory" = [ "org.kde.dolphin.desktop" ];
          "application/zip" = [ "org.kde.ark.desktop" ];
          "text/csv" = [ "codium.desktop" ];
          "text/x-c" = [ "codium.desktop" ];
          "text/plain" = [ "org.kde.kate.desktop" ];
          "application/json" = [ "org.kde.kate.desktop" ];
        };

        defaultApplications = {
          "inode/directory" = [ "org.kde.dolphin.desktop" ];
          "application/zip" = [ "org.kde.ark.desktop" ];
          "text/csv" = [ "codium.desktop" ];
          "text/x-c" = [ "codium.desktop" ];
          "text/plain" = [ "org.kde.kate.desktop" ];
          "application/json" = [ "org.kde.kate.desktop" ];
          "image/*" = [ "org.kde.gwenview.desktop" ];
          "image/png" = [ "org.kde.gwenview.desktop" ];
          "image/jpeg" = [ "org.kde.gwenview.desktop" ];
          "image/gif" = [ "org.kde.gwenview.desktop" ];
        };
      };

      #FIXME: Undo When DeskFlow Works on Stable
      portal = {
          common = {
            default = [
              "gnome"
              "gtk"
              "hyprland"
              "kde"
            ];
          };
          common."org.freedesktop.impl.portal.Secret" = [ "kwallet" ];
          common."org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
          kde = {
            default = [
              "gnome"
              "gtk"
              "kde"
            ];
            "org.freedesktop.portal.FileChooser" = [ "kde" ];
            "org.freedesktop.portal.OpenURI" = [ "kde" ];
          };
        };
        extraPortals = [
          "hyprland"
          "kdePackages.kwallet"
          "kdePackages.xdg-desktop-portal-kde"
          "xdg-desktop-portal-gtk"
        ];
        configPackages = [
          "hyprland"
          "kdePackages.plasma-workspace"
        ];
      };
    };
  };

  xdg.menus.enable = true;
  xdg.mime.enable = true;

  # A cool app to test a DE for which portals it support
  # https://flathub.org/apps/com.belmoussaoui.ashpd.demo
  environment.systemPackages = with pkgs; [
    ashpd-demo
    waycheck
  ];
}
