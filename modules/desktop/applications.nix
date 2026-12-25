{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    alacritty          # Terminal emulator
    fuzzel             # Application launcher
    thunar             # File manager
    firefox            # Web browser
  ];
}
