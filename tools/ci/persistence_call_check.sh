#!/usr/bin/env bash
# Decision 9's call check (ADR-0003 Decision 9; Validation Criterion 9, its CI half; world-state
# story 002). Save code lives in src/persistence/ and may name only the engine members in the
# ALLOWED table below. For every .gd file under <root>/src/persistence/ the check removes comments
# (a `#` starts a comment only outside a string, since save code writes `#` in made ids) and
# reports a line that:
#   - names a `Class.member` whose class is a capitalised identifier, unless the pair is in
#     ALLOWED, the class is a save class (declared by `class_name` in a script under
#     src/persistence/) or one of the file's own constants (`const`, `enum`, inner `class`).
#     String contents are ignored for this rule. `Variant.Type` is allowed only as a type, after
#     `:` or `->` (lead ruling 2026-12-14, story 002);
#   - holds any BARRED name, whatever its arguments, string contents included. A name matches at
#     the start of an identifier, so `bytes_to_var_with_objects` and `get_node_or_null` count;
#     `load(` matches `preload(` too.
# Each reported line is printed once as `<file>:<line>: [reasons] <text>`; exit 1 if any, else 0.
# A text check: other calls on instances are reviewed by hand (Decision 9). Re-read both lists on
# every engine upgrade (ADR-0003 Verification Required 7).
# Usage: tools/ci/persistence_call_check.sh [project root]   (default: the current directory)
root="${1:-.}"

# Decision 9's table, as Class.member pairs.
ALLOWED="FileAccess.open FileAccess.READ FileAccess.WRITE FileAccess.file_exists \
DirAccess.rename_absolute DirAccess.remove_absolute DirAccess.make_dir_recursive_absolute \
DirAccess.get_files_at JSON.stringify JSON.parse_string \
HashingContext.new HashingContext.start HashingContext.update HashingContext.finish \
HashingContext.HASH_SHA256 Marshalls.raw_to_base64 Marshalls.base64_to_raw \
PackedByteArray.encode_double PackedByteArray.decode_double"

# Decision 9's barred names that are plain identifiers; `load(`, `call(`, `Callable(` and
# `.script` are matched by their own patterns in the awk program.
BARRED="get_var bytes_to_var decode_var base64_to_variant str_to_var to_native dict_to_inst \
ConfigFile ResourceLoader PackedScene ClassDB Expression set_script source_code GDScript \
load_resource_pack instantiate callv call_deferred set_indexed get_indexed set_meta execute \
get_node parse_expressions_for_values instance_from_id"

mapfile -t files < <(find "$root/src/persistence" -name '*.gd' 2>/dev/null | sort)
if [ "${#files[@]}" -eq 0 ]; then
  echo "persistence_call_check: no scripts under $root/src/persistence"
  exit 0
fi

save_classes="$(grep -h -E '^class_name[[:space:]]+[A-Za-z_]' "${files[@]}" \
  | awk '{ printf "%s,", $2 }')"

bad=0
for file in "${files[@]}"; do
  own="$(grep -E -o '^[[:space:]]*(const|enum|class)[[:space:]]+[A-Z][A-Za-z0-9_]*' "$file" \
    | awk '{ printf "%s,", $2 }')"
  awk -v saves="$save_classes" -v owns="$own" -v allowed_list="$ALLOWED" \
      -v barred_list="$BARRED" '
    BEGIN {
      n = split(saves "," owns, names, ",")
      for (k = 1; k <= n; k++) if (names[k] != "") ok_class[names[k]] = 1
      n = split(allowed_list, pairs, " ")
      for (k = 1; k <= n; k++) allowed[pairs[k]] = 1
      nb = split(barred_list, barred, " ")
      left = "(^|[^A-Za-z0-9_])"
      open_triple = ""
      found = 0
    }
    {
      # code: the line without its comment; bare: the same with string contents blanked.
      code = ""; bare = ""; len = length($0); i = 1; q = open_triple
      while (i <= len) {
        ch = substr($0, i, 1)
        if (q != "") {
          if (length(q) == 3 && substr($0, i, 3) == q) {
            code = code q; bare = bare q; i += 3; q = ""; continue
          }
          if (ch == "\\" && i < len) {
            code = code substr($0, i, 2); bare = bare "  "; i += 2; continue
          }
          if (length(q) == 1 && ch == q) { code = code ch; bare = bare ch; i++; q = ""; continue }
          code = code ch; bare = bare " "; i++; continue
        }
        if (ch == "#") break
        if (ch == "\"" || ch == "\047") {
          if (substr($0, i, 3) == ch ch ch) { q = ch ch ch; code = code q; bare = bare q; i += 3; continue }
          q = ch; code = code ch; bare = bare ch; i++; continue
        }
        code = code ch; bare = bare ch; i++
      }
      open_triple = (length(q) == 3) ? q : ""

      why = ""
      for (k = 1; k <= nb; k++) if (code ~ (left barred[k])) why = why " " barred[k]
      if (code ~ (left "(pre)?load\\(")) why = why " load("
      if (code ~ (left "call\\(")) why = why " call("
      if (code ~ (left "Callable\\(")) why = why " Callable("
      if (code ~ /\.script([^A-Za-z0-9_]|$)/) why = why " .script"

      gsub(/(:|->)[ \t]*Variant\.Type/, "_TYPE_", bare)
      rest = bare; prev = ""
      while (match(rest, /[A-Z][A-Za-z0-9_]*\.[A-Za-z_][A-Za-z0-9_]*/)) {
        before = (RSTART > 1) ? substr(rest, RSTART - 1, 1) : prev
        token = substr(rest, RSTART, RLENGTH)
        prev = substr(rest, RSTART + RLENGTH - 1, 1)
        rest = substr(rest, RSTART + RLENGTH)
        if (before ~ /[A-Za-z0-9_.]/) continue
        dot = index(token, ".")
        cls = substr(token, 1, dot - 1)
        if ((cls in ok_class) || (token in allowed)) continue
        why = why " " token
      }

      if (why != "") {
        printf "%s:%d: [%s] %s\n", FILENAME, FNR, substr(why, 2), $0
        found = 1
      }
    }
    END { exit found }
  ' "$file" || bad=1
done

if [ "$bad" -ne 0 ]; then
  echo "persistence_call_check: save code names engine members outside ADR-0003 Decision 9 (lines above)"
fi
exit "$bad"
