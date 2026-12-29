{
  lib,
  mylib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.nix.updatePackages;
in
{
  options.nix.updatePackages.repos = lib.mkOption {
    description = ''
      Which GitHub repositories, as accepted as arguments for `gh repo clone
      <arg>`, if any, to run my nix-update-packages script against on a weekly
      basis.
    '';
    type = with lib.types; listOf nonEmptyStr;
    default = [ ];
    example = [ "me-and/nixcfg" ];
  };

  config = {
    systemd.user = {
      services = lib.genAttrs' cfg.repos (
        repo:
        lib.nameValuePair "nix-update-packages@${mylib.escapeSystemdString repo}" {
          Unit.Description = "Update packages in github:${repo}";
          Service = {
            Slice = "background-nix-update-packages.slice";
            Environment = [ "REPO=%I" ];
            ExecStart = pkgs.mypkgs.writeCheckedShellScript {
              name = "update-${repo}-packages.sh";
              runtimeInputs =
                assert lib.assertMsg config.programs.git.enable
                  "nix-update-pkgs assumes Home Manager has Git enabled";
                with pkgs;
                [
                  gh
                  config.programs.git.package
                ];
              text = ''
                workdir="$(mktemp --tmpdir --directory update-"''${REPO//'/'/-}"-packages."$$".XXXXX)"
                trap 'rm -rf -- "$workdir"' EXIT
                gh repo clone "$REPO" "$workdir"
                cd "$workdir"
                ${lib.getExe pkgs.mypkgs.nix-update-packages} --pr --push --use-local
              '';
            };
          };
        }
      );
      timers = lib.genAttrs' cfg.repos (
        repo:
        lib.nameValuePair "nix-update-packages@${mylib.escapeSystemdString repo}" {
          Unit.Description = "Regularly update packages in github:${repo}";
          Timer = {
            OnCalendar = "weekly";
            AccuracySec = "1h";
            RandomizedOffsetSec = "7d";
            Persistent = true;
          };
          Install.WantedBy = [ "timers.target" ];
        }
      );
    };
  };
}
