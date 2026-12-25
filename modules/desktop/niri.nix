{ pkgs, ... }:

{
  # Enable Niri Wayland Compositor
  programs.niri.enable = true;

  # X11 application compatibility
  environment.systemPackages = with pkgs; [
    xwayland-satellite
  ];
}
