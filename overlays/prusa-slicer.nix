# https://github.com/NixOS/nixpkgs/pull/607502
final: prev: {
  prusa-slicer = prev.prusa-slicer.overrideAttrs (prevAttrs: {
    patches = prevAttrs.patches ++ [
      (final.fetchpatch2 {
        url = "https://raw.githubusercontent.com/NixOS/nixpkgs/0e9c4f5f1d61de3900a7fc1ff9ac738ee1ad79d0/pkgs/by-name/pr/prusa-slicer/fix-clang-warnings.patch";
        hash = "sha256-VUFsA62U/AjKBAIBfnBmo6BP/r8pmilsWBr/JYmQDjQ=";
      })
    ];
  });
}
