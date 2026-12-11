{
  config,
  pkgs,
  personalCfg,
  ...
}:
{
  imports = [
    personalCfg.homeModules.discord
    personalCfg.homeModules.fonts
    personalCfg.homeModules.latex
    personalCfg.homeModules.mypy
    personalCfg.homeModules.niri
    personalCfg.homeModules.plasma
  ];

  home.stateVersion = "25.11";

  home.packages =
    with pkgs;
    [
      abcde
      android-tools # adb
      azuredatastudio
      calibre
      cardimpose
      cdrtools # For cdrecord, and in particular `cdrecord -v -minfo`
      gnome-calculator # Prefer this to the KDE options
      gnucash
      hunspell
      hunspellDicts.en-gb-ise
      inkscape
      jellyfin-desktop
      libreoffice
      makemkv
      openscad
      poppler-utils
      prusa-slicer
      qalculate-gtk
      quodlibet-without-gst-plugins # operon
      rdfind
      scribus
      signal-desktop
      teams-for-linux
      telegram-desktop
      tidal-hifi
      ungoogled-chromium
      vlc
      zoom-us
    ]
    ++ (with pkgs.mypkgs; [
      operons
      unison-nox
    ]);

  nixpkgs.config.allowUnfreePackages = [
    "azuredatastudio"
    "castlabs-electron" # For tidal-hifi
    "makemkv"
    "zoom"
  ];

  programs.element-desktop.enable = true;
  programs.firefox.enable = true;
  programs.keepassxc.enable = true;
  programs.taskwarrior.backup.enable = true;
  programs.zapzap.enable = true;

  accounts.email.maildirBasePath = "${config.xdg.cacheHome}/mail";

  services.rclone = {
    enable = true;
    mountPoints = {
      "${config.home.homeDirectory}/OneDrive" = "onedrive:";
      "${config.home.homeDirectory}/Nextcloud" = "unitelondonitc:";
    };
  };

  services.syncthing = {
    enable = true;
    # TODO Swap this to using the plasmoid version.
    tray.enable = true;
  };
}
