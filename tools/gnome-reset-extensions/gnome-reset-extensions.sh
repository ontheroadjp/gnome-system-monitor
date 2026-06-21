#!/usr/bin/env bash

set -euo pipefail

state_file="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/last-enabled.txt"
wait_seconds="${EXTENSION_RESET_WAIT:-3}"

usage() {
  cat <<'EOF'
Usage: gnome-reset-extensions.sh [OPTION]

Without an option, save enabled extensions, disable them, wait, and restore them.

Options:
  --disable-only  Save the current list and disable all enabled extensions
  --restore       Enable extensions saved by the last run
  --list          Show currently enabled extensions
  -h, --help      Show this help

Environment:
  EXTENSION_RESET_WAIT  Seconds to wait before restoring (default: 3)
EOF
}

if ! command -v gnome-extensions >/dev/null 2>&1; then
  echo 'gnome-extensions is not installed.' >&2
  exit 1
fi

save_and_disable() {
  mapfile -t extensions < <(gnome-extensions list --enabled)
  printf '%s\n' "${extensions[@]}" > "$state_file"

  if (( ${#extensions[@]} == 0 )); then
    echo 'No enabled extension was found.'
    return
  fi

  for extension in "${extensions[@]}"; do
    printf 'Disabling %s\n' "$extension"
    gnome-extensions disable "$extension"
  done
}

restore() {
  if [[ ! -s "$state_file" ]]; then
    printf 'No saved extension list: %s\n' "$state_file" >&2
    exit 1
  fi

  while IFS= read -r extension; do
    [[ -n "$extension" ]] || continue
    printf 'Enabling %s\n' "$extension"
    gnome-extensions enable "$extension"
  done < "$state_file"
}

case "${1:-}" in
  '')
    save_and_disable
    printf 'Waiting %s seconds before restore...\n' "$wait_seconds"
    sleep "$wait_seconds"
    restore
    ;;
  --disable-only)
    save_and_disable
    ;;
  --restore)
    restore
    ;;
  --list)
    gnome-extensions list --enabled
    ;;
  -h|--help)
    usage
    ;;
  *)
    printf 'Unknown option: %s\n' "$1" >&2
    usage >&2
    exit 2
    ;;
esac
