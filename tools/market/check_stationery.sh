#!/usr/bin/env bash
# Run after the hill town bake and tools/market/prepare.gd on a Linux host.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export LIBGL_ALWAYS_SOFTWARE=1
for size in 1152x648 960x720; do
    mkdir "$work/$size"
    export WARD_TEST_DIR="$work/$size" XDG_DATA_HOME="$work/$size"
    args=()
    if [[ -n ${1:-} ]]; then
        mkdir -p "$1/$size"
        args=(-- "$(realpath "$1/$size")")
    fi
    echo "Rendering $size"
    timeout 240 xvfb-run -a "${GODOT:-godot}" --path . --audio-driver Dummy \
        --fixed-fps 60 --resolution "$size" -s tests/market/stationery.gd "${args[@]}" \
        2>&1 | tee "$work/output"
    if grep -Eq 'ERROR:|^FAIL ' "$work/output" || [[ $(grep -c '^PASS ' "$work/output") != 29 ]]; then
        echo "Missing or failed screen at $size" >&2
        exit 1
    fi
done
