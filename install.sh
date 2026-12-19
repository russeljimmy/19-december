#!/usr/bin/env bash
set -euo pipefail

readonly DOWNLOAD_URL="https://files.browseros.com/download/BrowserOS.AppImage"
readonly APP_DIR="${HOME}/Applications"
readonly APP_PATH="${APP_DIR}/BrowserOS.AppImage"
force=0

if [[ "${1:-}" == --force && $# -eq 1 ]]; then
    force=1
elif [[ $# -ne 0 ]]; then
    printf 'Usage: %s [--force]\n' "$0" >&2
    exit 2
fi

if [[ "$(uname -s)" != Linux || "$(uname -m)" != x86_64 ]]; then
    printf 'This installer currently supports Linux x86_64 only.\n' >&2
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    printf 'curl is required. Install it with: sudo apt-get install curl\n' >&2
    exit 1
fi

mkdir -p "$APP_DIR"
if [[ -f "$APP_PATH" && "$force" -eq 0 ]]; then
    magic="$(head -c 4 "$APP_PATH" | od -An -tx1 | tr -d '[:space:]')"
    if [[ "$magic" == 7f454c46 ]]; then
        printf 'Original BrowserOS AppImage is already installed at %s\n' "$APP_PATH"
        printf 'Use ./install.sh --force to download it again.\n'
        exit 0
    fi
fi

tmp_path="$(mktemp "${APP_DIR}/.BrowserOS.AppImage.XXXXXX")"
trap 'rm -f "$tmp_path"' EXIT

printf 'Downloading the original BrowserOS AppImage...\n'
curl --fail --location --retry 3 --retry-all-errors --connect-timeout 20 \
    --output "$tmp_path" "$DOWNLOAD_URL"

magic="$(head -c 4 "$tmp_path" | od -An -tx1 | tr -d '[:space:]')"
if [[ "$magic" != 7f454c46 ]]; then
    printf 'Downloaded file is not an ELF AppImage; refusing to install it.\n' >&2
    exit 1
fi

chmod 0755 "$tmp_path"
mv -f "$tmp_path" "$APP_PATH"
trap - EXIT

printf 'Installed original BrowserOS AppImage at %s\n' "$APP_PATH"
printf 'Start the desktop with ./start.sh\n'
