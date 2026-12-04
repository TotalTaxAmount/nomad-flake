{
  description = "Reusable Nomad compute cluster on NixOS";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  outputs = { nixpkgs, ... }:
    let
      cluster = import ./cluster.nix;
      mkHost = name: role: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit cluster; };
        modules = [
          ./hosts/${name}/configuration.nix
          ./modules/common.nix
          role
          { networking.hostName = name; }
        ];
      };
    in {
      nixosConfigurations = {
        nomad-server = mkHost "nomad-server" ./modules/server.nix;
        nomad-worker-dell = mkHost "nomad-worker-dell" ./modules/client.nix;
      };
    };
}
