#!/usr/bin/env bash
# Heroes and party call check (ADR-0018 Implementation Guidelines 5 and 6; heroes-and-party stories
# 015 and 018):
# - Guideline 6: Creature behaviour is the only caller of `add_creature_bearer(` and
#   `remove_creature_bearer(`, so no source file outside src/gameplay/creatures/ and src/party/
#   calls either.
# - Guideline 5: Hits is the only caller of `PartyPools.change_health` with a negative amount and
#   Hero actions' draught the only positive one, so no source file outside src/gameplay/hits/,
#   src/gameplay/hero_actions/ and src/party/ (the module and its hero receiver adapter) calls
#   `change_health(`. A line declaring one
# (`func add_creature_bearer(`, an override of `PartyStats` such as Movement's stand-in) is not a
# call and passes. Prints each offending line under a [label]; exit 1 if any, 0 on a clean tree.
# Run by tools/ci/spine_check.sh on the same root, and by
# tests/integration/party/party_call_check_test.gd over the real tree and a scratch tree it plants.
# A text check like the spine check: a call in a comment fails too, and the line is rewritten.
# Usage: tools/ci/party_call_check.sh [project root]   (default: the current directory)
root="${1:-.}"
root="${root%/}"
bad=0

mapfile -t outside < <(find "$root/src" -name '*.gd' \
  ! -path '*/src/gameplay/creatures/*' \
  ! -path '*/src/party/*' 2>/dev/null | sort)

mapfile -t outside_pools < <(find "$root/src" -name '*.gd' \
  ! -path '*/src/gameplay/hits/*' \
  ! -path '*/src/gameplay/hero_actions/*' \
  ! -path '*/src/party/*' 2>/dev/null | sort)

# calls <label> <regex> <file>...: prints the label and each matching line that is not a `func`
# line declaring the method, and fails the run.
calls() {
  local label="$1" re="$2"; shift 2
  [ "$#" -eq 0 ] && return
  local out
  out="$(grep -E -n -H -e "$re" "$@" 2>/dev/null | grep -v -E '^[^:]+:[0-9]+:[[:space:]]*(static[[:space:]]+)?func[[:space:]]')"
  if [ -n "$out" ]; then
    echo "[$label]"
    echo "$out"
    bad=1
  fi
}

calls "creature bearer call outside creatures and party" \
  '(^|[^A-Za-z0-9_])(add|remove)_creature_bearer\(' "${outside[@]}"

calls "change_health call outside hits, hero_actions and party" \
  '(^|[^A-Za-z0-9_])change_health\(' "${outside_pools[@]}"

exit "$bad"
