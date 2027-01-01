{
  description = "Orangex-position0's NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    clipway.url = "github:krisztianfekete/clipway";
  };

  nixConfig = {
    extra-substituters = [
      "https://noctalia.cachix.org"
    ];

    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  outputs = inputs:
    let
      mkNixosSystem = import ./lib/mksystem.nix { inherit inputs; };
    in
    {
      nixosConfigurations.nixos-vmware = mkNixosSystem {
        system = "x86_64-linux";
        machineModule = ./machines/nixos-vmware;
      };

      nixosConfigurations.nixos-utm = mkNixosSystem {
        system = "aarch64-linux";
        machineModule = ./machines/nixos-utm;
      };
    };
}
