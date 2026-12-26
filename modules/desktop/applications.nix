{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    alacritty          # Terminal emulator
    ghostty
    fuzzel             # Application launcher
    thunar             # File manager
    firefox            # Web browser
  ];
}
