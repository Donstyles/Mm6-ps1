#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Creature cost spike: runs every suite headless and prints one summary table.
# Usage: ./run.sh [logdir]   (default ./out). Run from a copy outside the game project.
# The edge-removal-off run writes a temporary override.cfg here and deletes it afterwards.
set -u
cd "$(dirname "$0")"
OUT="${1:-out}"
mkdir -p "$OUT"
G="timeout 600 godot --headless --fixed-fps 60 --path ."

rm -f override.cfg
$G -- --suite=all --backface=1 > "$OUT/all_1.log" 2>&1
$G -- --suite=all --backface=1 > "$OUT/all_2.log" 2>&1
$G -- --suite=walk --backface=0 > "$OUT/walk_backface_off.log" 2>&1
printf '; PROTOTYPE - NOT FOR PRODUCTION\n[physics]\njolt_physics_3d/queries/use_enhanced_internal_edge_removal=false\n' > override.cfg
$G -- --suite=walk --backface=1 > "$OUT/walk_edge_removal_off.log" 2>&1
rm -f override.cfg

table() {  # $1 log, $2 label
	grep '^SUMMARY|' "$1" | while IFS='|' read -r _ key val; do
		printf '| %s | %s | %s |\n' "$2" "$key" "$val"
	done
}
echo "| run | item | result |"
echo "|---|---|---|"
table "$OUT/all_1.log" "run 1"
grep '^SUMMARY|\(walk\|one think\|24 \|thinks\|probe cap\|path \)' "$OUT/all_2.log" | while IFS='|' read -r _ key val; do
	printf '| run 2 | %s | %s |\n' "$key" "$val"; done
grep '^SUMMARY|walk' "$OUT/walk_backface_off.log" | while IFS='|' read -r _ key val; do
	printf '| backface off | %s | %s |\n' "$key" "$val"; done
grep '^SUMMARY|\(walk\|seam\)' "$OUT/walk_edge_removal_off.log" | while IFS='|' read -r _ key val; do
	printf '| query edge removal off | %s | %s |\n' "$key" "$val"; done
echo
for f in "$OUT"/*.log; do
	printf '%s: %s\n' "$(basename "$f")" "$(grep '^TOTAL' "$f")"
done
