# https://github.com/NixOS/nixpkgs/pull/603166
final: prev:
let
  inherit (final) lib;
in
{
  github-copilot-cli = prev.github-copilot-cli.overrideAttrs (
    prevAttrs:
    let
      badPostInstallStr = "--set-default SSL_CERT_DIR ${final.cacert}/etc/ssl/certs";
      newPostInstallStr = builtins.replaceStrings [ badPostInstallStr ] [ "" ] prevAttrs.postInstall;
    in
    lib.warnIf ((prevAttrs.postInstall == newPostInstallStr) || (prevAttrs.doInstallCheck or false))
      "possibly (partially) unnecessary github-copilot-cli overlay"
      {
        postInstall = newPostInstallStr;
        doInstallCheck = true;
      }
  );
}
