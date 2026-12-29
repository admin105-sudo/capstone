#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1}"
EXPECTED_VERSION="${EXPECTED_VERSION:-}"
EXPECTED_BUILD="${EXPECTED_BUILD:-}"

systemctl is-active --quiet nginx

fetch() {
    curl --fail --silent --show-error "${BASE_URL}/$1"
}

INDEX=$(fetch "")
fetch "health.json" > /dev/null
VERSION_JSON=$(fetch "version.json")

# Check every local CSS/JS file referenced by index.html
ASSETS=$(echo "$INDEX" | grep -oE '(src|href)="[^"]+\.(js|css)"' | cut -d'"' -f2 || true)
for asset in $ASSETS; do
    [[ "$asset" == http* ]] && continue
    asset="${asset#./}"
    fetch "${asset#/}" > /dev/null
done

echo "$VERSION_JSON" | jq -e '.version and .build' > /dev/null
ACTUAL_VERSION=$(echo "$VERSION_JSON" | jq -r '.version')
ACTUAL_BUILD=$(echo "$VERSION_JSON" | jq -r '.build')

if [[ -n "$EXPECTED_VERSION" && "$ACTUAL_VERSION" != "$EXPECTED_VERSION" ]]; then
    echo "Version mismatch!"
    exit 1
fi

if [[ -n "$EXPECTED_BUILD" && "$ACTUAL_BUILD" != "$EXPECTED_BUILD" ]]; then
    echo "Build mismatch!"
    exit 1
fi

echo "Version: $ACTUAL_VERSION, Build: $ACTUAL_BUILD"
echo "SMOKE_SUCCESS"