{
  inputs,
  outputs,
  self,
  ...
}:

inputs.nixpkgs-stable.lib.nixosSystem {
  system = "aarch64-linux";
  specialArgs = {
    inherit inputs outputs self;
  };
  modules = [
    ./configuration.nix
    ../../modules/core/age/age.nix
    inputs.agenix.nixosModules.default
    inputs.agenix-rekey.nixosModules.default
    inputs.disko.nixosModules.disko
    inputs.home-manager-stable.nixosModules.home-manager
    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.nix-index-database.nixosModules.default
    { programs.nix-index-database.comma.enable = true; }
  ];
}
