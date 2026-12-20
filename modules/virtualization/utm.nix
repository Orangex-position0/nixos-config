{ pkgs, lib, ... }:

{
  services.spice-vdagentd.enable = true;

  # Workaround for session detection
  systemd.services.spice-vdagentd.serviceConfig.ExecStart =
    lib.mkForce "${pkgs.spice-vdagent}/bin/spice-vdagentd -X";

  environment.systemPackages = with pkgs; [
    wl-clipboard
    xclip
  ];
}
