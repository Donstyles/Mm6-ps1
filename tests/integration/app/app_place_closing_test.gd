## World-structure story 013b: the game closes clean after a place has loaded. A second engine process
## on `app_place_closing_probe.tscn` boots the real App on the shipped data with the Title row taken out
## in memory, loads `gate_court` through the launch Loading, sends the close request on the first
## Exploring frame and quits through `close_if_asked`. Its output must hold no leaked object, no
## resource in use at exit, no RID allocation, no `ERROR:` line, and no `Shader uses global parameter
## ... removed` warning (a material reading a global outlived the bridge's teardown). Headless the
## dummy renderer prints no shader warning, so the probe also prints how many materials the warm-up
## kept in Game flow's launch list still holds (the cause found here; criterion 3); windowed under xvfb
## the engine's own warning is read as well (criteria 1 and 2).
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/app/app_place_closing_probe.tscn"
const _EXIT_LINES: Array[String] = [
	"ObjectDB instances were leaked",
	"resources still in use at exit",
	"RID allocations of type",
	"Shader uses global parameter",
]


func test_headless_close_after_gate_court_loaded_is_clean_and_the_warm_up_holds_no_material() -> void:
	# Arrange, Act
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]
	# Assert
	assert_eq(result["code"], 0, "\n".join(lines))
	assert_true(lines.has("PROBE top=exploring frame=%d held=gate_court faults=1" % _marker_frame(lines)),
			"gate_court was held on the first Exploring frame with only the expected fault")
	assert_true(lines.has("PROBE warm_up_held=0"), "the kept warm-up let go of its materials at DONE")
	assert_true(lines.has("PROBE quit rids=0 faults=1"), "every RID freed, no fault from the close")
	_assert_clean(lines)


func test_windowed_close_after_gate_court_loaded_prints_no_removed_global_or_leak() -> void:
	# Arrange, Act
	var result: Dictionary = ProbeRun.run_windowed(_PROBE)
	var lines: Array[String] = result["lines"]
	# Assert
	assert_eq(result["code"], 0, "\n".join(lines))
	assert_true(ProbeRun.index_of(lines, "PROBE top=exploring") >= 0, "the load reached Exploring")
	assert_true(lines.has("PROBE quit rids=0 faults=1"), "every RID freed, no fault from the close")
	_assert_clean(lines)


# No exit-leak line, no removed-global warning and no `ERROR:` line. The probe's sink prints log
# entries as `LOG` lines (its one expected fault, the Title screen refused, among them), so an
# `ERROR:` line is the engine's own.
func _assert_clean(lines: Array[String]) -> void:
	var found: Array[String] = []
	for line: String in lines:
		for bad: String in _EXIT_LINES:
			if line.contains(bad):
				found.append(line)
		if line.begins_with("ERROR:"):
			found.append(line)
	assert_true(found.is_empty(), "%d unclean lines, first: %s" % [found.size(),
			found[0] if not found.is_empty() else ""])


# The frame number on the `PROBE top=` line, or -1.
func _marker_frame(lines: Array[String]) -> int:
	var at: int = ProbeRun.index_of(lines, "PROBE top=exploring frame=")
	if at < 0:
		return -1
	return int(lines[at].trim_prefix("PROBE top=exploring frame=").get_slice(" ", 0))
