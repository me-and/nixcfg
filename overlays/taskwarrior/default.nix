final: prev:
let
  wrap =
    unwrapped:
    let
      script = final.mypkgs.writeCheckedShellApplication {
        name = "task";
        runtimeInputs = [ unwrapped ];
        text = builtins.readFile ./task.sh;
      };
    in
    final.symlinkJoin {
      name = "${unwrapped.name}-wrapped";
      paths = [
        script
        unwrapped
      ];
      inherit (unwrapped) version;
      passthru.tests = unwrapped.passthru.tests or { };
      meta.mainProgram = script.meta.mainProgram;
    };
in
{
  taskwarrior2-unwrapped = prev.taskwarrior2.overrideAttrs (prevAttrs: {
    patches = prevAttrs.patches or [ ] ++ [
      # https://github.com/GothenburgBitFactory/taskwarrior/pull/4245
      # This is a back-applied version of the patch in that PR.
      ./dep-repair.diff

      # Personal preference: include parent tasks when using `task count`.
      ./count-parents.diff

      # Personal preference: permit removing the due date from a recurring task
      # (but not the parent recurrence template).
      ./permit-undue-recurring-tasks.diff
    ];
  });

  taskwarrior3-unwrapped = prev.taskwarrior3.overrideAttrs (prevAttrs: {
    patches = prevAttrs.patches or [ ] ++ [
      # https://github.com/GothenburgBitFactory/taskwarrior/pull/4245
      (final.mypkgs.fetchGitHubPatch {
        owner = "GothenburgBitFactory";
        repo = "taskwarrior";
        commit = "3cee304557e7242771cc0bb282f174703c58ff03";
        version = 2;
        hash = "sha256-3NxU36pILY60pWOaUp7qF+3chug4QUz2ZSS8t5q3y/E=";
      })

      # https://github.com/GothenburgBitFactory/taskwarrior/issues/4216
      # Add config options for creating recurring tasks and expiring tasks
      # separately from gc settings.
      ./0001-Add-independent-expiry-and-recurrence-triggers.patch

      # Personal preference: include parent tasks when using `task count`.
      ./count-parents-tw3.diff

      # Personal preference: permit removing the due date from a recurring task
      # (but not the parent recurrence template).
      ./permit-undue-recurring-tasks-tw3.diff
    ];

    # https://github.com/NixOS/nixpkgs/pull/608888
    postPatch =
      if prevAttrs ? postPatch then
        final.lib.warn "possibly unnecessary postPatch overlay on taskwarrior3" prevAttrs.postPatch
      else
        ''rm "$cargoDepsCopy"/source-registry-0/cxxbridge-cmd-*/Cargo.lock'';
  });

  taskwarrior2 = wrap final.taskwarrior2-unwrapped;
  taskwarrior3 = wrap final.taskwarrior3-unwrapped;
}
