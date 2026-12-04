{
  config,
  pkgs,
  lib,
  ...
}:

{

  # Configure the Ollama service using the NixOS module
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm; # The ollama package from nixpkgs
    # Optional: set environment variables if needed
    environmentVariables = {
      # If you need to set HSA_OVERRIDE_GFX_VERSION, uncomment and adjust
      # HSA_OVERRIDE_GFX_VERSION = "clamped";
      #
      OLLAMA_NUM_GPU = "10";
    };
  };

  # Install Open WebUI and run it as a service
  services.open-webui = {
    enable = true;
  };

  home-manager.users."${config.system.PrimaryUser}" = _: {
    programs.zed-editor = {
      enable = true;
      enableMcpIntegration = false;
      mutableUserDebug = true;
      mutableUserTasks = true;
      mutableUserSettings = true;
      mutableUserKeymaps = true;
      package = pkgs.zed-editor;
      extraPackages = with pkgs; [
        rust-bin.stable.latest.default
        rust-bin.stable.latest.rust-src
      ];
    };
  };

  environment.shellAliases = {
    zed = "${lib.getExe pkgs.zed-editor}";
  };
}
