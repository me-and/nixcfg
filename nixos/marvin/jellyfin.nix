{ lib, ... }:
{
  services.jellyfin = {
    enable = true;
    virtualHost = {
      enable = true;
      fqdn = "jelly.dinwoodie.org";
    };
    niceness = -5;
  };

  systemd.services.jellyfin = {
    after = [ "usr-local-share-av.mount" ];
    bindsTo = [ "usr-local-share-av.mount" ];

    # Make sure Jellyfin can manage the media directories.
    serviceConfig.ReadWritePaths = "/usr/local/share/av";

    # Make sure I can manage the media directories, and that everyone has read
    # access to the files.
    serviceConfig.UMask = lib.mkForce "0002";
  };
}
