#!/usr/bin/env bash

set -euo pipefail

threshold="${HIGH_CPU_THRESHOLD:-10}"

for command in fzf pidstat ps; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "$command is not installed." >&2
    exit 1
  fi
done

if [[ ! "$threshold" =~ ^[0-9]+$ ]]; then
  echo "HIGH_CPU_THRESHOLD must be a non-negative integer." >&2
  exit 1
fi

selection="$({
  printf '%-8s %-12s %6s %6s %-20s %s\n' PID USER CPU% MEM% COMMAND ARGS
  ps -eo pid=,user=,%cpu=,%mem=,comm=,args= --sort=-%cpu
} | fzf \
  --multi \
  --header-lines=1 \
  --layout=reverse \
  --height=90% \
  --border \
  --prompt='Processes> ' \
  --header="Tab: select multiple / Enter: monitor (HIGH >= ${threshold}%)")" || exit 0

mapfile -t selected_pids < <(
  printf '%s\n' "$selection" | awk '{ print $1 }' | sort -nu
)

declare -a pids=()
for pid in "${selected_pids[@]}"; do
  if [[ "$pid" =~ ^[0-9]+$ ]] && [[ -d "/proc/$pid" ]]; then
    pids+=("$pid")
  else
    printf 'Skipping PID %s: process is no longer running.\n' "$pid" >&2
  fi
done

if (( ${#pids[@]} == 0 )); then
  echo "No running process was selected." >&2
  exit 1
fi

pid_list="$(IFS=,; echo "${pids[*]}")"

echo 'Monitoring processes:'
ps -p "$pid_list" -o pid=,comm=,args=
echo 'Press Ctrl-C to stop.'

LC_ALL=C stdbuf -oL pidstat -h -p "$pid_list" 1 |
  while read -r _ _ row_pid _ _ _ _ cpu _ command; do
    [[ "$row_pid" =~ ^[0-9]+$ ]] || continue

    mark=""
    if (( ${cpu%.*} >= threshold )); then
      mark="  <<< HIGH"
    fi

    printf '%(%H:%M:%S)T PID: %-7s %-20s CPU: %6s%%%s\n' \
      -1 "$row_pid" "$command" "$cpu" "$mark"
  done
