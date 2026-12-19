#!/usr/bin/env bash
set -euo pipefail

readonly STATE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}/browseros-vnc"
readonly NOVNC_PORT="${NOVNC_PORT:-6080}"
readonly VNC_PORT="${VNC_PORT:-5900}"
healthy=1

pid_is_running() {
    [[ "$1" =~ ^[1-9][0-9]*$ ]] && kill -0 "$1" 2>/dev/null
}

for name in xvfb openbox vnc novnc browseros; do
    pid_file="$STATE_DIR/$name.pid"
    pid=''
    if [[ -f "$pid_file" ]]; then
        pid="$(cat "$pid_file")"
    else
        case "$name" in
            vnc) [[ -f "$STATE_DIR/x11vnc.pid" ]] && pid="$(cat "$STATE_DIR/x11vnc.pid")" ;;
            novnc) [[ -f "$STATE_DIR/websockify.pid" ]] && pid="$(cat "$STATE_DIR/websockify.pid")" ;;
            *) ;;
        esac
    fi
    if pid_is_running "$pid"; then
        printf '%-10s running (pid %s)\n' "$name" "$pid"
    else
        printf '%-10s stopped\n' "$name"
        healthy=0
    fi
done

if curl --fail --silent --show-error --max-time 3 \
    "http://127.0.0.1:${NOVNC_PORT}/vnc.html" >/dev/null; then
    printf 'noVNC      HTTP page responds on port %s\n' "$NOVNC_PORT"
else
    printf 'noVNC      HTTP page is not responding on port %s\n' "$NOVNC_PORT"
    healthy=0
fi

if timeout 3 bash -c 'exec 3<>/dev/tcp/127.0.0.1/$1' _ "$VNC_PORT" 2>/dev/null; then
    printf 'VNC        TCP port %s accepts connections\n' "$VNC_PORT"
else
    printf 'VNC        TCP port %s is not accepting connections\n' "$VNC_PORT"
    healthy=0
fi

if curl --fail --silent --show-error --max-time 3 \
    http://127.0.0.1:9200/system/health | grep -q '"status":"ok"'; then
    printf 'BrowserOS  health endpoint reports ok\n'
else
    printf 'BrowserOS  health endpoint is not responding\n'
    healthy=0
fi

if (( healthy )); then
    exit 0
fi
exit 1
