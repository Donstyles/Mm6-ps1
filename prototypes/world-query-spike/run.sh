#!/usr/bin/env bash
# PROTOTYPE - NOT FOR PRODUCTION
# Runs every suite headless and writes one log per run into $OUT (default ./out).
# Separate-thread runs write a temporary override.cfg into the project folder
# and delete it afterwards.
set -u
cd "$(dirname "$0")"
OUT="${1:-out}"
mkdir -p "$OUT"
G="timeout 300 godot --headless --path ."

mt_on()  { printf '; PROTOTYPE - NOT FOR PRODUCTION\n[physics]\n3d/run_on_separate_thread=true\n' > override.cfg; }
edge_on() { printf '; PROTOTYPE - NOT FOR PRODUCTION\n[physics]\njolt_physics_3d/queries/use_enhanced_internal_edge_removal=true\n' > override.cfg; }
off()    { rm -f override.cfg; }

off
# Q1-Q4: display rate equal to, above and below the physics rate; main thread
$G --fixed-fps 60  -- --suite=timing --tps=60 > "$OUT/timing_f60_t60.log" 2>&1
$G --fixed-fps 240 -- --suite=timing --tps=60 > "$OUT/timing_f240_t60.log" 2>&1
$G --fixed-fps 20  -- --suite=timing --tps=60 > "$OUT/timing_f20_t60.log" 2>&1
$G --fixed-fps 60  -- --suite=timing --tps=1  > "$OUT/timing_f60_t1.log" 2>&1
# same, physics on a separate thread
mt_on
$G --fixed-fps 60  -- --suite=timing --tps=60 > "$OUT/timing_mt_f60_t60.log" 2>&1
$G --fixed-fps 240 -- --suite=timing --tps=60 > "$OUT/timing_mt_f240_t60.log" 2>&1
$G --fixed-fps 20  -- --suite=timing --tps=60 > "$OUT/timing_mt_f20_t60.log" 2>&1
# Q5
$G --fixed-fps 60  -- --suite=q5 --tps=60 > "$OUT/q5_mt.log" 2>&1
off
$G --fixed-fps 60  -- --suite=q5 --tps=60 > "$OUT/q5_main.log" 2>&1
# Q9
for m in world_inactive server_inactive second_space; do
	$G --fixed-fps 60 -- --suite=space --space=$m --tps=60 > "$OUT/space_$m.log" 2>&1
done
# Q6
$G --fixed-fps 60 -s res://q6_tree.gd > "$OUT/q6_f60.log" 2>&1
$G -s res://q6_tree.gd > "$OUT/q6_unfixed.log" 2>&1
mt_on
$G --fixed-fps 60 -s res://q6_tree.gd > "$OUT/q6_mt_f60.log" 2>&1
off
# Q7, default query edge removal and with it on
$G --fixed-fps 60 -- --suite=cast > "$OUT/cast.log" 2>&1
edge_on
$G --fixed-fps 60 -- --suite=cast > "$OUT/cast_edge.log" 2>&1
off
# Comparison only: the timing suite on GodotPhysics3D
printf '; PROTOTYPE - NOT FOR PRODUCTION\n[physics]\n3d/physics_engine="GodotPhysics3D"\n' > override.cfg
$G --fixed-fps 60 -- --suite=timing --tps=60 > "$OUT/timing_godotphysics_f60_t60.log" 2>&1
off
# Q8
$G --fixed-fps 60 -- --suite=cost > "$OUT/cost.log" 2>&1
echo "logs in $OUT"
