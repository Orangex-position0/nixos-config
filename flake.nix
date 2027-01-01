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

  outputs = inputs@{ self, nixpkgs, ... }: {
    nixosConfigurations.nixos-vmware = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/vmware
        inputs.clipway.nixosModules.default
        { services.clipway.enable = true; }
      ];
    };

    nixosConfigurations.nixos-utm = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";

      specialArgs = {
        inherit inputs;
      };

      modules = [
	./hosts/utm
      ];
    };
  };
}
