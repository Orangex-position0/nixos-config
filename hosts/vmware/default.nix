{ inputs, pkgs, ... }:

{
  imports = [
    ../../configuration.nix
    ./hardware-configuration.nix
    inputs.clipway.nixosModules.default
  ];

  networking.hostName = "nixos-vmware";

  environment.systemPackages = [ pkgs.zed-editor ];

  networking.proxy = {
    default = "http://192.168.80.1:7897";
    noProxy = "localhost,127.0.0.1,::1";
  };

  virtualisation.vmware.guest.enable = true;
  services.clipway.enable = true;
}
