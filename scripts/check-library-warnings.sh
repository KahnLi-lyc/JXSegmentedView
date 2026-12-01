#!/bin/bash
set -euo pipefail
SCRIPT_DIRECTORY="$(cd "$(dirname "$0")" && pwd)"
"$SCRIPT_DIRECTORY/check-concurrency-diagnostics.sh" "$@"
status=0
for log in "$@"; do
  if LC_ALL=C grep -En '/Sources/[^:]+:[0-9]+:[0-9]+: warning:' "$log"; then
    status=1
  fi
done
exit "$status"
