## Place pipeline story 087 ruling 38: the bake's open-edge check names a crack, a drawn edge used
## by one triangle that another drawn face's vertex lies beside without sharing, and leaves alone
## the edges on the place's outer bound and a T-junction the weld closes.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## How far the walkway's middle vertex stands off the face's top edge: the gate court's crack.
const CRACK_OFFSET: float = 0.0043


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
