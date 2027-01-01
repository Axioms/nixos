{
  pkgs,
  lib,
  config,
  ...
}:
{
  nix = {
    settings = {
      download-buffer-size = 524288000; # 500 MiB
      extra-system-features = [ "agenix-rekey" ];
    };
  };

  imports = [
    ./hardware.nix
    ./syncthing.nix
    ../../modules/kernel/cachy.nix
    ../../users/axiom
    ../../modules/core
    ../../modules/core/metrics
    ../../modules/extra/alien.nix
    ../../modules/extra/appimage.nix
    ../../modules/extra/kitty
    ../../modules/extra/libvirt
    ../../modules/extra/docker.nix
    ../../modules/extra/plymouth.nix
    ../../modules/extra/thunderbird
    ../../modules/extra/waydroid.nix
    ../../modules/extra/browsers/firefox.nix
    ../../modules/extra/browsers/chrome.nix
    ../../modules/extra/browsers/zen.nix
    ../../modules/extra/desktop
    ../../modules/extra/desktop/apps.nix
    ../../modules/extra/desktop/sddm.nix
    ../../modules/extra/desktop/plasma
    ../../modules/extra/desktop/hyprland
    ../../modules/extra/development
    ../../modules/extra/gaming/lutris.nix
    ../../modules/extra/gaming/steam.nix
    ../../modules/extra/gaming/sunshine.nix
    ../../modules/extra/gaming/moonlight.nix
    ../../modules/extra/gaming/minecraft.nix
    ../../modules/extra/gaming/vintage-story.nix
    ../../modules/extra/gaming/vr.nix
    ../../modules/extra/hardware/bluetooth.nix
    ../../modules/extra/hardware/keyboard.nix
    ../../modules/extra/hardware/smartcard.nix
    ../../modules/extra/hardware/switch.nix
  ];

  system.PrimaryUser = "axiom";
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        subject.isInGroup("users")
          && (
            action.id == "org.freedesktop.login1.reboot" ||
            action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
            action.id == "org.freedesktop.login1.power-off" ||
            action.id == "org.freedesktop.login1.power-off-multiple-sessions"
          )
        )
      {
        return polkit.Result.YES;
      }
    });
  '';

  age.rekey = {
    hostPubkey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCyMVFEoo4mdabDl87ZG+6lvNf04YKmoFPNTbtu6hXZPOs9GNLPMvoYJjSmlI4yh1xSk1DxGGtYFvBHFyvdpqwruHJeYVDqQNvrW0OjorU6eTKMmljv02dUf71rXyF8z2MZJYNT2QqOm+t5C5kj8k73sZXPDA3bE7HxKS2043CcS2MkHVZJcLLO8+S0cLMTv7dWgRRru+yX5Hg3XUAMLBI3ABav90M7QFm4OvsMGudT5qrzbUC+cyADkii0o0DOpzZEG/dECwtwhbPoP3leWThqz/FMwmbmK4fxyJ2NJRAbL1X07l4OnLOlyzyiRgA/pSNJzRWzv95nB5V1PhVdn7lUGKS3CeLjawZdP8vECH2zLHqoJNrcDwLUzE0ZM3vcJd7ene/7SNgUyttAWdXlv8FlzLR3fIWlRuiQz2f4TANjI45PjR80aRriUqASZubyFERAt/JM4jZSYr2jzEmIWCjWZ04QaI632qSgUkzfVSLcSdUgfvqMvTkTAK72Gmu51Ts= root@Virgo";
  };

  networking = {
    firewall.enable = false;
    interfaces.enp12s0.wakeOnLan = {
      policy = [ "magic" ];
      enable = true;
    };

    hostName = "Virgo"; # Define your hostname.
  };

  cockpit.origins = [
    "https://virgo.local.axioms.dev"
  ];
  plymouth.theme = "cubes";
  hyprland.settings = {
    monitor = ''
      hl.monitor({output = "DP-3", mode = "3840x2160@59.94Hz", position = "0x0", scale = "1"})
      hl.monitor({output = "DP-2", mode = "3840x2160@120", position = "3840x0", scale = "1"})
      hl.monitor({output = "HDMI-A-1", mode = "3840x2160@60", position = "7680x0", scale = "1"})
    '';
    autostart = [
      "dbus-update-activation-environment --all"
      "rm -rf ~/.config/chromium"
      "rm -rf ~/.cache/chromium"
      "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init & kwalletd6 & kded5 & (${pkgs.unstable.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1 || ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent) & nm-applet" # Start KWallet
      "${pkgs.bash}/bin/bash -c 'while ! dbus-send --session --dest=org.freedesktop.DBus --type=method_call --print-reply /org/freedesktop/DBus org.freedesktop.DBus.ListNames | grep org.kde.StatusNotifierWatcher; do sleep 0.1; done'" # Fix for waybar tray not working
      "XDG_MENU_PREFIX=arch- kbuildsycoca6" # Stupid Dolphin Open With being empty fix
      "setpriv --ambient-caps -all ${lib.getExe pkgs.steam} -silent"
      #"${pkgs.dunst}/bin/dunst -config ${../../modules/extra/desktop/hyprland/dunst/dunstrc}"
      "hyprpaper &"
      "wl-paste --type text --watch cliphist store &"
      "wl-paste --type image --watch cliphist store &"
      "hypridle &"
      "nm-applet &"
      "blueman-tray &"
      "${pkgs.kdePackages.kdeconnect-kde}/bin/kdeconnectd &"
      "systemctl --user import-environment"
      "exec-once=dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
      "${pkgs.bash}/bin/bash -c 'sleep 2.5 ; nextcloud &'"
      "systemctl --user restart xdg-desktop-portal-hyprland.service"
      "systemctl --user restart xdg-desktop-portal-wlr"
      "${pkgs.bash}/bin/bash -c 'sleep 3; systemctl --user start hyprpaper-wallpaper.service'"
      "${pkgs.bash}/bin/bash -c 'sleep 4; systemctl --user start wallpaper.timer'"
      "ddcutil --display 1 setvcp 10 100"
      "ddcutil --display 2 setvcp 10 100"
      "ddcutil --display 3 setvcp 10 100"
      "${pkgs.thunderbird-latest}/bin/thunderbird"
      "tail-tray"
      "sleep 100 && python ~/Documents/git/streamdeck-pipewire/SwitchSink.py SinkToSink"
      "sleep 15 && streamcontroller -b"
      "localsend_app --hidden &"
      # Fix dynamic cursor showing 2 cursors remove once upstream fixed
      "hyprctl eval \\\"hl.config({plugin = {dynamic_cursors ={enabled = false}}})\\\" && hyprctl eval \\\"local pos = hl.get_cursor_pos();hl.dispatch(hl.dsp.cursor.move({x=0,y=0}));hl.dispatch(hl.dsp.cursor.move(pos))\\\" && hyprctl eval \\\"hl.config({plugin = {dynamic_cursors ={enabled = true}}})\\\""
    ];
  };

  alloy.settings = {
    prometheusDomain = "prometheus.local.axioms.dev";
    lokiDomain = "loki.local.axioms.dev";
  };

  tailscale.extraSetFlags = [
    "--accept-dns=false"
    "--login-server=https://tailscale.axioms.dev"
    "--operator=${config.system.PrimaryUser}"
    "--ssh"
  ];

  system.stateVersion = "25.05"; # Did you read the comment?
}
