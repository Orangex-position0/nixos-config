{
  imports = [
    ../../configuration.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "nixos-vmware";

  networking.proxy = {
    default = "http://192.168.80.1:7897";
    noProxy = "localhost,127.0.0.1,::1";
  };

  virtualisation.vmware.guest.enable = true;
}
