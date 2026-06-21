#!/usr/bin/env bash

set -euo pipefail

threshold=10
consecutive=5
capture_now=false
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_root="${OUTPUT_DIR:-$root_dir/reports}"

usage() {
  cat <<'EOF'
Usage: gnome-incident-capture.sh [OPTIONS]

Monitor gnome-shell and capture diagnostic data when CPU usage stays high.

Options:
  --threshold PERCENT  High CPU threshold (default: 10)
  --consecutive COUNT  Required consecutive high samples (default: 5)
  --capture-now        Capture immediately without monitoring
  -h, --help           Show this help

Environment:
  OUTPUT_DIR           Parent directory for incident reports
EOF
}

while (( $# > 0 )); do
  case "$1" in
    --threshold)
      threshold="${2:?--threshold requires a value}"
      shift 2
      ;;
    --consecutive)
      consecutive="${2:?--consecutive requires a value}"
      shift 2
      ;;
    --capture-now)
      capture_now=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ ! "$threshold" =~ ^[0-9]+$ ]] || [[ ! "$consecutive" =~ ^[1-9][0-9]*$ ]]; then
  echo 'Threshold must be non-negative and consecutive count must be positive.' >&2
  exit 2
fi

pid="$(pgrep -n -x gnome-shell || true)"
if [[ -z "$pid" ]]; then
  echo 'gnome-shell is not running.' >&2
  exit 1
fi

capture() {
  local stamp report_dir
  stamp="$(date +'%Y%m%d-%H%M%S')"
  report_dir="$output_root/gnome-incident-$stamp"
  mkdir -p "$report_dir"

  {
    printf 'Captured: %s\n' "$(date --iso-8601=seconds)"
    printf 'Host: %s\n' "$(hostname)"
    printf 'Kernel: %s\n' "$(uname -r)"
    printf 'Session type: %s\n' "${XDG_SESSION_TYPE:-unknown}"
    printf 'Desktop: %s\n' "${XDG_CURRENT_DESKTOP:-unknown}"
    printf 'GNOME Shell PID: %s\n' "$pid"
    gnome-shell --version 2>&1 || true
    uptime
  } > "$report_dir/summary.txt"

  ps -eo pid,ppid,user,stat,%cpu,%mem,etime,comm,args --sort=-%cpu \
    > "$report_dir/processes.txt"
  gnome-extensions list --enabled > "$report_dir/enabled-extensions.txt" 2>&1 || true
  journalctl -b _COMM=gnome-shell --since '-15 minutes' --no-pager \
    > "$report_dir/gnome-shell.log" 2>&1 || true
  journalctl --user -b --since '-15 minutes' --no-pager \
    > "$report_dir/user-session.log" 2>&1 || true
  journalctl -k -b --since '-15 minutes' --no-pager \
    > "$report_dir/kernel.log" 2>&1 || true
  gsettings get org.gnome.mutter experimental-features \
    > "$report_dir/mutter-experimental-features.txt" 2>&1 || true

  printf 'Incident report saved to: %s\n' "$report_dir"
}

if [[ "$capture_now" == true ]]; then
  capture
  exit 0
fi

hz="$(getconf CLK_TCK)"
high_count=0
read -r _ _ _ _ _ _ _ _ _ _ _ _ _ previous_user previous_system _ < "/proc/$pid/stat"

printf 'Monitoring gnome-shell PID %s; capture after %s samples at >= %s%%.\n' \
  "$pid" "$consecutive" "$threshold"
echo 'Press Ctrl-C to stop.'

while sleep 1; do
  if [[ ! -r "/proc/$pid/stat" ]]; then
    echo 'gnome-shell exited before capture.' >&2
    exit 1
  fi

  read -r _ _ _ _ _ _ _ _ _ _ _ _ _ current_user current_system _ < "/proc/$pid/stat"
  ticks=$((current_user + current_system - previous_user - previous_system))
  cpu=$((ticks * 100 / hz))
  previous_user=$current_user
  previous_system=$current_system

  if (( cpu >= threshold )); then
    ((high_count += 1))
    printf '%(%H:%M:%S)T CPU: %3s%%  HIGH (%s/%s)\n' -1 "$cpu" "$high_count" "$consecutive"
  else
    high_count=0
    printf '%(%H:%M:%S)T CPU: %3s%%\n' -1 "$cpu"
  fi

  if (( high_count >= consecutive )); then
    capture
    exit 0
  fi
done
