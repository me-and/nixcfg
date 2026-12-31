{ pkgs, ... }:
{
  services.xserver.enable = true;
  services.desktopManager.plasma6.enable = true;

  programs.dconf.enable = true;

  environment.systemPackages = [ pkgs.wl-clipboard ];
}
