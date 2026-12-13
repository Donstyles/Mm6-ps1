## The far picture (ADR-0020 Decision 4; ADR-0002 amendment 2026-12-14 third; period-rendering story
## 033): a second `SubViewport`, a child of `WorldViewport` so the engine draws it first, the same
## size, with its own `World3D` holding only the sky dome (the plain sky shader) and the FAR-layer
## far forms under `forms_root()`, and no light. Its camera is made, written and cleared by
## `RenderBridge` (story 034); this class holds the viewport, the dome that follows that camera, the
## clear colour and the update switch. The world picture's sky mesh draws `texture()` at `SCREEN_UV`
## through `world_sky_material()`. Made by the bridge's `setup`; not for any other caller to make.
## Main thread only.
##
## Example:
## [codeblock]
## var far: FarPicture = bridge.far_picture()
## far.forms_root().add_child(far_form_mesh)          # the loader places a far form
## sky_mesh.material_override = far.world_sky_material()
## [/codeblock]
class_name FarPicture
extends RefCounted

## Node names in the far world.
const VIEWPORT_NAME: StringName = &"FarViewport"
const SKY_NAME: StringName = &"FarSky"
const FORMS_NAME: StringName = &"FarForms"
## The sky dome stands this share of the far camera's `far` out: inside the depth range, and past
## every far form (the bake's `far` is 110 percent of the farthest form), so the dome is the
## picture's back and no form is hidden by it.
const SKY_RADIUS_SHARE: float = 0.99
const _SKY_SHADER: String = "res://src/render/shaders/spatial_env_sky.gdshader"
const _WORLD_SKY_SHADER: String = "res://src/render/shaders/spatial_env_sky_far.gdshader"
const _FAR_FORM_SHADER: String = "res://src/render/shaders/spatial_env_far.gdshader"
const _HAZE_END: StringName = &"haze_end"
const _SKY_DISTANCE: StringName = &"sky_distance"
const _DOME_RINGS: int = 16
const _DOME_SEGMENTS: int = 32

var _viewport: SubViewport = null
var _forms: Node3D = null
var _sky: MeshInstance3D = null
var _sky_material: ShaderMaterial = null
var _world_sky_material: ShaderMaterial = null
var _far_form_material: ShaderMaterial = null
var _env: Environment = null
var _updating: bool = true


## A unit-radius sky dome whose faces are wound toward the eye inside it (the plain sky shader
## culls back faces). Made once per far picture.
##
## Example:
## [codeblock]
## mesh_instance.mesh = FarPicture.dome_mesh()
## [/codeblock]
static func dome_mesh() -> ArrayMesh:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = _DOME_SEGMENTS
	sphere.rings = _DOME_RINGS
	var arrays: Array = sphere.get_mesh_arrays()
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var flipped: PackedInt32Array = indices.duplicate()
	for i: int in range(0, flipped.size() - 2, 3):
		var second: int = flipped[i + 1]
		flipped[i + 1] = flipped[i + 2]
		flipped[i + 2] = second
	arrays[Mesh.ARRAY_INDEX] = flipped
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Makes the viewport under `world_viewport` (the same size, its own `World3D`, `msaa` samples as
## the world's, no other anti-aliasing, drawn every frame), the forms root and the sky dome.
## Called once by `RenderBridge.setup`.
func build(world_viewport: SubViewport, msaa: int) -> void:
	_viewport = SubViewport.new()
	_viewport.name = VIEWPORT_NAME
	_viewport.own_world_3d = true
	_viewport.size = world_viewport.size
	_viewport.msaa_3d = WorldDisplay.msaa_mode(msaa)
	_viewport.msaa_2d = Viewport.MSAA_DISABLED
	_viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_viewport.use_taa = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.gui_disable_input = true
	_forms = Node3D.new()
	_forms.name = FORMS_NAME
	_viewport.add_child(_forms)
	_sky_material = ShaderMaterial.new()
	_sky_material.shader = load(_SKY_SHADER) as Shader
	_sky = MeshInstance3D.new()
	_sky.name = SKY_NAME
	_sky.mesh = dome_mesh()
	_sky.material_override = _sky_material
	_sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_viewport.add_child(_sky)
	_world_sky_material = ShaderMaterial.new()
	_world_sky_material.shader = load(_WORLD_SKY_SHADER) as Shader
	_world_sky_material.set_shader_parameter(&"far_picture", _viewport.get_texture())
	_far_form_material = ShaderMaterial.new()
	_far_form_material.shader = load(_FAR_FORM_SHADER) as Shader
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	world_viewport.add_child(_viewport)
	_updating = true


## The far `SubViewport`; null before `build` and after `teardown`.
func viewport() -> SubViewport:
	return _viewport


## The node the place loader adds each FAR-layer far form under (ADR-0020 Decision 4).
func forms_root() -> Node3D:
	return _forms


## The sky dome in the far world.
func sky() -> MeshInstance3D:
	return _sky


## The far picture's picture, for a material that draws it.
func texture() -> ViewportTexture:
	return _viewport.get_texture()


## The material the world picture's sky mesh uses: it shows `texture()` at `SCREEN_UV`.
func world_sky_material() -> ShaderMaterial:
	return _world_sky_material


## The one material every far form draws with, in either picture (story 035; ADR-0020 Decision 4,
## condition 4): the plain far shader, its colour the vertex colour sunk into the held place's air.
## The place loader gives it to each far form, world layer and far layer alike, so a form at one
## distance shows one value in both pictures.
##
## Example:
## [codeblock]
## far_form_mesh.material_override = bridge.far_picture().far_form_material()
## [/codeblock]
func far_form_material() -> ShaderMaterial:
	return _far_form_material


## Sets the far end of the reach in metres, where the far haze reaches `haze_most` (the bridge, in
## the `present` after `place_loaded`, from `HazeFormulas.far_haze_end`). A call that changes
## nothing writes nothing.
func set_haze_end(end: float) -> void:
	if _far_form_material != null and _far_form_material.get_shader_parameter(_HAZE_END) != end:
		_far_form_material.set_shader_parameter(_HAZE_END, end)


## Stands the world picture's sky mesh `distance` m from the eye along each view ray (story 035): the
## bridge hands 0.99 of the world camera's far, so every world surface stands in front of it. A call
## that changes nothing writes nothing.
func set_world_sky_distance(distance: float) -> void:
	if _world_sky_material != null and _world_sky_material.get_shader_parameter(_SKY_DISTANCE) != distance:
		_world_sky_material.set_shader_parameter(_SKY_DISTANCE, distance)


## The `Environment` the far camera clears with (a plain colour, no other effect).
func clear_environment() -> Environment:
	return _env


## Gives the far camera the clear `Environment`: it is the far picture's own air colour.
func attach_camera(camera: Camera3D) -> void:
	camera.environment = _env
	camera.current = true


## Sets the colour the far picture clears to: the place's far haze colour.
func set_clear_colour(colour: Color) -> void:
	_env.background_color = Color(colour.r, colour.g, colour.b, 1.0)


## Sets the sky the dome shows (a photographed sky, never compressed); null leaves the default.
func set_sky_texture(texture_2d: Texture2D) -> void:
	_sky_material.set_shader_parameter(&"sky_tex", texture_2d)


## Makes the far viewport the world viewport's size.
func fit(size_px: Vector2i) -> void:
	if _viewport != null and _viewport.size != size_px:
		_viewport.size = size_px


## Stands the dome on the far camera's eye, out to `SKY_RADIUS_SHARE` of its `far`.
func follow(eye: Vector3, camera_far: float) -> void:
	_sky.position = eye
	_sky.scale = Vector3.ONE * (camera_far * SKY_RADIUS_SHARE)


## True while the far viewport redraws each frame.
func is_updating() -> bool:
	return _updating


## Draws the far viewport each frame (`true`) or not at all (`false`, the whole pass saved). A call
## that changes nothing writes nothing.
func set_updating(on: bool) -> void:
	if _viewport == null or on == _updating:
		return
	_updating = on
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED


## Takes the viewport out of its parent and frees it with everything under it.
func teardown() -> void:
	if _viewport != null and is_instance_valid(_viewport):
		var parent: Node = _viewport.get_parent()
		if parent != null:
			parent.remove_child(_viewport)
		_viewport.free()
	_viewport = null
	_forms = null
	_sky = null
	_sky_material = null
	_world_sky_material = null
	_far_form_material = null
	_env = null
