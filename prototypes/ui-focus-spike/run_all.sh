#!/bin/bash
# PROTOTYPE - NOT FOR PRODUCTION
# Runs every suite of the ui-focus spike and writes one log per run. Usage: ./run_all.sh <logdir>
# Needs: godot 4.7.2 on PATH, Xvfb/xvfb-run, dbus-run-session, at-spi2-core, python3.12 with pyatspi, xdotool.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
out="${1:?logdir}"; mkdir -p "$out"; cd "$here"
timeout 120 godot --headless --path . --import >/dev/null 2>&1
run() { local name="$1"; shift; timeout 200 "$@" > "$out/$name.log" 2>&1; echo "$name: $(grep -h '^TOTAL' "$out/$name.log" | tail -1)"; }
run q1_headless godot --headless --path . --quit-after 5000 -- --suite=q1
run q1_x11 ./xrun.sh --quit-after 5000 -- --suite=q1 --shots="$out/shots"
run win_x11 ./xrun_acc.sh 3 --quit-after 3000 -- --suite=win
for w in a b c; do
  for s in handled none inputmap gui_off; do run "q2_${w}_${s}_x11" ./xrun.sh --quit-after 3000 -- --suite=q2 --way=$w --silence=$s; done
  run "q2_${w}_handled_headless" godot --headless --path . --quit-after 3000 -- --suite=q2 --way=$w --silence=handled
done
for w in b c; do for s in none handled inputmap; do
  run "q2_${w}_${s}_mirror_reader" ./xrun_acc.sh 3 --quit-after 3000 -- --suite=q2 --way=$w --silence=$s --acc=mirror
done; done
run q3_x11 ./xrun.sh --quit-after 3000 -- --suite=q3
run q3_headless godot --headless --path . --quit-after 3000 -- --suite=q3
run q4_headless godot --headless --path . --quit-after 3000 -- --suite=q4
run q4_x11_auto_noreader ./xrun.sh --quit-after 3000 -- --suite=q4
ACC=auto run q4_x11_auto_reader ./xrun_acc.sh 10 --quit-after 100000 -- --suite=q4 --hold=14
run q4_x11_always_reader ./xrun_acc.sh 10 --quit-after 100000 -- --suite=q4 --hold=14
for cfg in "a none" "b none" "b mirror" "b override" "b server" "c mirror"; do
  set -- $cfg
  run "q5_$1_$2" ./xrun_acc.sh 18 --quit-after 100000 -- --suite=q5 --way=$1 --acc=$2 --hold=9
done
run cost_headless godot --headless --path . --quit-after 5000 -- --suite=cost
