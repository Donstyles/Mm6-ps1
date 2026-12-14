## Period rendering story 007 (ADR-0017 Decision 6 and Validation 15, the camera parts; ADR-0002 Key
## Interfaces `party_view_node` and `present`; ADR-0004 Decision 2): `setup` makes a `Node3D` named
## `PartyView` with one child `Camera3D`, set before the tree (perspective, `KEEP_HEIGHT`, `near` and
## `far` from `ViewKnobs`, doppler off, the cull mask of the room layers 2 to 19 plus held-back
## layer 1, current) and adds it nowhere; each `present` writes, last, the camera's `transform` from
## the shown pose and its `fov` from `fov_deg()` when above 0. The rig's `WorldViewport` (960 by 540
## at the rig's 1920 by 1080 window) is put in the tree and `PartyView` added to it, as World
## structure adds it under `PlaceRoot` at Boot stage 10 (e).
extends "res://tests/support/test_case.gd"

## The view's start values (ADR-0017 Decision 9) and the picture of Validation 15.
const FOV_START: float = 60.0
const FOV_CHANGED: float = 75.0
const PICTURE: Vector2i = Vector2i(960, 540)
## Validation 15's mark: a point this far above the view line projects to the picture's top row.
const ABOVE_LINE_DEG: float = 30.0
## Layers 1 to 19 (bits 0 to 18): the room layers 2 to 19 and held-back layer 1 (story 007
## Implementation Notes; lead decision 8 open). Layer 20 is not drawn.
const CULL_LAYERS_1_TO_19: int = (1 << 19) - 1
## A projection is exact to well under a pixel; half a pixel is the tolerance.
const PX_TOLERANCE: float = 0.5
const POSE_TOLERANCE: float = 0.00001

var _rig: RenderRig
var _clocks: ClockView


func before_each() -> void:
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	_rig.view.pose.origin = Vector3(3.0, 1.6, -2.0)
	_rig.view.pose.yaw = 0.7
	_rig.view.pose.pitch = 0.2
	_rig.view.fov = FOV_START
	_rig.set_up()
	_clocks = ClockView.new()


func after_each() -> void:
	super()
	_rig.free_all()


# The rig's WorldViewport in the tree with the bridge's PartyView added to it.
func _in_viewport() -> Node3D:
	var party_view: Node3D = _rig.bridge.party_view_node()
	scene_root.add_child(_rig.viewport)
	_rig.viewport.add_child(party_view)
	return party_view


func _camera() -> Camera3D:
	return _rig.bridge.party_view_node().get_child(0) as Camera3D


func _assert_transform_near(actual: Transform3D, expected: Transform3D, message: String) -> void:
	for axis: int in 3:
		var diff: Vector3 = actual.basis[axis] - expected.basis[axis]
		assert_le(diff.length(), POSE_TOLERANCE, "%s: basis column %d %s vs %s"
				% [message, axis, actual.basis[axis], expected.basis[axis]])
	assert_le((actual.origin - expected.origin).length(), POSE_TOLERANCE, "%s: origin %s vs %s"
			% [message, actual.origin, expected.origin])


func test_setup_makes_party_view_with_one_camera_and_adds_it_nowhere() -> void:
	var party_view: Node3D = _rig.bridge.party_view_node()
	assert_not_null(party_view, "made in setup")
	assert_eq(party_view.name, &"PartyView")
	assert_null(party_view.get_parent(), "no add_child: World structure adds it at stage 10 (e)")
	assert_eq(party_view.get_child_count(), 1, "one child")
	assert_true(party_view.get_child(0) is Camera3D, "the child is the camera")
	assert_eq(_rig.bridge.party_view_node(), party_view, "the same node on every call")


func test_the_camera_is_set_before_the_tree_as_decision_6_says() -> void:
	var camera: Camera3D = _camera()
	assert_eq(camera.projection, Camera3D.PROJECTION_PERSPECTIVE, "perspective only")
	assert_eq(camera.keep_aspect, Camera3D.KEEP_HEIGHT, "view_fov spans the height")
	# The camera keeps 32-bit floats, so 0.1 comes back as the nearest one.
	assert_almost_eq(camera.near, _rig.view_knobs.view_near, 0.000001, "near from view_near")
	assert_almost_eq(camera.far, _rig.view_knobs.view_far, 0.0001, "far from view_far")
	assert_eq(camera.doppler_tracking, Camera3D.DOPPLER_TRACKING_DISABLED, "doppler off")
	assert_eq(camera.cull_mask, CULL_LAYERS_1_TO_19, "layers 1 to 19, not 20")
	assert_true(camera.current, "current before the tree")


func test_after_present_the_camera_is_the_viewports_camera_with_its_settings() -> void:
	var party_view: Node3D = _in_viewport()
	_rig.bridge.present(_clocks)
	var camera: Camera3D = _camera()
	assert_eq(_rig.viewport.size, PICTURE, "the 960 by 540 picture")
	assert_eq(_rig.viewport.get_camera_3d(), camera, "the viewport's camera")
	assert_true(camera.current, "current")
	assert_eq(camera.projection, Camera3D.PROJECTION_PERSPECTIVE)
	assert_eq(camera.keep_aspect, Camera3D.KEEP_HEIGHT)
	assert_almost_eq(camera.near, 0.1, 0.000001, "near 0.1")
	assert_almost_eq(camera.far, 1000.0, 0.0001, "far 1000")
	assert_eq(camera.doppler_tracking, Camera3D.DOPPLER_TRACKING_DISABLED)
	assert_eq(party_view.transform, Transform3D.IDENTITY, "PartyView stays at identity")


func test_a_later_camera_does_not_take_the_viewport() -> void:
	_in_viewport()
	_rig.bridge.present(_clocks)
	var later: Camera3D = Camera3D.new()
	_rig.viewport.add_child(later)
	assert_eq(_rig.viewport.get_camera_3d(), _camera(), "still the party view's camera")


func test_present_writes_the_shown_pose_into_the_cameras_transform() -> void:
	var party_view: Node3D = _in_viewport()
	_rig.bridge.present(_clocks)
	var expected: Transform3D = Transform3D(Basis.from_euler(Vector3(0.2, 0.7, 0.0)), Vector3(3.0, 1.6, -2.0))
	_assert_transform_near(_camera().transform, expected, "first present")
	_rig.view.pose.origin = Vector3(-7.5, 3.1, 12.0)
	_rig.view.pose.yaw = 4.0
	_rig.view.pose.pitch = -0.6
	_rig.bridge.present(_clocks)
	_assert_transform_near(_camera().transform, _rig.view.pose.to_transform(), "the next present")
	assert_eq(party_view.transform, Transform3D.IDENTITY, "PartyView stays at identity")


func test_present_writes_the_pose_with_the_camera_outside_the_tree() -> void:
	_rig.bridge.present(_clocks)
	_assert_transform_near(_camera().transform, _rig.view.pose.to_transform(), "no tree needed")


func test_a_point_30_degrees_above_the_view_line_projects_to_the_pictures_top_row() -> void:
	_in_viewport()
	_rig.bridge.present(_clocks)
	var pose: ViewPose = _rig.view.pose
	var above: Vector3 = Basis.from_euler(Vector3(pose.pitch + deg_to_rad(ABOVE_LINE_DEG), pose.yaw, 0.0)) \
			* Vector3.FORWARD
	var at: Vector2 = _camera().unproject_position(pose.origin + above * 10.0)
	assert_almost_eq(at.y, 0.0, PX_TOLERANCE, "picture y")
	assert_almost_eq(at.x, PICTURE.x * 0.5, PX_TOLERANCE, "picture x: straight above the centre")
	var ahead: Vector2 = _camera().unproject_position(pose.origin + pose.forward() * 10.0)
	assert_almost_eq(ahead.y, PICTURE.y * 0.5, PX_TOLERANCE, "the view line is the picture's middle")


func test_present_writes_fov_from_the_view() -> void:
	_in_viewport()
	_rig.bridge.present(_clocks)
	assert_eq(_camera().fov, FOV_START, "fov 60")


func test_a_changed_fov_shows_from_the_next_present() -> void:
	_in_viewport()
	_rig.bridge.present(_clocks)
	_rig.view.fov = FOV_CHANGED
	assert_eq(_camera().fov, FOV_START, "nothing before present")
	_rig.bridge.present(_clocks)
	assert_eq(_camera().fov, FOV_CHANGED, "75 from the next present")


func test_a_view_with_no_fov_leaves_the_cameras_fov_and_the_bridge_logs_nothing() -> void:
	_in_viewport()
	_rig.bridge.present(_clocks)
	var entries_before: int = _rig.sink.entries.size()
	_rig.view.fov = -1.0
	_rig.bridge.present(_clocks)
	_rig.bridge.present(_clocks)
	assert_eq(_camera().fov, FOV_START, "fov unchanged")
	assert_eq(_rig.sink.entries.size(), entries_before, "the bridge logs nothing")


func test_before_any_fov_the_cameras_fov_is_never_written() -> void:
	var fresh: RenderRig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	fresh.view.fov = -1.0
	fresh.set_up()
	var camera: Camera3D = fresh.bridge.party_view_node().get_child(0) as Camera3D
	var engine_default: float = camera.fov
	fresh.bridge.present(_clocks)
	assert_eq(camera.fov, engine_default, "left as made")
	assert_eq(fresh.sink.entries.size(), 0, "nothing logged")
	fresh.free_all()


func test_the_far_camera_is_written_from_the_same_pose_and_fov_in_the_same_present() -> void:
	_in_viewport()
	_rig.view.fov = FOV_CHANGED
	_rig.bridge.present(_clocks)
	var far_camera: Camera3D = _rig.bridge.far_camera()
	_assert_transform_near(far_camera.transform, _camera().global_transform, "far camera pose")
	assert_eq(far_camera.fov, FOV_CHANGED, "far camera fov")


func test_teardown_frees_a_party_view_never_added_to_the_tree() -> void:
	var fresh: RenderRig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	fresh.set_up()
	var held: WeakRef = weakref(fresh.bridge.party_view_node())
	var camera_held: WeakRef = weakref(fresh.bridge.party_view_node().get_child(0))
	fresh.bridge.teardown()
	assert_null(held.get_ref(), "PartyView freed")
	assert_null(camera_held.get_ref(), "its camera freed")
	assert_null(fresh.bridge.party_view_node(), "let go")
	fresh.free_all()


func test_teardown_leaves_a_party_view_in_the_tree_to_its_parent() -> void:
	var party_view: Node3D = _in_viewport()
	_rig.bridge.teardown()
	assert_true(is_instance_valid(party_view), "the tree frees it with its parent")
	assert_eq(party_view.get_parent(), _rig.viewport)
	assert_null(_rig.bridge.party_view_node(), "let go")


func test_before_setup_there_is_no_party_view() -> void:
	var bridge: RenderBridge = RenderBridge.new(RecordingShaderGlobalWriter.new())
	assert_null(bridge.party_view_node())
	bridge.free()
