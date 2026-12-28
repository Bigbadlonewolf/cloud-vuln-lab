if [ ! -e "$LAB_DONE" ]; then
  say "START $(hostname -s)"
  if wait_for_internet; then
    prepare_apt
    setup_role
    check_role
    if [ "$LAB_FAILS" = 0 ]; then
      touch "$LAB_DONE"; say "RESULT $(hostname -s) planted, all checks passed"
    else
      say "RESULT $(hostname -s) $LAB_FAILS checks failed"
    fi
  fi
else
  say "RESULT $(hostname -s) was planted earlier"
fi
