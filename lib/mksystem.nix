{ inputs }:
{ system, machineModule }:

inputs.nixpkgs.lib.nixosSystem {
  inherit system;
  specialArgs = { inherit inputs; };
  modules = [ machineModule ];
}
