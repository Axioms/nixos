{
  pkgs,
  config,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    rofi
  ];

  home-manager.users."${config.system.PrimaryUser}" = {
    programs.rofi = {
      enable = true;
      theme = ./theme.rasi;
      settings = {
        "show-icons" = true;
        "display-ssh" = " ";
        "display-run" = " ";
        "display-drun" = " ";
        "display-window" = " ";
        "display-combi" = " ";
        "display-calc" = " ";
        "display-emoji" = " ";
      };

      settings.modes = [
        "calc"
        "drun"
        "emoji"
        "filebrowser"
        "games"
        "keys"
        "nerdy"
        "run"
        "window"
      ];
        #{
        #  name = "vpn";
        #  path = lib.getExe pkgs.rofi-vpn;
        #}
        #{
        #  name = "bluetooth";
        #  path = lib.getExe pkgs.rofi-bluetooth;
        #}
        #{
        #  name = "Vol";
        #  path = lib.getExe pkgs.pwmenu;
        #}
      ];

      plugins = with pkgs; [
        pwmenu
        rofi-bluetooth
        rofi-calc
        rofi-emoji
        rofi-games
        rofi-nerdy
        rofi-network-manager
        rofi-vpn
      ];
    };
  };
}
