{
  programs.plasma.configFile = {
    baloofilerc.General = {
      # Need to set dbVersion as otherwise baloo will think the database is an
      # old version and needs rebuilding from scratch.  Sadly there doesn't
      # seem to be a way to combine this config, which shouldn't be
      # declarative, from the bits of config I really do want to be
      # declarative.
      #
      # This value remaining static is verified in checks/baloo-db-version.nix.
      dbVersion = 2;
      folders = {
        value = "$HOME/";
        shellExpand = true;
      };
      "exclude folders" = {
        value = "$HOME/Nextcloud/,$HOME/OneDrive/,$HOME/vcs/,$HOME/Games/";
        shellExpand = true;
      };
    };
    krunnerrc.Plugins.baloosearchEnabled = true;
  };
}
