## The bake's report (ADR-0001 Decision 7): the physics engine, the three source hashes in order,
## each step with its time, the steps' own lines, warnings and errors, and the result. The bake
## prints it and writes it beside its output; any error makes the bake exit nonzero.
##
## Times and paths are in the report only, never in the data compared between two bakes.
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
	for i: int in step_names.size():
		out.append("Step %s: %.3f ms" % [step_names[i], step_usec[i] / 1000.0])
	for line: String in lines:
		out.append("Line: %s" % line)
	for line: String in warnings:
		out.append("Warning: %s" % line)
	for line: String in errors:
		out.append("Error: %s" % line)
	out.append("Result: %s" % ("FAILED" if failed() else "OK"))
	return "\n".join(out)
