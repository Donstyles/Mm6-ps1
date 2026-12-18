## The sky of a place with a haze preset (place pipeline story 037, lead ruling 3): one dome on the
## plain sky shader `spatial_env_sky`, its `sky_tex` the preset's painted sky and its `horizon_soft`
## the preset's. The shader reads only the direction from the eye, so the dome may stand anywhere
## about the eye: it is a ball about the middle of the place's bounds, reaching `sky_dome_margin`
## past their far corner, so every eye in the place is inside it. It is unshaded (nothing lights it
## or falls on it), casts no shadow, has no collision, no visibility range and no room: it is not in
## a cell, so no culling of cells hides it. It is saved once a place as `sky.scn` beside the cells,
## and the manifest's `sky_path` names it.
##
## **In the game** the far picture already holds a dome on the same shader (`FarPicture`, ADR-0020
## Decision 4): the place's loader loads `sky_path` once, hands this dome's `sky_tex` and
## `horizon_soft` to that dome, and gives this mesh `FarPicture.world_sky_material()`, whose
## `vertex()` stands it just inside the camera's far whatever its size. A viewer with no far
## picture (the shot rigs) draws this scene as it is: its camera's far must reach the dome.
##
## Example:
## [codeblock]
## var sky: MeshInstance3D = PlaceKitSky.build(preset, bounds, knobs.sky_dome_margin, problems)
## [/codeblock]
class_name PlaceKitSky
extends RefCounted

## The plain sky shader.
const SHADER: String = "res://src/render/shaders/spatial_env_sky.gdshader"
## The dome's node name, and the scene's file name beside the cells.
const NODE_NAME: StringName = &"Sky"
const FILE_NAME: String = "sky.scn"
## The shader's two inputs.
const TEXTURE_PARAMETER: StringName = &"sky_tex"
const SOFT_PARAMETER: StringName = &"horizon_soft"
## The ball's rings and segments (as the far picture's dome).
const RINGS: int = 16
const SEGMENTS: int = 32


## Returns a ball of `radius` m whose faces are wound toward the eye inside it (the sky shader
## culls back faces): positions and indices only.
static func dome_mesh(radius: float) -> ArrayMesh:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = radius
	sphere.height = 2.0 * radius
	sphere.radial_segments = SEGMENTS
	sphere.rings = RINGS
	var source: Array = sphere.get_mesh_arrays()
	var indices: PackedInt32Array = (source[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
	for i: int in range(0, indices.size() - 2, 3):
		var second: int = indices[i + 1]
		indices[i + 1] = indices[i + 2]
		indices[i + 2] = second
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = source[Mesh.ARRAY_VERTEX]
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Returns the dome's radius about the middle of `bounds`: to their far corner and `margin` m on.
static func radius_of(bounds: AABB, margin: float) -> float:
	return 0.5 * bounds.size.length() + margin


## Builds the sky of `preset` about `bounds` (the place's cells' bounds together). A missing sky
## picture or shader appends a line to `problems` and answers null.
static func build(preset: PlaceHazePresets.Preset, bounds: AABB, margin: float, problems: PackedStringArray) -> MeshInstance3D:
	var texture: Texture2D = null
	if ResourceLoader.exists(preset.sky_texture_path(), "Texture2D"):
		texture = ResourceLoader.load(preset.sky_texture_path(), "Texture2D") as Texture2D
	if texture == null:
		problems.append("sky: haze preset '%s' has no sky picture at %s" % [preset.name, preset.sky_texture_path()])
		return null
	var shader: Shader = ResourceLoader.load(SHADER) as Shader
	if shader == null:
		problems.append("sky: no shader at %s" % SHADER)
		return null
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter(TEXTURE_PARAMETER, texture)
	material.set_shader_parameter(SOFT_PARAMETER, preset.horizon_soft)
	var sky: MeshInstance3D = MeshInstance3D.new()
	sky.name = NODE_NAME
	sky.mesh = dome_mesh(radius_of(bounds, margin))
	sky.material_override = material
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	sky.position = bounds.get_center()
	return sky


## Returns `cells`' bounds together; an empty box when there is no cell.
static func bounds_of(cells: Array[PlaceCell]) -> AABB:
	var out: AABB = AABB()
	var first: bool = true
	for cell: PlaceCell in cells:
		if cell == null:
			continue
		out = cell.bounds if first else out.merge(cell.bounds)
		first = false
	return out


## Builds `preset`'s sky about `manifest`'s cells, saves it at `<out_dir>/sky.scn` and names it in
## `manifest.sky_path`. Returns one line a fault; `notes` takes the report's line for the sky.
static func save(preset: PlaceHazePresets.Preset, manifest: PlaceManifest, margin: float, out_dir: String,
		notes: PackedStringArray) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var bounds: AABB = bounds_of(manifest.cells)
	var sky: MeshInstance3D = build(preset, bounds, margin, problems)
	if sky == null:
		return problems
	var scene: PackedScene = PackedScene.new()
	var packed: Error = scene.pack(sky)
	sky.free()
	var path: String = out_dir.path_join(FILE_NAME)
	var saved: Error = ResourceSaver.save(scene, path) if packed == OK else packed
	if saved != OK:
		problems.append("cannot write %s: %s" % [path, error_string(saved)])
		return problems
	manifest.sky_path = path
	notes.append("sky: %s, horizon_soft %s; a dome of radius %.1f m about %s; %s" % [preset.sky_texture,
			preset.horizon_soft, radius_of(bounds, margin), bounds.get_center(), FILE_NAME])
	return problems
