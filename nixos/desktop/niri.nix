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

    # TODO Check what this is for.
    # TODO Check if I want to configure this at all.
    # TODO Check if there's a module for setting this up, either in NixOS or
    # Home Manager.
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

  # TODO This came from some documentation, but where?
  systemd.user.services.niri.enableDefaultPath = false;
}
