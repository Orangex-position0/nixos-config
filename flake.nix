{
  description = "Orangex-position0's NixOS Configuration";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.nixos-vm = nixpkgs.lib.nixosSystem {
      modules = [ ./configuration.nix ];
    };
  };
}
