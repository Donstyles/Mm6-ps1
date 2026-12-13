#!/usr/bin/env bash
# Runs the picture tests (period rendering story 013; lead ruling 5: `tests/picture/`, their own
# xvfb runner, beside `tests/perf/`). `bash tests/run.sh` is headless and draws nothing, so these
# are never run there. Each picture suite is a SceneTree script drawn with the project's renderer
# (Compatibility on the container's llvmpipe; checked inside, never forced):
#   tests/picture/run_picture.gd             the kept-picture compare: each view in tests/picture/views/
#                                            against tests/picture/kept/<view>.png (ADR-0002 Validation 1)
#   tests/picture/*_picture.gd (others)      a shader story's measured checks (story 014 onward)
#   tests/picture/picture_runner_selfcheck.gd the compare's own failure paths (planted change, NOT RUN)
# Each prints `PICTURE PASS|FAIL|NOT RUN ...` lines and quits 0, 1 or 2 (2: NOT RUN, never a pass).
# A run fails on a failed check, a NOT RUN view, a script or parse error, an engine ERROR line, a
# shader-global warning, or a hang. Missing `xvfb-run` is a failure, never a skip.
#
# Usage: bash tests/picture/run_picture.sh [filter] [-- extra engine args, e.g. --rendering-method mobile]
#        bash tests/picture/run_picture.sh --keep <view> --reason "<why the picture changed>"
#        bash tests/picture/run_picture.sh --renderer mobile [filter]
#   The third form is the other renderer's run (period rendering story 027; ADR-0002 Validation 2),
#   ADVISORY and never part of the Compatibility run above: run_picture.gd's views drawn under Mobile
#   on the container's software Vulkan and compared with the Compatibility kept pictures (mean under
#   3 in 255; views marked HAS_DYNAMIC_LIGHT or HAS_ADDITIVE_EFFECT drawn, not compared), the same
#   views drawn once under Forward+ (not compared), and every shader story's suite run under Mobile
#   and once under Forward+, so every production shader is compiled and drawn under both (each
#   suite checks only that its views draw there). Here an engine WARNING line fails a suite too. Nothing
#   is kept.
#   The second form is the only way a kept picture is replaced: it draws the view twice, keeps it
#   when the two draws agree within 1 step, and appends the date, the view and the reason to
#   tests/picture/kept/REPLACED.md. Review the new picture before committing it.
# Exit: 0 all passed, 1 a check failed, 2 a view NOT RUN, 3 an engine error, 4 no xvfb-run, 124 a hang.
# Environment: GODOT (default `godot`), PICTURE_TIME_LIMIT (seconds per suite, default 300)
set -u
cd "$(dirname "$0")/../.."
godot_bin="${GODOT:-godot}"
limit="${PICTURE_TIME_LIMIT:-300}"
command -v xvfb-run >/dev/null || { echo "PICTURE RUN FAILED: xvfb-run not on the PATH"; exit 4; }

# run_one SCRIPT NEEDED_PREFIX [user args...]: runs one suite under xvfb, prints its output and
# sets `rc` to 0 or the reason it failed.
run_one() {
  local script="$1" needed="$2"
  shift 2
  local log
  log="$(mktemp)"
  XDG_DATA_HOME="$(mktemp -d)" timeout "$limit" xvfb-run -a "$godot_bin" --audio-driver Dummy --fixed-fps 60 \
    --path . "${extra[@]}" -s "$script" -- "$@" >"$log" 2>&1
  local code=$?
  cat "$log"
  rc=0
  if [ "$code" -eq 124 ]; then
    echo "PICTURE RUN FAILED: $script did not end within ${limit} s"; rc=124
  elif [ "$code" -ne 0 ]; then
    echo "PICTURE RUN FAILED: $script exited $code"; rc="$code"
  fi
  if grep -E -q "SCRIPT ERROR|Parse Error|Failed to load script|SHADER ERROR|^ERROR:|Shader uses global parameter" "$log"; then
    echo "PICTURE RUN FAILED: $script: the engine reported an error (see the lines above)"; rc=3
  fi
  if [ "$no_warnings" -eq 1 ] && grep -E -q "WARNING" "$log"; then
    echo "PICTURE RUN FAILED: $script: the engine reported a warning under ${extra[*]} (see the lines above)"; rc=3
  fi
  if ! grep -q "^$needed" "$log"; then
    echo "PICTURE RUN FAILED: $script printed no '$needed' line"; [ "$rc" -eq 0 ] && rc=1
  fi
  rm -f "$log"
}

extra=()
no_warnings=0
if [ "${1:-}" = "--renderer" ]; then
  if [ "${2:-}" != "mobile" ] || [ "$#" -gt 3 ]; then
    echo "PICTURE RUN FAILED: usage: bash tests/picture/run_picture.sh --renderer mobile [filter]"; exit 1
  fi
  filter="${3:-}"
  no_warnings=1
  status=0
  count=0
  # keep_worst: the run's status keeps the first failure, and an engine error over any other.
  keep_worst() { if [ "$rc" -ne 0 ] && { [ "$status" -eq 0 ] || [ "$rc" -eq 3 ]; }; then status="$rc"; fi; }
  case "tests/picture/run_picture.gd" in *"$filter"*)
    for method in mobile forward_plus; do
      extra=(--rendering-method "$method")
      count=$((count + 1))
      run_one tests/picture/run_picture.gd "PICTURE PASS" --other "$method"
      keep_worst
    done ;;
  esac
  for method in mobile forward_plus; do
    extra=(--rendering-method "$method")
    for script in tests/picture/*_picture.gd; do
      [ -e "$script" ] || continue
      [ "$script" = "tests/picture/run_picture.gd" ] && continue
      case "$script" in *"$filter"*) ;; *) continue ;; esac
      count=$((count + 1))
      run_one "$script" "PICTURE PASS"
      keep_worst
    done
  done
  [ "$count" -eq 0 ] && { echo "PICTURE RUN FAILED: no picture test matched '$filter'"; exit 1; }
  if [ "$status" -eq 0 ]; then
    echo "PICTURE ADVISORY RUN PASSED: $count runs under Mobile and Forward+ (ADR-0002 Validation 2; advisory, never part of the Compatibility run)"
  else
    echo "PICTURE ADVISORY RUN FAILED: exit $status (ADR-0002 Validation 2; advisory, never part of the Compatibility run)"
  fi
  exit "$status"
fi
if [ "${1:-}" = "--keep" ]; then
  if [ "$#" -ne 4 ] || [ "$3" != "--reason" ] || [ -z "$(echo "$4" | tr -d '[:space:]')" ]; then
    echo "PICTURE RUN FAILED: usage: bash tests/picture/run_picture.sh --keep <view> --reason \"<why>\""; exit 1
  fi
  run_one tests/picture/run_picture.gd "PICTURE KEPT" --keep "$2" --reason "$4"
  exit "$rc"
fi

filter=""
if [ "$#" -gt 0 ] && [ "$1" != "--" ]; then filter="$1"; shift; fi
[ "${1:-}" = "--" ] && shift
extra=("$@")
status=0
count=0
for script in tests/picture/*_picture.gd tests/picture/picture_runner_selfcheck.gd; do
  [ -e "$script" ] || continue
  case "$script" in *"$filter"*) ;; *) continue ;; esac
  count=$((count + 1))
  run_one "$script" "PICTURE PASS"
  if [ "$rc" -ne 0 ] && { [ "$status" -eq 0 ] || [ "$rc" -eq 3 ]; }; then status="$rc"; fi
done
[ "$count" -eq 0 ] && { echo "PICTURE RUN FAILED: no picture test matched '$filter'"; exit 1; }
[ "$status" -eq 0 ] && echo "PICTURE RUN PASSED: $count suites"
exit "$status"
