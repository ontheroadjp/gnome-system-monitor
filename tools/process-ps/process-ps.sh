#!/usr/bin/env bash

set -euo pipefail

for command in fzf ps; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "$command is not installed." >&2
    exit 1
  fi
done

selection="$({
  printf '%-8s %-12s %6s %6s %-20s %s\n' PID USER CPU% MEM% COMMAND ARGS
  ps -ww -eo pid=,user=,%cpu=,%mem=,comm=,args= --sort=-%cpu
} | fzf \
  --multi \
  --header-lines=1 \
  --layout=reverse \
  --height=90% \
  --border \
  --prompt='Processes> ' \
  --header='Tab: select multiple / Enter: show details')" || exit 0

mapfile -t pids < <(
  printf '%s\n' "$selection" | awk '{ print $1 }' | sort -nu
)

if (( ${#pids[@]} == 0 )); then
  echo 'No process was selected.' >&2
  exit 1
fi

pid_list="$(IFS=,; echo "${pids[*]}")"
ps -ww -p "$pid_list" -o pid,comm,args
