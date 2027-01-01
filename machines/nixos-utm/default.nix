{
  imports = [
    ../../configuration.nix
    ../../modules/virtualization/utm.nix

    ./hardware-configuration.nix
    ./proxy.nix
  ];

  networking.hostName = "nixos-utm";

  # UTM's virtual GPU fails to create the EGL context Ghostty needs.
  nixpkgs.overlays = [
    (_final: prev: {
      ghostty = prev.symlinkJoin {
        name = "ghostty-utm-${prev.ghostty.version}";
        paths = [ prev.ghostty ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          wrapProgram "$out/bin/ghostty" --set LIBGL_ALWAYS_SOFTWARE 1
        '';
        inherit (prev.ghostty) meta;
      };
    })
  ];
}
