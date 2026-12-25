{ writeCheckedShellApplication }:
writeCheckedShellApplication {
  name = "taskpage";
  text = ''
    rc_args=('rc._forcecolor=1')

    if [[ -v COLUMNS ]]; then
        rc_args+=("rc.defaultwidth=$COLUMNS")
    fi

    # For each configuration override set within this function, add a grep
    # command to filter it from the output, since they're not useful warnings
    # to the user.
    grep_args=('--invert-match' '--line-regexp' '--color=never')
    for rc_arg in "''${rc_args[@]}"; do
            grep_args+=($'--regexp=\e\\[38;5;3mConfiguration override '"''${rc_arg//['\[.$^*']/\\&}"$'\e\\[0m')
    done
    grep_args+=('-')

    task "''${rc_args[@]}" "$@" |& grep "''${grep_args[@]}" | less -R
  '';
}
