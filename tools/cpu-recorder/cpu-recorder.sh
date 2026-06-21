#!/usr/bin/env bash

set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_root="${OUTPUT_DIR:-$root_dir/reports}"

usage() {
  cat <<'EOF'
Usage: cpu-recorder.sh

Select multiple processes with fzf and record CPU usage to a CSV file.
Use Tab to select, Enter to start, and Ctrl-C to stop.

Environment:
  OUTPUT_DIR  Directory for CSV files
EOF
}

if [[ "${1:-}" == '-h' || "${1:-}" == '--help' ]]; then
  usage
  exit 0
fi

for command in fzf pidstat ps; do
  if ! command -v "$command" >/dev/null 2>&1; then
    printf '%s is not installed.\n' "$command" >&2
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
  --header='Tab: select multiple / Enter: start recording')" || exit 0

mapfile -t selected_pids < <(printf '%s\n' "$selection" | awk '{ print $1 }' | sort -nu)
declare -a pids=()
for pid in "${selected_pids[@]}"; do
  [[ "$pid" =~ ^[0-9]+$ ]] && [[ -d "/proc/$pid" ]] && pids+=("$pid")
done

if (( ${#pids[@]} == 0 )); then
  echo 'No running process was selected.' >&2
  exit 1
fi

mkdir -p "$output_root"
output_file="$output_root/cpu-$(date +'%Y%m%d-%H%M%S').csv"
pid_list="$(IFS=,; echo "${pids[*]}")"
printf 'timestamp,pid,command,cpu_percent\n' > "$output_file"

printf 'Recording PID(s) %s to %s\n' "$pid_list" "$output_file"
echo 'Press Ctrl-C to stop.'

LC_ALL=C stdbuf -oL pidstat -h -p "$pid_list" 1 |
  while read -r _ _ row_pid _ _ _ _ cpu _ command; do
    [[ "$row_pid" =~ ^[0-9]+$ ]] || continue
    timestamp="$(date --iso-8601=seconds)"
    printf '%s,%s,"%s",%s\n' "$timestamp" "$row_pid" "${command//\"/\"\"}" "$cpu" \
      | tee -a "$output_file"
  done
