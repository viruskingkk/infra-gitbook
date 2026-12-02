#!/usr/bin/env bash
set -euo pipefail
printf '=== HEALTH ===\n'
uptime
df -hP
if command -v systemctl >/dev/null; then
  systemctl --failed --no-pager
else
  printf 'systemctl unavailable; skip\n' >&2
fi
