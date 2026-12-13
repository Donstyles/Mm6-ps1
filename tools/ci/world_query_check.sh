#!/usr/bin/env bash
# World query ban check (ADR-0010 Implementation Guideline 7, Validation 16; control manifest Core,
# World queries "Forbidden"): no source file outside src/core/world_query/, src/core/nav_query/
# and src/world/ names PhysicsServer3D, NavigationServer3D or PhysicsDirectSpaceState3D, so
# gameplay reaches the world only through WorldQuery, NavQuery and the registry. Prints each
# offending line under a [label]; exit 1 if any, 0 on a clean tree. Run by tools/ci/spine_check.sh
# on the same root, and by tests/integration/world_query/world_query_engine_names_test.gd over the
# real tree and a scratch file it plants under src/gameplay/ (world queries story 015).
# A text check like the spine check: a match in a comment fails too, and the line is rewritten.
#
# Allowed by name, outside the three folders (kept in step with the test's ALLOWED_FILES):
#   src/app/physics_behaviour_check.gd: Boot story 017's physics behaviour check runs server
#     bodies and queries in a scratch space at Boot stage 1 (architecture section 6.6, ADR-0010
#     Decision 15); world-queries EPIC lead ruling 6.
# Usage: tools/ci/world_query_check.sh [project root]   (default: the current directory)
root="${1:-.}"
root="${root%/}"
bad=0

mapfile -t outside < <(find "$root/src" -name '*.gd' \
  ! -path '*/src/core/world_query/*' \
  ! -path '*/src/core/nav_query/*' \
  ! -path '*/src/world/*' \
  ! -path '*/src/app/physics_behaviour_check.gd' 2>/dev/null | sort)

# check <label> <regex> <file>...: prints the label and each matching line, and fails the run.
check() {
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out
  out="$(grep -E -n -H -e "$re" "$@" 2>/dev/null)"
  if [ -n "$out" ]; then
    echo "[$label]"
    echo "$out"
    bad=1
  fi
}

check "engine server outside world_query, nav_query and world" \
  '\b(PhysicsServer3D|NavigationServer3D|PhysicsDirectSpaceState3D)\b' "${outside[@]}"

exit "$bad"
