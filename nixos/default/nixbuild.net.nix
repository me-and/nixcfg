{
  config,
  lib,
  ...
}:
let
  cfg = config.nix.nixBuildDotNet;

  buildSystems = [
    "x86_64-linux"
    "i686-linux"
    "aarch64-linux"
    "armv7l-linux"
  ];
in
{
  options.nix.nixBuildDotNet = {
    builds = {
      enable = lib.mkEnableOption "using nixbuild.net as a build system";
      systems = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = ''
          The systems for which to use nixbuild.net as a build machine.
        '';
        default = buildSystems;
        example = [ (builtins.head buildSystems) ];
      };
    };

    substituter = {
      enable = lib.mkEnableOption "using nixbuild.net as a substituter" // {
        default = true;
      };
      priority = lib.mkOption {
        type = lib.types.nullOr lib.types.int;
        default = 50;
        description = ''
          Priority with which to use the nixbuild.net substituter.  Set to
          `null` to leave unspecified.  Lower numbers are higher priorities,
          and the Nix default substituter priority is 0.
        '';
      };
    };

    sshKey = lib.mkOption {
      description = "Path to the SSH key to connect to nixbuild.net.";
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/etc/ssh/ssh_host_ed25519_key";
    };
  };

  imports = [
    (lib.mkRenamedOptionModule
      [ "nix" "nixBuildDotNet" "enable" ]
      [ "nix" "nixBuildDotNet" "builds" "enable" ]
    )
    (lib.mkChangedOptionModule
      [ "nix" "nixBuildDotNet" "enableBuildSystems" ]
      [ "nix" "nixBuildDotNet" "builds" ]
      (
        config:
        if config.nix.nixBuildDotNet.enableBuildSystems == [ ] then
          {
            enable = false;
          }
        else
          {
            enable = true;
            systems = config.nix.nixBuildDotNet.enableBuildSystems;
          }
      )
    )
    (lib.mkRenamedOptionModule
      [ "nix" "nixBuildDotNet" "enableSubstituter" ]
      [ "nix" "nixBuildDotNet" "substituter" "enable" ]
    )
    (lib.mkRemovedOptionModule [ "nix" "nixBuildDotNet" "substituterOrder" ] ''
      The previous configuration did not reliably affect the order with which
      Nix would use substituters.  That's what the priority argument is for,
      which can be set with nix.nixBuildDotNet.substituter.priority.
    '')
    (lib.mkRemovedOptionModule [ "nix" "nixBuildDotNet" "sshKeyPath" ] ''
      This option has now been removed and replaced with direct configuration.
      I only ever had it set to a single value anyway!
    '')
  ];

  config =
    let
      # Enable this unconditionally: it does no harm to have this configuration
      # present, and makes it easier to do things like using nixbuild.net for a
      # single build without enabling it generally.
      sharedConfig = {
        # https://docs.nixbuild.net/getting-started/
        programs.ssh = {
          hosts."eu.nixbuild.net" = {
            # TODO The order parameter here is IMVHO bad, and should be
            # replaced with something that has a default ordering and can make
            # use of lib.mkBefore / lib.mkAfter / lib.mkOrder.
            order = 90; # Randomly chosen between 1 and 1000.
            PubkeyAcceptedKeyTypes = "ssh-ed25519";
            ServerAliveInterval = 60;
          };
          knownHosts."eu.nixbuild.net" = {
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
          };
        };
      };

      builderConfig = lib.mkIf cfg.builds.enable {
        nix = {
          # Ideally this would only be set for these specific builders rather
          # than changing the global default, but that doesn't seem to be
          # possible.
          settings.builders-use-substitutes = lib.mkDefault true;
          distributedBuilds = true;

          buildMachines = [
            {
              hostName = "eu.nixbuild.net";
              systems = cfg.builds.systems;
              supportedFeatures = [
                "benchmark"
                "big-parallel"
                "kvm"
                "nixos-test"
              ];
              inherit (cfg) sshKey;
              maxJobs = 10000;
            }
          ];
        };
      };

      substituterConfig =
        let
          storeUrl =
            let
              params =
                lib.optional (cfg.sshKey != null) "ssh-key=${cfg.sshKey}"
                ++ lib.optional (cfg.substituter.priority != null) "priority=${toString cfg.substituter.priority}";
            in
            if builtins.length params > 0 then
              "ssh-ng://eu.nixbuild.net?${lib.concatStringsSep "&" params}"
            else
              "ssh-ng://eu.nixbuild.net";
        in
        lib.mkIf cfg.substituter.enable {
          nix.settings.substituters = [ storeUrl ];
        };
    in
    lib.mkMerge [
      sharedConfig
      builderConfig
      substituterConfig
    ];
}
