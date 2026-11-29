#!/bin/sh
# Forward the Cursor hook JSON on stdin to payback. Exit 0 if the CLI is missing or fails.
event="${1:-}"
payback="${HOME}/.local/bin/payback"
if [ ! -x "$payback" ]; then
  cat >/dev/null
  exit 0
fi
"$payback" hook cursor "$event" || exit 0
