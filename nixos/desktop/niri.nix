{ pkgs, ... }:
{
  # TODO Add config for this?
  programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
    # TODO Consider whether I'd prefer some other terminal.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
    alacritty

    # TODO Consider whether I'd prefer some other launcher.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
    fuzzel

    # Screen locker.  Also needs `security.pam.services.swaylock` to be
    # configured.
    #
    # TODO Check if I want to configure this at all.
    # TODO Check if there's a module for setting this up in Home Manager (there
    # isn't one for NixOS).
    swaylock

    # TODO Check what this is for.
    # TODO Check if I want to configure this at all.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
    mako

    # TODO Check what this is for.
    # TODO Check if I want to configure this at all.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
    swayidle

    # TODO Check if I want to configure this at all.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
    # TODO Work out how to make applications that need this (at least Steam)
    # use it automatically.
    xwayland-satellite

    # TODO Consider whether I'd prefer some other status bar.
    # TODO Check if I want to configure this at all.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
    waybar
  ];

  security.pam.services.swaylock = { };

  # TODO This came from some documentation, but where?
  systemd.user.services.niri = {
    enableDefaultPath = false;
    # Without this, SHLVL gets inherited from the niri-session script, and all
    # by Bash shells decide they're a level higher than they really are.
    #
    # TODO Set things up so the niri-session script doesn't import this into
    # the user environment in the first place.  TBD how to do that.  Possibly I
    # want to rewrite niri-session myself!?
    serviceConfig.UnsetEnvironment = [ "SHLVL" ];
  };
}
