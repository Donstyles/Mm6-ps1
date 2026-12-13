## Events story 006: the defer graph is acyclic but for the one exempt self-edge on `asker_told`
## (ADR-0006 Decision 8, Validation 9e; TR-events-007).
extends "res://tests/support/test_case.gd"


func test_the_real_catalogue_has_no_cycle() -> void:
	var cycle: Array[StringName] = WiringCatalogue.defer_cycle(WiringCatalogue.DEFER_GRAPH)

	assert_eq(cycle, [] as Array[StringName])


func test_the_longest_chain_of_the_real_catalogue_is_three_signals() -> void:
	assert_eq(WiringCatalogue.longest_defer_chain(WiringCatalogue.DEFER_GRAPH), 3)


func test_the_asker_told_self_edge_is_skipped_by_name_only() -> void:
	var graph: Array = WiringCatalogue.DEFER_GRAPH.duplicate()

	assert_true(_has_edge(graph, &"asker_told", &"asker_told"), "the exempt edge is in the table")
	assert_eq(WiringCatalogue.defer_cycle(graph), [] as Array[StringName])


func test_a_planted_edge_that_closes_a_loop_is_found_and_names_its_signals() -> void:
	var graph: Array = WiringCatalogue.DEFER_GRAPH.duplicate()
	graph.append([&"Hero actions", &"mark_lost", [&"hero_down"]])

	var cycle: Array[StringName] = WiringCatalogue.defer_cycle(graph)

	assert_true(cycle.has(&"mark_lost"))
	assert_true(cycle.has(&"hero_down"))
	assert_eq(cycle[0], cycle[cycle.size() - 1])


func test_a_planted_self_edge_on_another_signal_is_found() -> void:
	var graph: Array = WiringCatalogue.DEFER_GRAPH.duplicate()
	graph.append([&"World structure", &"top_changed", [&"top_changed"]])

	var cycle: Array[StringName] = WiringCatalogue.defer_cycle(graph)

	assert_eq(cycle, [&"top_changed", &"top_changed"] as Array[StringName])


func _has_edge(graph: Array, from: StringName, to: StringName) -> bool:
	for line: Array in graph:
		if line[1] == from and line[2].has(to):
			return true
	return false
