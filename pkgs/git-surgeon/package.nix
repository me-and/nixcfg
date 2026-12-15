# https://github.com/NixOS/nixpkgs/pull/528046
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installAgentSkills,
  gitMinimal,
  python3Packages,
  versionCheckHook,
  pkgs,
}:
if pkgs ? git-surgeon then
  lib.warn "git-surgeon is now available upstream" pkgs.git-surgeon
else
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "git-surgeon";
    version = "0.1.17";

    __structuredAttrs = true;
    strictDeps = true;

    src = fetchFromGitHub {
      name = "${finalAttrs.pname}-src-${finalAttrs.version}";
      owner = "raine";
      repo = "git-surgeon";
      tag = "v${finalAttrs.version}";
      hash = "sha256-SeXHYZwhwvkYxFHW694Cp1VKKeehxgOdfKqShuPI7M4=";
    };

    cargoHash = "sha256-PbhASsdDxmVcIzV+oHIbpX70zjSeNvkwGcbhQRi88rE=";

    # Note we don't add Git as a runtime dependency, and instead let git-surgeon
    # find a git binary in PATH.  This means the tool is slightly less
    # deterministic than it would be if we had an explicit Git package in the
    # inputs, but it also means it will pick up whichever Git package the user
    # has selected for themselves without needing overrides and rebuilds.

    # Disable automatic updates.
    patches = [ ./0001-Invert-update-check-logic.patch ];

    nativeBuildInputs = [ installAgentSkills ];

    nativeInstallCheckInputs = [
      versionCheckHook
      gitMinimal
      python3Packages.pytest
      python3Packages.pytest-xdist
    ];
    doInstallCheck = true;
    preInstallCheck = ''
      # Find the installed binary for the tests.  This allows (a) testing the
      # behaviour of the real executable and (b) avoids the completely separate
      # debug build that the upstream `just test` command requires.
      substituteInPlace tests/conftest.py \
          --replace-fail \
              'return Path(__file__).parent.parent / "target" / "debug" / "git-surgeon"' \
              'import os; return Path(os.environ["out"]) / "bin" / "git-surgeon"'

      # Set Git config to match the test suite's expectations.  Set the config in
      # environment variables as that seems more amenable to downstream overrides
      # than any other option.
      git_config_env () {
          local idx="''${GIT_CONFIG_COUNT:-0}"
          export GIT_CONFIG_KEY_"$idx"="$1"
          export GIT_CONFIG_VALUE_"$idx"="$2"
          export GIT_CONFIG_COUNT="$(( idx + 1 ))"
      }
      git_config_env init.defaultBranch main
    '';
    installCheckPhase = ''
      runHook preInstallCheck
      pytest -n "$NIX_BUILD_CORES" tests
      runHook postInstallCheck
    '';

    meta = {
      description = "Git commands and associated skill for AI tools";
      longDescription = ''
        Give AI agents surgical control over git changes without interactive
        prompts. Stage, unstage, or discard individual hunks. Commit hunks
        directly with line-range precision. Restructure history by splitting
        commits or folding fixes into earlier ones.
      '';
      homepage = "https://github.com/raine/git-surgeon";
      license = [ lib.licenses.mit ];
      maintainers = [ lib.maintainers.me-and ];
      mainProgram = "git-surgeon";
    };
  })
