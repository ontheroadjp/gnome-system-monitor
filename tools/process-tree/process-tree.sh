#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: process-tree.sh

Select a process with fzf and show its details, ancestry, children, and cgroup.
EOF
}

if [[ "${1:-}" == '-h' || "${1:-}" == '--help' ]]; then
  usage
  exit 0
fi

for command in fzf ps pstree; do
  if ! command -v "$command" >/dev/null 2>&1; then
    printf '%s is not installed.\n' "$command" >&2
    exit 1
  fi
done

selection="$({
  printf '%-8s %-12s %6s %6s %-20s %s\n' PID USER CPU% MEM% COMMAND ARGS
  ps -ww -eo pid=,user=,%cpu=,%mem=,comm=,args= --sort=-%cpu
} | fzf \
  --header-lines=1 \
  --layout=reverse \
  --height=90% \
  --border \
  --prompt='Process> ' \
  --header='Select one process')" || exit 0

read -r pid _ <<< "$selection"
if [[ ! "$pid" =~ ^[0-9]+$ ]] || [[ ! -d "/proc/$pid" ]]; then
  echo 'The selected process is no longer running.' >&2
  exit 1
fi

echo '=== Process ==='
ps -ww -p "$pid" -o pid,ppid,user,stat,%cpu,%mem,etime,lstart,comm,args
echo
echo '=== Ancestry ==='
pstree -aps "$pid"
echo
echo '=== Direct children ==='
ps -ww --ppid "$pid" -o pid,ppid,user,stat,%cpu,%mem,etime,comm,args || true
echo
echo '=== Control group ==='
sed -n '1,120p' "/proc/$pid/cgroup"
