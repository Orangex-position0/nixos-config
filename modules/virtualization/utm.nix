{ pkgs, ... }:

{
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  environment.systemPackages = with pkgs; [
    wl-clipboard       # Wayland clipboard 
    xclip              # X11 clipboard test
    xwayland-satellite # X11 and Wayland compatible layer
  ];
}
