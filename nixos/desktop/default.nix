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

  programs.dconf.enable = true;
  environment.systemPackages = [ pkgs.wl-clipboard ];
}
