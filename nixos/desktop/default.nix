{ pkgs, ... }:
{
  imports = [
    ./niri.nix
    ./plasma.nix
  ];

  services.displayManager = {
    sddm = {
      enable = true;
      autoNumlock = true;
    };

    defaultSession = "plasma";
  };

  environment.systemPackages = [ pkgs.wl-clipboard ];
}
