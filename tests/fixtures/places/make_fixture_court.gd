## Writes `tests/fixtures/places/fixture_court/layout.tscn`, the layout fixture of place pipeline
## story 004 (with story 008's sun knobs), through the engine's own saver. Run once from the
## project folder; the output is committed and the tests only read it:
## `godot --headless --path . -s res://tests/fixtures/places/make_fixture_court.gd`
extends SceneTree

const OUT: String = "res://tests/fixtures/places/fixture_court/layout.tscn"


func _initialize() -> void:
	var root: PlaceLayoutRoot = PlaceLayoutRoot.new()
	root.name = &"layout"
	root.place_name = &"fixture_court"
	root.place_seed = 11
	root.knobs = [_knob(&"wall_height", 4.0, 2.0, 8.0), _knob(&"ruin", 0.25, 0.0, 1.0),
			_knob(&"sun_yaw", 270.0, 0.0, 360.0), _knob(&"sun_pitch", 30.0, 5.0, 90.0)] as Array[PlaceKnob]

	var gate: PlaceMark = PlaceMark.make(&"gate_foot", PlaceMark.Role.ANCHOR)
	gate.transform = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(10, 0, 4))
	gate.editor_description = "Keep the foot clear of the road."
	_add(root, root, gate)

	var lift: PlaceMark = PlaceMark.make(&"east_lift", PlaceMark.Role.ANCHOR)
	lift.id = "fixture_court/lift/east"
	lift.kind = &"lift"
	lift.position = Vector3(30, 2, 0)
	_add(root, root, lift)

	var shrines: Node3D = Node3D.new()
	shrines.name = &"shrines"
	shrines.position = Vector3(100, 0, 0)
	_add(root, root, shrines)
	var well: PlaceMark = PlaceMark.make(&"old_well", PlaceMark.Role.PLACEMENT)
	well.id = "fixture_court/shrine/old_well"
	well.kind = &"shrine"
	well.settings = {"blessing": "sight", "uses": 3}
	well.position = Vector3(1, 0, 2)
	_add(root, shrines, well)

	var arrival: PlaceMark = PlaceMark.make(&"arrival", PlaceMark.Role.PLACEMENT)
	arrival.id = "fixture_court/arrival/main"
	arrival.kind = &"arrival"
	_add(root, root, arrival)

	var note: PlaceMark = PlaceMark.make(&"bird_here", PlaceMark.Role.NOTE)
	note.note = "Something should fly over the wall here."
	note.position = Vector3(5, 6, 7)
	_add(root, root, note)

	var road: PlaceLine = PlaceLine.new()
	road.name = &"road"
	road.position = Vector3(0, 0, 10)
	road.curve = Curve3D.new()
	for point: Vector3 in [Vector3(0, 0, 0), Vector3(10, 0, 0), Vector3(20, 1, 5)]:
		road.curve.add_point(point)
	_add(root, root, road)

	var pack: PackedScene = PackedScene.new()
	var packed: Error = pack.pack(root)
	root.free()
	var saved: Error = ResourceSaver.save(pack, OUT)
	quit(0 if packed == OK and saved == OK else 1)


func _knob(knob_name: StringName, value: float, low: float, high: float) -> PlaceKnob:
	var knob: PlaceKnob = PlaceKnob.new()
	knob.name = knob_name
	knob.value = value
	knob.min_value = low
	knob.max_value = high
	return knob


func _add(root: Node, parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = root
