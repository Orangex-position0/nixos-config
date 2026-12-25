{ ... }:

{
  # Enable NetworkManager
  networking.networkmanager.enable = true;

  # Allow the user to manage network connections
  users.users.orangex.extraGroups = [
    "networkmanager"
  ];
}
