{ pkgs, ... }:
let
  clipferry = pkgs.callPackage ../../packages/clipferry.nix { };
in
{
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  systemd.user.services.clipferry = {
    description = "X11 and Wayland clipboard bridge";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "niri.service" ];

    unitConfig = {
      ConditionEnvironment = "XDG_CURRENT_DESKTOP=niri";
      StartLimitIntervalSec = 0;
    };

    serviceConfig = {
      ExecStart = "${clipferry}/bin/clipferry --skip-sensitive";
      Restart = "always";
      RestartSec = "1s";
      RestartSteps = 5;
      RestartMaxDelaySec = "30s";
    };
  };

  environment.systemPackages = with pkgs; [
    clipferry
    wl-clipboard       # Wayland clipboard
    xclip              # X11 clipboard test
    xwayland-satellite # X11 and Wayland compatible layer
  ];
}
