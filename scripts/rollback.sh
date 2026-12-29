#!/usr/bin/env bash
set -euo pipefail

RELEASE_ID="${1:?Provide retained release ID}"

BASE_DIR="/opt/founddesk"
TARGET="${BASE_DIR}/releases/${RELEASE_ID}"
VERIFY="${BASE_DIR}/scripts/verify.sh"

[[ "$(id -u)" -eq 0 ]] || { echo "Run as root."; exit 1; }
[[ "$RELEASE_ID" =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]] || { echo "Invalid release ID."; exit 1; }
[[ -f "$TARGET/index.html" ]] || { echo "Release not found: $RELEASE_ID"; exit 1; }

PREVIOUS=""
if [[ -L "$BASE_DIR/current" ]]; then
    PREVIOUS=$(readlink -f "$BASE_DIR/current")
fi

switch_to() {
    ln -sfn "$1" "$BASE_DIR/current.next"
    mv -Tf "$BASE_DIR/current.next" "$BASE_DIR/current"
    systemctl reload nginx
}

echo "Rolling back to $RELEASE_ID"

if ! switch_to "$TARGET" || ! "$VERIFY"; then
    echo "Rollback verification failed."
    if [[ -n "$PREVIOUS" ]]; then
        switch_to "$PREVIOUS"
        EXPECTED_VERSION= EXPECTED_BUILD= "$VERIFY"
    fi
    exit 1
fi

echo "ROLLBACK_SUCCESS"