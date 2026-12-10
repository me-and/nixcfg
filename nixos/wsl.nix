{
  config,
  lib,
  pkgs,
  wsl,
  ...
}:
{
  imports = [ wsl.nixosModules.default ];

  wsl.enable = true;
  wsl.defaultUser = lib.mkDefault config.users.me;

  # Override config from the regular config file.
  boot.loader = lib.mkForce {
    systemd-boot.enable = false;
    efi.canTouchEfiVariables = false;
  };

  # Don't want mDNS services, as I can get them from Windows.
  services.avahi.enable = lib.mkForce false;

  # Don't want to connect over SSH, there's no need for that.  Do still want
  # system SSH keys to be generated, though, as they're used for SOPS and the
  # like.
  services.openssh = {
    enable = false;
    generateHostKeys = true;
  };

  environment.systemPackages = with pkgs; [
    putty # For psusan
    xdg-utils # for xdg-open
  ];

  # I want GUI programs that use dconf to work.
  programs.dconf.enable = true;

  # I've seen problems with Nix store corruption on WSL, and these seem to
  # help.
  nix.settings = {
    fsync-metadata = true;
    fsync-store-paths = true;
  };
}
