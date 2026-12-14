## Boot story 013: a closed game leaves nothing behind (ADR-0005 Decision 10 and Validation 11;
## TR-boot-012). Checked in the second engine process of story 012 (ruling 2026-12-13): the probe
## takes a `WeakRef` to every object field of `Services` and to every entry of `built` and the
## orphan and bus counts before Boot, and after the closing frame frees App and drops `Services`.
## Boot story 020 adds the world display, the render bridge and the ledger to the `WeakRef`s, and the
## bridge's place in the teardown order.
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
		assert_false(line.contains("RID allocations of type"), line)
		assert_false(line.begins_with("ERROR:"), line)
	for field: String in ["loaded_place", "world_display", "render_bridge"]:
		assert_true(lines.has("PROBE weak %s alive=false" % field), "boot story 020: %s freed" % field)


# Boot story 020 (AC-5): the bridge is torn down once, after Sound's pieces and the kit (built after
# it) and before `save_and_load` and Movement (built before it), every node still in the tree, and
# it lets go of its light pool, its shaders and `Lights` under `WorldViewport`.
func test_the_bridge_is_torn_down_between_sound_and_save_and_load_with_every_node_in_the_tree() -> void:
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]

	assert_eq(result["code"], 0, "\n".join(lines))
	# World structure (stage 10 (e), world story 013) now sits between the bridge and Sound's pool.
	assert_true(lines.has("PROBE bridge built_after=SaveAndLoad built_before=WorldStructure"),
			"\n".join(lines))
	var before: int = lines.find(
			"PROBE bridge_watch before_teardown pool=true held=%d lights_under_viewport=true bridge_in_tree=true viewport_in_tree=true"
			% WarmUpSource.SHADERS.size())
	var after: int = lines.find(
			"PROBE bridge_watch after_teardown pool=false held=0 lights_under_viewport=false bridge_in_tree=true viewport_in_tree=true")
	assert_true(before >= 0, "\n".join(lines))
	assert_true(after > before, "\n".join(lines))
	assert_eq(_count_prefix(lines, "PROBE bridge_watch "), 2, "each side torn down once")


func _count_prefix(lines: Array[String], prefix: String) -> int:
	var count: int = 0
	for line: String in lines:
		if line.begins_with(prefix):
			count += 1
	return count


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
