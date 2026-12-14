{
  inputs,
  pkgs,
  lib,
  ...
}:

{
  nixpkgs = {
    config = {
      allowBroken = false;
      allowUnfree = true;
    };
    overlays = [
      inputs.nix-vscode-extensions.overlays.default
      inputs.agenix-rekey.overlays.default
      inputs.rust-overlay.overlays.default
      inputs.vintagestory.overlays.default
      inputs.alien.overlays.default
      (final: prev: {
        stable = import inputs.nixpkgs-stable {
          inherit (final.stdenv.hostPlatform) system;
          inherit (final) config;
          allowUnfree = true;
        };

        unstable = import inputs.nixpkgs-unstable {
          inherit (final.stdenv.hostPlatform) system;
          inherit (final) config;
          allowUnfree = true;
        };

        element-desktop = prev.element-desktop.overrideAttrs (oldAttrs: {
          desktopItems = [
            (pkgs.makeDesktopItem {
              name = "element-desktop";
              exec = "element-desktop --password-store=\"kwallet6\" %u";
              icon = "element";
              desktopName = "Element";
              genericName = "Matrix Client";
              comment = oldAttrs.meta.description;
              categories = [
                "Network"
                "InstantMessaging"
                "Chat"
              ];
              startupWMClass = "Element";
              mimeTypes = [
                "x-scheme-handler/element"
                "x-scheme-handler/io.element.desktop"
              ];
            })
          ];

        });

        # java 8 flake is broken, use this instead 7/15
        jdk8 = final.openjdk8-bootstrap;
        # cockpit storage module
        udisks2 = prev.udisks2.overrideAttrs (oldAttrs: {
          configureFlags =
            oldAttrs.configureFlags
            ++ (
              if pkgs.stdenv.hostPlatform.isAarch64 then
                [ ]
              else
                [
                  "--enable-btrfs"
                  "--enable-lvm2"
                ]
            );
        });

        jellyfin-desktop = prev.jellyfin-desktop.overrideAttrs (oldAttrs: {
          # TODO: remove once jellydin desktop v3 is released
          qtWrapperArgs = oldAttrs.qtWrapperArgs ++ [
            "--set-default QTWEBENGINE_FORCE_USE_GBM 0"
          ];
        });

        nextcloud-client = prev.nextcloud-client.overrideAttrs (oldAttrs: {
          buildInputs = oldAttrs.buildInputs ++ [
            pkgs.kdePackages.kirigami
          ];
        });

        # syncthingtray 2.1.7 fails ConnectionTests::testConnection at build time
        # on nixos-26.11 (NixOS/nixpkgs#599673). Drop once nixpkgs builds it again.
        syncthingtray = prev.syncthingtray.overrideAttrs { doCheck = false; };

        usbeehive = pkgs.callPackage ../../pkgs/rust/usbeehive.nix { };
      })
    ];
  };
}
