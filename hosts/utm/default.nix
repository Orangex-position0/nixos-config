{
  imports = [
    ../../configuration.nix
    ../../modules/virtualization/utm.nix

    ./hardware-configuration.nix
    ./proxy.nix
  ];

  networking.hostName = "nixos-utm";
}
