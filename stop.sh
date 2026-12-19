#!/usr/bin/env bash
set -euo pipefail

readonly STATE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}/browseros-vnc"
stopped=0

for name in browseros novnc vnc openbox xvfb; do
    pid_file="$STATE_DIR/$name.pid"
    [[ -f "$pid_file" ]] || continue
    pid="$(cat "$pid_file")"
    if [[ "$pid" =~ ^[1-9][0-9]*$ ]]; then
        kill -TERM -- "-$pid" 2>/dev/null || true
        stopped=1
    fi
    rm -f "$pid_file"
done

if (( stopped )); then
    printf 'BrowserOS desktop stopped. Browser profile and password are preserved.\n'
else
    printf 'No BrowserOS desktop processes were recorded as running.\n'
fi
