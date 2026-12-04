{ pkgs, ... }:

{
  # smart card
  services.pcscd.enable = true;

  environment.systemPackages = with pkgs; [
    yubico-pam
    yubico-piv-tool
    yubihsm-shell
    yubikey-touch-detector
    yubioath-flutter
    #yubikey-manager-qt
    #yubikey-personalization-gui
  ];
}
