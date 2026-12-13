#!/usr/bin/env bash
# Sound ban check (ADR-0012 Implementation Guidelines 1 to 3, Decision 8, the Alternatives list;
# control manifest Sound "Forbidden Approaches"). Prints each offending line under a [label];
# exit 1 if any, 0 on a clean tree. Run by tools/ci/spine_check.sh on the same root, and alone by
# tests/unit/sound/sound_ban_check_test.gd over the fixture trees in tests/fixtures/sound_bans/.
# A text check like the spine check: a match in a comment fails too, and the line is rewritten.
# Each ban has its own pattern and no two overlap, so a planted line is reported once. What it
# cannot see (a bus index held across calls, a connect to another AudioStreamPlayer signal, an
# effect toggled on the Room bus) is code review's.
# Usage: tools/ci/sound_check.sh [project root]   (default: the current directory)
root="${1:-.}"
root="${root%/}"
bad=0

# Every .gd file under <root>/src except the two files allowed to name the engine's audio classes.
mapfile -t all < <(find "$root/src" -name '*.gd' 2>/dev/null | sort)
mapfile -t not_homes < <(find "$root/src" -name '*.gd' ! -name engine_voice_output.gd ! -name voice_bus_pool.gd 2>/dev/null | sort)
mapfile -t audio_files < <(find "$root/src/audio" -name '*.gd' 2>/dev/null | sort)

# check <label> <pcre> <file>...: prints the label and each matching line, and fails the run.
check() {
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out
  out="$(grep -P -n -H -e "$re" "$@" 2>/dev/null)"
  if [ -n "$out" ]; then
    echo "[$label]"
    echo "$out"
    bad=1
  fi
}

# Guideline 1: only the two homes name these.
check "audio engine class outside its two files" '\b(AudioServer|AudioStreamPlayer(2D)?|AudioEffect(?!Limiter\b)\w*)\b' "${not_homes[@]}"
# Alternatives: banned everywhere, the two homes included.
check "AudioStreamPlayer3D" '\bAudioStreamPlayer3D\b' "${all[@]}"
check "AudioStreamPolyphonic" '\bAudioStreamPolyphonic\b' "${all[@]}"
check "AudioStreamGenerator" '\bAudioStreamGenerator\b' "${all[@]}"
check "AudioEffectLimiter" '\bAudioEffectLimiter\b' "${all[@]}"
# Decision 8: no code waits on a player's end.
check "finished connected" '(\bfinished\s*\.\s*connect\w*\(|\bconnect\w*\(\s*[&]?["'"'"']finished["'"'"'])' "${all[@]}"
check "Tween on audio" '(\bTween\b|\bcreate_tween\b)' "${audio_files[@]}"
check "set_bus_layout" '\bset_bus_layout\b' "${all[@]}"
check "pitch_scale zero" '\bpitch_scale\s*=\s*0(\.0*)?\s*(#.*)?$' "${all[@]}"
check "set_bus_bypass_effects" '\bset_bus_bypass_effects\b' "${all[@]}"
check "set_bus_effect_enabled outside its two files" '\bset_bus_effect_enabled\b' "${not_homes[@]}"

# Guideline 3: no layout file, and the project setting stays unset.
layouts="$(find "$root" -name 'default_bus_layout*.tres' -not -path "$root/.git/*" -not -path "$root/tests/fixtures/*" 2>/dev/null | sort)"
if [ -n "$layouts" ]; then
  echo "[default_bus_layout file]"
  echo "$layouts"
  bad=1
fi
setting="$(grep -n -H -E '^(audio/)?buses/default_bus_layout' "$root/project.godot" 2>/dev/null)"
if [ -n "$setting" ]; then
  echo "[default_bus_layout setting]"
  echo "$setting"
  bad=1
fi

exit "$bad"
