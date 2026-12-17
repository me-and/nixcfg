{
  pkgs,
  lib ? pkgs.lib,
  mylib ? import ./lib { inherit lib; },
  ...
}:
{
  allowlistedLicenses = [ mylib.licenses.licensedToMe ];

  # General config to allow packages where I'm happy with the licenses.  This
  # is particularly useful for the checks run on my own packages and overlays,
  # which won't pick up NixOS or Home Manager module configurations for
  # allowUnfreePackages.
  allowUnfreePackages = [
    "azuredatastudio"
    "castlabs-electron" # For tidal-hifi
    "discord"
    "discord-unwrapped"
    "github-copilot-cli"
    "makemkv"
    "steam"
    "steam-unwrapped"
    "thaura"
    "zoom"
  ];
}
