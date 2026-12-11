{
  inputs,
  outputs,
  self,
  ...
}:

{
  inputs.nixpkgs-stable.lib.nixosSystem = {
    system = "x86_64-linux";
    specialArgs = {
      inherit inputs outputs self;
    };
    modules = [
      ./configuration.nix
      ../../modules/core/age/age.nix
      inputs.lanzaboote.nixosModules.lanzaboote
      inputs.agenix.nixosModules.default
      inputs.agenix-rekey.nixosModules.default
      inputs.home-manager-stable.nixosModules.home-manager
      inputs.nix-index-database.nixosModules.default
      { programs.nix-index-database.comma.enable = true; }
      inputs.vscode-server.nixosModules.default
      (_: {
        services.vscode-server.enable = true;
      })
    ];
  };
}
