#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Threaded load spike: generates the test data, then runs every suite headless, one log per run.
# Usage: ./run.sh <logdir>   (about 4 minutes; writes ./data/, about 50 MB, and a temporary
# override.cfg for the synchronous-navigation runs, deleted afterwards)
set -u
cd "$(dirname "$0")"
OUT="${1:-out}"
mkdir -p "$OUT"
G="timeout 600 godot --headless --path ."
navsync() { printf '; PROTOTYPE - NOT FOR PRODUCTION\n[navigation]\nworld/map_use_async_iterations=false\nworld/region_use_async_iterations=false\n' > override.cfg; }
off() { rm -f override.cfg; }

off
$G -s res://gen.gd > "$OUT/gen.log" 2>&1
$G --fixed-fps 60 -s res://main.gd -- --suite=data > "$OUT/data.log" 2>&1
for s in q1 q1b q2 q3 q4 q5 q6 q7; do
  $G -s res://main.gd -- --suite=$s --paced > "$OUT/${s}_paced.log" 2>&1
done
# navigation: frame-rate and tick-rate variants, async (default) and synchronous
$G --fixed-fps 60  -s res://main.gd -- --suite=q6 > "$OUT/q6_f60_async.log" 2>&1
$G --fixed-fps 240 -s res://main.gd -- --suite=q6 --tps=60 > "$OUT/q6_f240_async.log" 2>&1
$G --fixed-fps 20  -s res://main.gd -- --suite=q6 --tps=60 > "$OUT/q6_f20_async.log" 2>&1
navsync
$G -s res://main.gd -- --suite=q6 --paced > "$OUT/q6_paced_sync.log" 2>&1
$G --fixed-fps 60  -s res://main.gd -- --suite=q6 > "$OUT/q6_f60_sync.log" 2>&1
$G --fixed-fps 240 -s res://main.gd -- --suite=q6 --tps=60 > "$OUT/q6_f240_sync.log" 2>&1
$G --fixed-fps 20  -s res://main.gd -- --suite=q6 --tps=60 > "$OUT/q6_f20_sync.log" 2>&1
$G -s res://main.gd -- --suite=q7 --paced > "$OUT/q7_paced_navsync.log" 2>&1
off
grep -h "^STAT\|^Q6|.*first frame\|^Q5|RESULT\|^Q5|ABANDON\|^Q5|SUBDEPS\|^Q4|" "$OUT"/*.log > "$OUT/summary.txt"
echo "logs in $OUT; summary in $OUT/summary.txt"
