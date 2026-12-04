{ pkgs, config, ... }:

{
  environment.systemPackages = with pkgs; [
    docker
    docker-compose
  ];
  virtualisation.docker.enable = true;
  users.users."${config.system.PrimaryUser}".extraGroups = [ "docker" ];
}
