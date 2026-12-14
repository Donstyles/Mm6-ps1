## The bake's report (ADR-0001 Decision 7): the physics engine, the three source hashes in order,
## each step with its time, the steps' own lines, warnings and errors, and the result. The bake
## prints it and writes it beside its output; any error makes the bake exit nonzero.
##
## Times and paths are in the report only, never in the data compared between two bakes.
##
## **Seconds per 10,000 output triangles** (story 080; ADR-0001 amendment 2026-12-14 (d), "Bake
## Time"): each step's line gives its seconds and its seconds per 10,000 of the triangles the bake
## draws (the cells' and the parts'), and a line gives that count, so the bake is seen to grow no
## faster than its triangles. A bake that stopped before drawing any says so in place of the rate.
##
## Example: `report.fail("build: %s" % line)`, then `print(report.text())`.
class_name BakeReport
extends RefCounted

## The names of the three sources, in the order their hashes are written.
const SOURCE_NAMES: Array[String] = ["layout", "script", "ids.txt"]

## The place baked.
var place_name: String = ""
## The physics engine the process runs, as the project names it.
var physics_engine: String = ""
## The sources' paths, in `SOURCE_NAMES` order.
var source_paths: PackedStringArray = PackedStringArray()
## The sources' SHA-256 hex, in `SOURCE_NAMES` order.
var source_hashes: PackedStringArray = PackedStringArray()
## Each step run, in order.
var step_names: PackedStringArray = PackedStringArray()
## Each step's time, in microseconds.
var step_usec: PackedInt64Array = PackedInt64Array()
## The triangles the bake draws, by what drew them (`cells`, `parts`); their sum divides the steps' times.
var output_triangles: Dictionary[String, int] = {}
## What the steps observed: counts and figures.
var lines: PackedStringArray = PackedStringArray()
## Warnings: the bake goes on.
var warnings: PackedStringArray = PackedStringArray()
## Errors: the bake fails.
var errors: PackedStringArray = PackedStringArray()


## Records a step and its time.
func add_step(step_name: StringName, usec: int) -> void:
	step_names.append(String(step_name))
	step_usec.append(usec)


## Adds `count` triangles drawn by `what` (the cells, the parts) to the output triangles.
func add_output_triangles(what: String, count: int) -> void:
	output_triangles[what] = output_triangles.get(what, 0) + count


## Returns the triangles the bake draws, in all.
func output_triangle_count() -> int:
	var total: int = 0
	for what: String in output_triangles:
		total += output_triangles[what]
	return total


## Returns the line of step `i`: its seconds and its seconds per 10,000 output triangles.
func step_line(i: int) -> String:
	var seconds: float = step_usec[i] / 1000000.0
	var total: int = output_triangle_count()
	if total <= 0:
		return "Step %s: %.3f s; no output triangles to divide by" % [step_names[i], seconds]
	return "Step %s: %.3f s; %.4f s per 10,000 output triangles" % [step_names[i], seconds, seconds * 10000.0 / total]


## Returns the steps' time in all, in microseconds.
func steps_usec() -> int:
	var total: int = 0
	for usec: int in step_usec:
		total += usec
	return total


## Notes the steps' time against the cold-bake budget of `budget_seconds` (ADR-0001 Amendment
## 2026-12-14 (d)) and the share of it used, and warns, never fails, when the steps pass
## `warn_percent` of it (story 089).
func watch_budget(budget_seconds: int, warn_percent: int) -> void:
	var seconds: float = steps_usec() / 1000000.0
	var share: float = seconds * 100.0 / budget_seconds if budget_seconds > 0 else INF
	note("cold-bake budget: steps took %.3f s, %.1f %% of %d s (warned over %d %%; ADR-0001 Amendment 2026-12-14 (d))"
			% [seconds, share, budget_seconds, warn_percent])
	if share > warn_percent:
		warn("cold-bake budget: steps took %.3f s, %.1f %% of the %d s cap, over the %d %% watch line"
				% [seconds, share, budget_seconds, warn_percent])


## Adds an observation.
func note(line: String) -> void:
	lines.append(line)


## Adds a warning.
func warn(line: String) -> void:
	warnings.append(line)


## Adds an error; the bake will fail.
func fail(line: String) -> void:
	errors.append(line)


## Returns true when any error was added.
func failed() -> bool:
	return not errors.is_empty()


## Returns the report as text, one item a line, ending with `Result: OK` or `Result: FAILED`.
func text() -> String:
	var out: PackedStringArray = PackedStringArray()
	out.append("Bake report: %s" % place_name)
	out.append("Physics engine: %s" % physics_engine)
	for i: int in source_hashes.size():
		var path: String = source_paths[i] if i < source_paths.size() else ""
		out.append("Source %d %s: %s %s" % [i + 1, SOURCE_NAMES[i], path, source_hashes[i]])
	var total_usec: int = 0
	for i: int in step_names.size():
		out.append(step_line(i))
		total_usec += step_usec[i]
	var parts: PackedStringArray = PackedStringArray()
	for what: String in output_triangles:
		parts.append("%s %d" % [what, output_triangles[what]])
	out.append("Output triangles: %d (drawn: %s)" % [output_triangle_count(), ", ".join(parts) if not parts.is_empty() else "none"])
	var count: int = output_triangle_count()
	out.append("Steps in all: %.3f s%s" % [total_usec / 1000000.0,
			"; %.4f s per 10,000 output triangles" % (total_usec / 1000000.0 * 10000.0 / count) if count > 0 else ""])
	for line: String in lines:
		out.append("Line: %s" % line)
	for line: String in warnings:
		out.append("Warning: %s" % line)
	for line: String in errors:
		out.append("Error: %s" % line)
	out.append("Result: %s" % ("FAILED" if failed() else "OK"))
	return "\n".join(out)
