## Place pipeline story 087 ruling 38: the bake's open-edge check names a crack, a drawn edge used
## by one triangle that another drawn face's vertex lies beside without sharing, and leaves alone
## the edges on the place's outer bound and a T-junction the weld closes.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## How far the walkway's middle vertex stands off the face's top edge: the gate court's crack.
const CRACK_OFFSET: float = 0.0043
## Story 032 ruling 9's pair of faces over the walkway: the first's base middle, its half width, their
## height, the gap between them (under `PlaceOpenEdges.CRACK_REACH`, over the weld's tolerance), and
## the end of the text of either of the second's lower corners as a crack line gives it.
const PAIR_BASE: Vector3 = Vector3(1.0, 2.0, 1.5)
const PAIR_HALF_WIDTH: float = 0.5
const PAIR_HEIGHT: float = 1.0
const PAIR_GAP: float = 0.005
const PAIR_AT: String = "2.000, 1.505)"


func test_a_walkway_cut_finer_than_its_face_with_a_moved_middle_vertex_is_named_a_crack() -> void:
	var builder: PlaceBuilder = _walkway_over_face(CRACK_OFFSET)

	var lines: PackedStringArray = PlaceOpenEdges.faults(PlaceWeld.weld(builder.triangles()), builder.triangles())

	assert_true(lines.size() > 0, "the crack is named")
	assert_true(lines.size() > 0 and lines[0].contains("(1.000, 1.000, -0.004)"), "at the middle vertex: %s" % [lines])


func test_the_same_walkway_with_its_middle_vertex_on_the_faces_edge_is_welded_and_not_a_crack() -> void:
	var builder: PlaceBuilder = _walkway_over_face(0.0)

	var lines: PackedStringArray = PlaceOpenEdges.faults(PlaceWeld.weld(builder.triangles()), builder.triangles())

	assert_eq(lines.size(), 0, "no crack: %s" % [lines])


func test_a_lone_floor_whose_edges_are_all_on_the_outer_bound_has_no_crack() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(2, 0, 0), Vector3(2, 0, 2), Vector3(0, 0, 2), Vector3.UP)
	builder.quad(SHADER, Vector3(2, 0, 0), Vector3(4, 0, 0), Vector3(4, 0, 2), Vector3(2, 0, 2), Vector3.UP)

	var lines: PackedStringArray = PlaceOpenEdges.faults(PlaceWeld.weld(builder.triangles()), builder.triangles())

	assert_eq(lines.size(), 0, "no crack: %s" % [lines])


func test_two_leaf_cards_passing_within_reach_are_no_crack_and_the_real_crack_beside_them_still_is() -> void:
	# Story 032 ruling 9: a card is open by nature. The same pair drawn as masonry quads is a crack.
	var as_quads: PlaceBuilder = _walkway_over_face(CRACK_OFFSET)
	_near_pair(as_quads, false)
	var as_cards: PlaceBuilder = _walkway_over_face(CRACK_OFFSET)
	_near_pair(as_cards, true)

	var quad_lines: PackedStringArray = PlaceOpenEdges.faults(PlaceWeld.weld(as_quads.triangles()), as_quads.triangles())
	var card_lines: PackedStringArray = PlaceOpenEdges.faults(PlaceWeld.weld(as_cards.triangles()), as_cards.triangles())

	assert_true(_naming(quad_lines, PAIR_AT) > 0, "drawn as masonry, the pair is named a crack: %s" % [quad_lines])
	assert_eq(_naming(card_lines, PAIR_AT), 0, "drawn as cards, the pair is not: %s" % [card_lines])
	assert_eq(_naming(card_lines, "card #"), 0, "no card is named: %s" % [card_lines])
	assert_eq(card_lines.size(), 1, "one crack is left: %s" % [card_lines])
	assert_true(card_lines.size() == 1 and card_lines[0].contains("(1.000, 1.000, -0.004)"),
			"the walkway's crack beside the cards is still named: %s" % [card_lines])


# How many of `lines` contain `text`.
func _naming(lines: PackedStringArray, text: String) -> int:
	var count: int = 0
	for line: String in lines:
		if line.contains(text):
			count += 1
	return count


# Two upright faces over the walkway, the second `PAIR_GAP` in front of the first and half as wide,
# so its lower corners lie beside the first's lower edge without sharing it: as cards or as quads.
func _near_pair(builder: PlaceBuilder, as_cards: bool) -> void:
	for face: Array in [[PAIR_BASE, PAIR_HALF_WIDTH], [PAIR_BASE + Vector3(0, 0, PAIR_GAP), PAIR_HALF_WIDTH * 0.5]]:
		var base: Vector3 = face[0]
		var right: Vector3 = Vector3(float(face[1]), 0, 0)
		var up: Vector3 = Vector3(0, PAIR_HEIGHT, 0)
		if as_cards:
			builder.card(PlaceShaderTable.CUTOUT, base, right, up)
		else:
			builder.quad(SHADER, base - right, base + right, base + right + up, base - right + up, Vector3.BACK, false)


## A floor round a 2 m walkway top in two 1 m columns over a 2 m face in one, the walkway's middle
## vertex on the face's top edge moved `offset` m out from the face.
func _walkway_over_face(offset: float) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.quad(SHADER, Vector3(-2, 0, -2), Vector3(4, 0, -2), Vector3(4, 0, 0), Vector3(-2, 0, 0), Vector3.UP)
	builder.quad(SHADER, Vector3(-2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 3), Vector3(-2, 0, 3), Vector3.UP)
	builder.quad(SHADER, Vector3(2, 0, 0), Vector3(4, 0, 0), Vector3(4, 0, 3), Vector3(2, 0, 3), Vector3.UP)
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(2, 0, 0), Vector3(2, 1, 0), Vector3(0, 1, 0), Vector3.FORWARD)
	var middle: Vector3 = Vector3(1, 1, -offset)
	builder.quad(SHADER, Vector3(0, 1, 0), middle, Vector3(1, 1, 3), Vector3(0, 1, 3), Vector3.UP)
	builder.quad(SHADER, middle, Vector3(2, 1, 0), Vector3(2, 1, 3), Vector3(1, 1, 3), Vector3.UP)
	return builder
