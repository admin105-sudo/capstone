#!/usr/bin/env bash
set -euo pipefail

ZIP_FILE=$(realpath "${1:?Provide release ZIP path}")
CHECKSUM_FILE=$(realpath "${2:?Provide checksum file}")
RELEASE_ID="${3:?Provide release ID}"

BASE_DIR="/opt/founddesk"
RELEASE_DIR="${BASE_DIR}/releases/${RELEASE_ID}"
SCRIPT_DIR=$(dirname "$(realpath "$0")")
VERIFY="${BASE_DIR}/scripts/verify.sh"

[[ "$(id -u)" -eq 0 ]] || { echo "Run as root."; exit 1; }
[[ "$RELEASE_ID" =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]] || { echo "Invalid release ID."; exit 1; }

mkdir -p "$BASE_DIR/releases" "$BASE_DIR/scripts"

for s in verify.sh rollback.sh; do
    if [[ ! "$SCRIPT_DIR/$s" -ef "$BASE_DIR/scripts/$s" ]]; then
        install -m 755 "$SCRIPT_DIR/$s" "$BASE_DIR/scripts/$s"
    fi
done

cd "$(dirname "$ZIP_FILE")"
sha256sum -c "$CHECKSUM_FILE"

[[ ! -e "$RELEASE_DIR" ]] || { echo "Release already exists. Refusing overwrite."; exit 1; }
mkdir "$RELEASE_DIR"
trap '[[ "$(readlink -f "$BASE_DIR/current")" == "$RELEASE_DIR" ]] || rm -rf "$RELEASE_DIR"' EXIT

unzip -q "$ZIP_FILE" -d "$RELEASE_DIR"
chmod -R a+rX "$RELEASE_DIR"

test -f "$RELEASE_DIR/index.html"
test -f "$RELEASE_DIR/health.json"
test -f "$RELEASE_DIR/version.json"

PREVIOUS=""
if [[ -L "$BASE_DIR/current" ]]; then
    PREVIOUS=$(readlink -f "$BASE_DIR/current")
fi

ln -sfn "$RELEASE_DIR" "$BASE_DIR/current.next"
mv -Tf "$BASE_DIR/current.next" "$BASE_DIR/current"

if ! systemctl reload nginx || ! "$VERIFY"; then
    echo "Deployment verification failed."
    if [[ -n "$PREVIOUS" ]]; then
        ln -sfn "$PREVIOUS" "$BASE_DIR/current.next"
        mv -Tf "$BASE_DIR/current.next" "$BASE_DIR/current"
        systemctl reload nginx
        EXPECTED_VERSION= EXPECTED_BUILD= "$VERIFY"
    else
        rm -f "$BASE_DIR/current"
    fi
    exit 1
fi

echo "DEPLOY_SUCCESS"