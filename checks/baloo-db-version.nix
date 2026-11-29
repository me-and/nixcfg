# Ensure the baloo database version hasn't changed.
#
# If it has, the value in home-manager/plasma/baloo.nix will need updating, but
# not until the database has been blown away.
{ pkgs }:
let
  inherit (pkgs) runCommand kdePackages;
in
runCommand "baloo-db-version" { } ''
  unpackFile ${kdePackages.baloo.src}
  grep -Fx 'static int s_dbVersion = 2;' */src/file/migrator.cpp
  touch "$out"
''
