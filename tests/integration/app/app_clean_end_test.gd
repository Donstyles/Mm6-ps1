## Boot story 013: a closed game leaves nothing behind (ADR-0005 Decision 10 and Validation 11;
## TR-boot-012). Checked in the second engine process of story 012 (ruling 2026-12-13): the probe
## takes a `WeakRef` to every object field of `Services` and to every entry of `built` and the
## orphan and bus counts before Boot, and after the closing frame frees App and drops `Services`.
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/app/app_closing_probe.tscn"


func test_every_built_object_is_gone_and_the_counts_are_as_before_boot() -> void:
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]

	assert_eq(result["code"], 0, "\n".join(lines))
	var weak_lines: int = 0
	for line: String in lines:
		if line.begins_with("PROBE weak "):
			weak_lines += 1
			assert_true(line.ends_with("alive=false"), line)
	assert_ge(weak_lines, 10, "the probe took WeakRefs to the fields and to built")
	var orphans: String = lines[ProbeRun.index_of(lines, "PROBE orphans ")]
	var buses: String = lines[ProbeRun.index_of(lines, "PROBE buses ")]
	assert_eq(_after(orphans), _before(orphans), orphans)
	assert_eq(_after(buses), _before(buses), buses)
	for line: String in lines:
		assert_false(line.contains("ObjectDB instances were leaked"), line)


func test_the_probe_sees_a_leaked_object_as_alive() -> void:
	var held: RefCounted = RefCounted.new()
	var weak: WeakRef = weakref(held)

	assert_true(weak.get_ref() != null)
	held = null
	assert_null(weak.get_ref())


func _before(line: String) -> int:
	return int(line.get_slice("before=", 1).get_slice(" ", 0))


func _after(line: String) -> int:
	return int(line.get_slice("after=", 1))
