# Both test suites define run_group and set TMP_ROOT before running groups.
cleanup() {
  trap '' INT TERM HUP
  # An interrupted parent must not remove fixtures while background checks still use them.
  wait || true
  if [ -n "${TMP_ROOT:-}" ] && [ -d "$TMP_ROOT" ]; then
    rm -rf "$TMP_ROOT"
  fi
}

cancel_parallel() {
  trap '' INT TERM HUP
  set +m
  local pid group_ids deadline
  # Include jobs interrupted between launch and recording $!.
  group_ids="$(jobs -p)"
  for pid in $group_ids; do
    kill -TERM -- "-$pid" 2>/dev/null || true
  done

  # wait reaps the leaders only. Give their descendants a shared grace period
  # to finish writing before the EXIT trap removes the fixtures.
  wait || true
  deadline=$((SECONDS + 5))
  for pid in $group_ids; do
    while kill -0 -- "-$pid" 2>/dev/null && [ "$SECONDS" -lt "$deadline" ]; do
      sleep 0.02
    done
  done
  exit "$1"
}

run_groups() {
  local mode="$1"
  shift
  local groups=("$@")
  local pids=() group index failed=0

  if [ "$mode" = serial ]; then
    # Keep the parent cleanup trap outside the group's local TMP_ROOT on failure.
    for group in "${groups[@]}"; do
      (run_group "$group")
    done
    return
  fi

  trap 'cancel_parallel 130' INT
  trap 'cancel_parallel 143' TERM
  trap 'cancel_parallel 129' HUP

  # Give each worker its own process group. Its descendants must stay in that group.
  set -m
  for group in "${groups[@]}"; do
    (
      set +m
      run_group "$group"
    ) </dev/null >"$TMP_ROOT/$group.out" 2>"$TMP_ROOT/$group.err" &
    pids+=("$!")
  done
  set +m

  # Collect every status and replay diagnostics in group order, even after a failure.
  for index in "${!groups[@]}"; do
    group="${groups[$index]}"
    if ! wait "${pids[$index]}"; then
      printf 'FAIL: %s checks failed\n' "$group" >&2
      failed=1
    fi
    cat "$TMP_ROOT/$group.out"
    cat "$TMP_ROOT/$group.err" >&2
  done
  return "$failed"
}
