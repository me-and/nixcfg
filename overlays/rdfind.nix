# https://github.com/NixOS/nixpkgs/pull/604239
final: prev: {
  rdfind = prev.rdfind.overrideAttrs (
    prevAttrs:
    if builtins.elem final.xxhash prevAttrs.nativeBuildInputs then
      final.lib.warn "unnecessary rdfind overlay" { }
    else
      { nativeBuildInputs = prevAttrs.nativeBuildInputs ++ [ final.xxhash ]; }
  );
}
