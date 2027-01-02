{
  lib,
  config,
  nixos-hardware,
  personalCfg,
  ...
}:
{
  imports = [
    nixos-hardware.nixosModules.framework-12-13th-gen-intel
    personalCfg.nixosModules.nix-builder
    personalCfg.nixosModules.niri
    personalCfg.nixosModules.postfix-mythic
    personalCfg.nixosModules.printing
  ];

  boot.initrd.kernelModules = [
    # Allow working with all LVM features I sometimes use.
    "dm-snapshot"
    "dm-raid"
    "dm-mirror"
    "dm-cache"
    "dm-cache-smq"

    # Enable SCSI access to CD drives
    # https://discourse.nixos.org/t/makemkv-cant-find-my-usb-blu-ray-drive/23714/4
    "sg"
  ];

  networking.domain = "dinwoodie.org";

  networking.networkmanager.enable = true;
  users.groups.networkmanager.members = [ config.users.me ];

  networking.pd.vpn = true;
  networking.pd.gonzo = true;

  hardware.bluetooth.enable = true;
  services.hardware.bolt.enable = true;
  services.colord.enable = true;

  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
  };
  programs.yubikey-manager.enable = true;

  programs.mosh.enable = true;

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = lib.getExe' config.programs.niri.package "niri-session";
      user = config.users.me;
    };
  };

  services.iio-niri.enable = config.programs.niri.enable;

  system.stateVersion = "25.11";

  nix.settings.max-jobs = 4;

  nix.gc.store = {
    target.freePercent = 25;
    trigger.freePercent = 15;
  };

  nix.signBuilds = true;

  nix.buildOnMarvin = true;
  nix.buildOnJarvis = true;
}
