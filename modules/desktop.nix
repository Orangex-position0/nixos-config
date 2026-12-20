{ pkgs, ... }:

{
  # Wayland Compositor
  programs.niri.enable = true;

  # Graphics
  hardware.graphics.enable = true;

  # Security & Permissions
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;

  # Audio
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  # Desktop Applications
  environment.systemPackages = with pkgs; [
    alacritty
    fuzzel
    thunar
    firefox
    xwayland-satellite
  ];

  # Fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
  ];
}
