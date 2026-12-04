{ pkgs, lib, config, cluster, ... }:
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "nomad";

  services.nomad = {
    enable = true;
    package = pkgs.callPackage ../pkgs/nomad-bin.nix { };
    settings = {
      name = config.networking.hostName;
      inherit (cluster) region datacenter;
      data_dir = "/var/lib/nomad";
      acl.enabled = true;
    };
  };

  networking.firewall.enable = true;
  services.openssh.enable = true;
}
