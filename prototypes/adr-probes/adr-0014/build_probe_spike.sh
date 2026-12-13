#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Lays out a runnable copy of the figure route spike's fifth pass with ADR-0014's probe files on top.
# Usage: build_probe_spike.sh <empty target folder outside the repository>
# Copies prototypes/figure-route-spike/ (without .godot and shots/), then overlays spike/ from here.
set -e
here="$(cd "$(dirname "$0")" && pwd)"
src="$here/../../figure-route-spike"
dst="${1:?target folder}"
mkdir -p "$dst"
(cd "$src" && tar --exclude=.godot --exclude=shots -cf - .) | (cd "$dst" && tar -xf -)
cp -r "$here/spike/." "$dst/"
echo "ready: $dst"
