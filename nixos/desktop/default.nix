{ pkgs, ... }:
{
  imports = [ ./plasma.nix ];

  services.displayManager.sddm = {
    enable = true;
    autoNumlock = true;
  };

  environment.systemPackages = [ pkgs.wl-clipboard ];
}
