{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    chezmoi
    mise
  ];

  programs.nix-ld.enable = true;
}
