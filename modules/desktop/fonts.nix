{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    noto-fonts                  # General fonts
    noto-fonts-cjk-sans         # Chinese, Japanese, Korean
    noto-fonts-color-emoji      # Emoji
    nerd-fonts.jetbrains-mono   # Programming font
    jetbrains-mono
    lxgw-wenkai
  ];
}
