{ ... }:

{
  # Audio server
  services.pipewire = {
    enable = true;

    # PulseAudio compatibility
    pulse.enable = true;

    # ALSA compatibility
    alsa.enable = true;
  };
}
