## The far picture (ADR-0020 Decision 4; ADR-0002 amendment 2026-12-14 third; period-rendering story
## 033): a second `SubViewport`, a child of `WorldViewport` so the engine draws it first, the same
## size, with its own `World3D` holding only the sky dome (the plain sky shader) and the FAR-layer
## far forms under `forms_root()`, and no light. Its camera is made, written and cleared by
## `RenderBridge` (story 034); this class holds the viewport, the dome that follows that camera, the
## clear colour and the update switch. The world picture's sky mesh draws `texture()` at `SCREEN_UV`
## through `world_sky_material()`: `show_world_sky` makes that mesh (`WorldSky`, under
## `WorldViewport`) for a place with a sky (place pipeline story 037), and frees it for one without,
## where the camera's clear colour shows as before. Made by the bridge's `setup`; not for any other caller to make.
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
## The world picture's sky mesh, a child of `WorldViewport` while a place with a sky is held.
const WORLD_SKY_NAME: StringName = &"WorldSky"
## The held place's far layers, a child of `forms_root()` while a place with a far scene is held
## (place pipeline story 038); the name the bake gives the scene's root.
const LAYERS_NAME: StringName = &"FarForms"
## The world sky mesh's own radius about the eye, in metres. Its shader stands every point at
## `sky_distance` along its view ray, so this only keeps the mesh's box about the eye.
const WORLD_SKY_RADIUS: float = 50.0
## The sky dome stands this share of the far camera's `far` out: inside the depth range, and past
## every far form (the bake's `far` is 110 percent of the farthest form), so the dome is the
## picture's back and no form is hidden by it.
const SKY_RADIUS_SHARE: float = 0.99
const _SKY_SHADER: String = "res://src/render/shaders/spatial_env_sky.gdshader"
const _WORLD_SKY_SHADER: String = "res://src/render/shaders/spatial_env_sky_far.gdshader"
const _FAR_FORM_SHADER: String = "res://src/render/shaders/spatial_env_far.gdshader"
const _SKY_DISTANCE: StringName = &"sky_distance"
const _SKY_TEX: StringName = &"sky_tex"
const _HORIZON_SOFT: StringName = &"horizon_soft"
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
var _world_viewport: SubViewport = null
var _world_sky: MeshInstance3D = null
var _layers: Node3D = null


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
	_world_viewport = world_viewport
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
	_sky_material.set_shader_parameter(_SKY_TEX, texture_2d)


## Sets the dome's `horizon_soft`, the height above the horizon (the sine of the elevation) by
## which the far haze tone has let go of the sky; 0 or less leaves the shader's own default.
##
## Example:
## [codeblock]
## far.set_sky_texture(view.sky_texture())
## far.set_horizon_soft(view.sky_horizon_soft())
## [/codeblock]
func set_horizon_soft(soft: float) -> void:
	if soft > 0.0:
		_sky_material.set_shader_parameter(_HORIZON_SOFT, soft)
	else:
		_sky_material.set_shader_parameter(_HORIZON_SOFT, null)


## The held place's far layers under `forms_root()`; null while none stand.
func layers() -> Node3D:
	return _layers


## Stands the far layers of `scene` (a place's `far.scn`: a `FarForms` node of plain meshes at
## their true places) under `forms_root()`, each mesh on `far_form_material()` so every far form
## sinks into the one air, in place of the layers that stood before; null takes them away. The far
## picture reaches the screen only where the world picture's sky mesh shows it, so the layers are
## seen behind everything the place itself draws. Made and freed, never shown and hidden. Allocates:
## called in the frame a place is loaded or left.
func show_layers(scene: PackedScene) -> void:
	if _layers != null and is_instance_valid(_layers):
		_forms.remove_child(_layers)
		_layers.free()
	_layers = null
	if scene == null or _forms == null:
		return
	_layers = scene.instantiate() as Node3D
	if _layers == null:
		return
	_layers.name = LAYERS_NAME
	for child: Node in _layers.get_children():
		var mesh: MeshInstance3D = child as MeshInstance3D
		if mesh != null:
			mesh.material_override = _far_form_material
	_forms.add_child(_layers)


## The world picture's sky mesh; null while none is shown.
func world_sky() -> MeshInstance3D:
	return _world_sky


## True while the world picture draws the far picture behind everything.
func is_world_sky_shown() -> bool:
	return _world_sky != null


## Shows (`true`) or takes away the world picture's sky mesh: the dome's own mesh on
## `world_sky_material()`, a child of `WorldViewport`, casting nothing, standing on the eye
## (`follow`). It is how the far picture, and so the dome's sky, reaches the screen. Made and added
## at `true`, taken out of the tree and freed at `false` (it is in the tree or it does not exist:
## nothing here sets a mesh's `visible`, which is `PieceCuller`'s alone); a place with no sky never
## makes it, so its picture is the camera's clear colour as before. A call that changes nothing
## writes nothing.
func show_world_sky(on: bool) -> void:
	if on == (_world_sky != null):
		return
	if not on:
		_free_world_sky()
		return
	if _world_viewport == null or not is_instance_valid(_world_viewport):
		return
	_world_sky = MeshInstance3D.new()
	_world_sky.name = WORLD_SKY_NAME
	_world_sky.mesh = _sky.mesh
	_world_sky.material_override = _world_sky_material
	_world_sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world_sky.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_world_sky.scale = Vector3.ONE * WORLD_SKY_RADIUS
	_world_sky.position = _sky.position
	_world_viewport.add_child(_world_sky)


func _free_world_sky() -> void:
	if _world_sky != null and is_instance_valid(_world_sky):
		var parent: Node = _world_sky.get_parent()
		if parent != null:
			parent.remove_child(_world_sky)
		_world_sky.free()
	_world_sky = null


## Makes the far viewport the world viewport's size.
func fit(size_px: Vector2i) -> void:
	if _viewport != null and _viewport.size != size_px:
		_viewport.size = size_px


## Stands the dome on the far camera's eye, out to `SKY_RADIUS_SHARE` of its `far`, and the world
## picture's sky mesh, when made, on the same eye (the two cameras share one pose).
func follow(eye: Vector3, camera_far: float) -> void:
	_sky.position = eye
	_sky.scale = Vector3.ONE * (camera_far * SKY_RADIUS_SHARE)
	if _world_sky != null:
		_world_sky.position = eye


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
	_free_world_sky()
	_world_viewport = null
	_viewport = null
	_forms = null
	_layers = null
	_sky = null
	_sky_material = null
	_world_sky_material = null
	_far_form_material = null
	_env = null
