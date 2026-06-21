#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: journal-follow.sh

Select one systemd service with fzf and follow its journal.
Use Ctrl-C to stop following logs.
EOF
}

if [[ "${1:-}" == '-h' || "${1:-}" == '--help' ]]; then
  usage
  exit 0
fi

for command in fzf systemctl journalctl; do
  if ! command -v "$command" >/dev/null 2>&1; then
    printf '%s is not installed.\n' "$command" >&2
    exit 1
  fi
done

selection="$({
  systemctl --user list-units --type=service --all --no-legend --plain \
    | awk '{ print "user", $1, $3, $4 }'
  systemctl list-units --type=service --all --no-legend --plain \
    | awk '{ print "system", $1, $3, $4 }'
} | sort -k1,1 -k2,2 | fzf \
  --layout=reverse \
  --height=90% \
  --border \
  --prompt='Service> ' \
  --header='SCOPE UNIT ACTIVE SUB')" || exit 0

read -r scope unit _ <<< "$selection"
printf 'Following %s service: %s (Ctrl-C to stop)\n' "$scope" "$unit"

if [[ "$scope" == user ]]; then
  exec journalctl --user -f -n 100 -u "$unit"
else
  exec journalctl -f -n 100 -u "$unit"
fi
