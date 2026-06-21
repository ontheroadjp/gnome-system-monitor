#!/usr/bin/env bash

set -euo pipefail

pid="$(pgrep -n -x gnome-shell || true)"

if [[ -z "$pid" ]]; then
  echo "gnome-shell is not running." >&2
  exit 1
fi

if ! command -v pidstat >/dev/null 2>&1; then
  echo "pidstat is not installed. Install it with: sudo apt install sysstat" >&2
  exit 1
fi

echo "Monitoring gnome-shell (PID: $pid). Press Ctrl-C to stop."

LC_ALL=C stdbuf -oL pidstat -h -p "$pid" 1 |
  while read -r _ _ row_pid _ _ _ _ cpu _ _; do
    [[ "$row_pid" == "$pid" ]] || continue

    mark=""
    if (( ${cpu%.*} >= 10 )); then
      mark="  <<< HIGH"
    fi

    printf '%(%H:%M:%S)T CPU: %s%%%s\n' -1 "$cpu" "$mark"
  done
