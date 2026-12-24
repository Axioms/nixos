{
  config,
  pkgs,
  lib,
  ...
}:

{
  home-manager.users."${config.system.PrimaryUser}" =
    { pkgs, ... }:
    {
      programs.vscodium = {
        enable = true;
        package = pkgs.unstable.vscodium;
        profiles.default = {
          enableMcpIntegration = false;
          enableExtensionUpdateCheck = false;
          enableUpdateCheck = false;

          extensions = with pkgs.vscode-marketplace; [
            christian-kohler.path-intellisense
            docker.docker
            eamodio.gitlens
            fanaticpythoner.better-todo-tree
            fireblast.hyprlang-vscode
            grafana.grafana-alloy
            jnoortheen.nix-ide
            nefrob.vscode-just-syntax
            pkief.material-icon-theme
            #sumneko.lua
            tinkertrain.theme-panda
          ];

          userSettings = {
            "chat.agent.enabled" = false;
            "chat.commandCenter.enabled" = false;
            "explorer.confirmDelete" = false;
            "explorer.confirmDragAndDrop" = false;
            "files.autoSave" = "afterDelay";
            "git.autofetch" = true;
            "git.confirmSync" = false;
            "git.openRepositroyInParentFolders" = "always";
            "github.copilot.enable" = false;
            "github.copilot.editor.enableAutoCompletions" = false;
            "github.copilot.editor.enableCodeActions" = false;
            "github.copilot.nextEditSuggestions.enabled" = false;
            "github.copilot.renameSuggestions.triggerAutomatically" = false;
            "redhat.telemetry.enabled" = false;
            "telemetry.feedback.enabled" = false;
            "security.workplace.trust.enabled" = false;
            "workbench.colorTheme" = "Panda Syntax";
            "workbench.secondarySideBar.defaultVisibility" = "hidden";
            "nix.enableLanguageServer" = true;
            "nix.formatterPath" = "nixfmt";
            "nix.serverPath" = "nixd";
            "better-todo-tree.general.showActivityBarBadge" = true;
            "better-todo-tree.highlights.useColourScheme" = true;
            "better-todo-tree.general.tags" = [
              "[ ]"
              "[x]"
              "BUG"
              "FIXME"
              "HACK"
              "TODO"
              "wait"
            ];
            "workbench.settings.showAISearchToggle" = false;
            "gitlens.ai.enabled" = false;
            "chat.todoListTool.descriptionField" = false;
            "chat.disableAIFeatures" = true;
            "editor.fontFamily" = "'JetBrainsMono Nerd Font Mono', 'Droid Sans Mono', 'monospace', monospace";
            "workbench.iconTheme" = "material-icon-theme";
            "security.workspace.trust.banner" = "never";
            "security.workspace.trust.enabled" = false;
            "security.workspace.trust.startupPrompt" = "never";
            "security.workspace.trust.untrustedFiles" = "open";
          };
        };
      };
    };

  environment.shellAliases = {
    code = "${lib.getExe pkgs.unstable.vscodium}";
  };
}
