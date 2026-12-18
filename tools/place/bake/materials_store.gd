## The shared materials of one place's bake (ADR-0001 Decision 7; place pipeline story 011): one
## `ShaderMaterial` a shader and texture, made once, saved once in `<out>/materials/`, so every
## cell scene that draws with it names the same file and holds no material or texture of its own.
## A texture is a file of its own (its `resource_path`), named by the material and never copied
## into it; one with no file is refused when the store is saved.
##
## The shader is ADR-0002's production shader of that name in `src/render/shaders/`.
##
## Example: `mesh.surface_set_material(0, store.material(&"spatial_env_baked"))`, then
## `store.save(out_dir)` before the cell scenes are saved.
class_name PlaceMaterialsStore
extends RefCounted

## Where a production shader lives; `%s` is its name in `PlaceShaderTable`.
const SHADER_PATH: String = "res://src/render/shaders/%s.gdshader"
## The shader parameter a texture is set on (every grounded shader's `albedo_tex`).
const TEXTURE_PARAMETER: StringName = &"albedo_tex"
## The parameter a card's texture is set on: the cut-out and sprite shaders read `card_tex`.
const CARD_PARAMETER: StringName = &"card_tex"
## The shaders that read `CARD_PARAMETER`.
const CARD_SHADERS: Array[StringName] = [&"spatial_env_cutout", &"spatial_env_sprite"]
## The water shader, the parameter its tile is set on and its tile size's (`spatial_env_water.gdshader`).
const WATER_SHADER: StringName = &"spatial_env_water"
const WATER_PARAMETER: StringName = &"water_tex"
const WATER_METRES_PARAMETER: StringName = &"tile_metres"
## The fall shader (falling water and mist), the parameter its tile is set on, its tile size's and
## its scroll speed's (`spatial_env_fall.gdshader`; place pipeline story 030).
const FALL_SHADER: StringName = &"spatial_env_fall"
const FALL_PARAMETER: StringName = &"fall_tex"
const FALL_METRES_PARAMETER: StringName = &"tile_metres"
const FALL_SCROLL_PARAMETER: StringName = &"scroll_speed"
## The mist card's tile: a fall-shader material with it is mist (`RenderPriorities.MIST`), its
## texture running 0 to 1 over the card and never scrolled.
const MIST_TILE: String = "res://assets/art/world/tiles/mist.png"
## The blend shader's three tiles, in order, and its tile sizes (`spatial_env_blend.gdshader`).
const BLEND_PARAMETERS: Array[StringName] = [&"base_tex", &"over_tex", &"second_tex"]
const BLEND_METRES_PARAMETER: StringName = &"tile_metres"
## The blend shader's own `tile_metres`, kept for a tile a material does not set.
const BLEND_METRES: Vector3 = Vector3(3.0, 2.0, 3.0)
## The folder under a bake's output that holds the materials.
const FOLDER: String = "materials"

## Metres of water one repeat of a water material's tile covers (`PlaceBakeKnobs.water_tile_metres`;
## place pipeline story 027's fix, ruling 3); 0 leaves the shader's own. Set before the first
## water material is made.
var water_tile_metres: float = 0.0

## Metres one repeat of a fall material's tile covers, across and down the sheet, and the metres a
## second it scrolls down (`PlaceKitFallKnobs`; story 030 rulings 1 and 6); zero leaves the
## shader's own. Set before the first fall material is made.
var fall_tile_metres: Vector2 = Vector2.ZERO
var fall_scroll_speed: float = 0.0

var _materials: Dictionary[String, ShaderMaterial] = {}
var _textures: Dictionary[String, Texture2D] = {}
var _more: Dictionary[String, Array] = {}


## Returns the one material for `shader` and `texture` (null: none), making it the first time.
## A water material (`WATER_SHADER`) is drawn first of the blended surfaces
## (`RenderPriorities.WATER`, ADR-0002 Decision 10) and takes `water_tile_metres` (story 027's fix,
## rulings 3 and 4). A fall material (`FALL_SHADER`) is drawn after water (`RenderPriorities.FALL`)
## with `fall_tile_metres` and `fall_scroll_speed`; with `MIST_TILE` it is mist, drawn after falls
## (`RenderPriorities.MIST`), its tile once over the card and still (story 030).
func material(shader: StringName, texture: Texture2D = null) -> ShaderMaterial:
	var key: String = file_name(shader, texture)
	if _materials.has(key):
		return _materials[key]
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = load(SHADER_PATH % shader) as Shader
	if texture != null:
		made.set_shader_parameter(texture_parameter(shader), texture)
	if shader == WATER_SHADER:
		made.render_priority = RenderPriorities.WATER
		if water_tile_metres > 0.0:
			made.set_shader_parameter(WATER_METRES_PARAMETER, water_tile_metres)
	if shader == FALL_SHADER:
		var mist: bool = texture != null and texture.resource_path == MIST_TILE
		made.render_priority = RenderPriorities.MIST if mist else RenderPriorities.FALL
		if mist:
			made.set_shader_parameter(FALL_METRES_PARAMETER, Vector2.ONE)
		else:
			if fall_tile_metres.x > 0.0 and fall_tile_metres.y > 0.0:
				made.set_shader_parameter(FALL_METRES_PARAMETER, fall_tile_metres)
			if fall_scroll_speed > 0.0:
				made.set_shader_parameter(FALL_SCROLL_PARAMETER, fall_scroll_speed)
	_materials[key] = made
	_textures[key] = texture
	return made


## Returns the one material that draws `kinds` blended with `shader` (place pipeline story 029):
## the blend shader's `BLEND_PARAMETERS` set to `textures` in order (one to three, as `kinds`) and
## its `tile_metres` to `metres` (a missing tile's the shader's own default), made the first time.
## Its file is `<shader>__<kinds joined by "__">.tres`.
func blend_material(shader: StringName, kinds: PackedStringArray, textures: Array[Texture2D],
		metres: PackedFloat32Array) -> ShaderMaterial:
	var key: String = "%s__%s.tres" % [shader, "__".join(kinds)]
	if _materials.has(key):
		return _materials[key]
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = load(SHADER_PATH % shader) as Shader
	var sizes: Vector3 = BLEND_METRES
	for n: int in mini(textures.size(), BLEND_PARAMETERS.size()):
		made.set_shader_parameter(BLEND_PARAMETERS[n], textures[n])
		if n < metres.size():
			sizes[n] = metres[n]
	made.set_shader_parameter(BLEND_METRES_PARAMETER, sizes)
	_materials[key] = made
	_textures[key] = textures[0] if not textures.is_empty() else null
	_more[key] = textures.slice(1)
	return made


## Returns the parameter `shader` reads its texture from: `CARD_PARAMETER` for a card shader,
## `WATER_PARAMETER` for the water shader (story 027's fix: its tile was set on `albedo_tex`, which
## it does not have), else `TEXTURE_PARAMETER`. (Story 032 ruling 14: a leaf card's tile was set on `albedo_tex`, which the
## cut-out shader does not have, so every card drew its white default, whole and uncut.)
static func texture_parameter(shader: StringName) -> StringName:
	if shader == WATER_SHADER:
		return WATER_PARAMETER
	if shader == FALL_SHADER:
		return FALL_PARAMETER
	return CARD_PARAMETER if CARD_SHADERS.has(shader) else TEXTURE_PARAMETER


## Returns how many materials the store holds.
func count() -> int:
	return _materials.size()


## Returns the materials' file names, in the order they were made.
func file_names() -> PackedStringArray:
	return PackedStringArray(_materials.keys())


## Returns the file name of the material for `shader` and `texture`: `<shader>.tres`, or
## `<shader>__<texture file>_<8 hex of its path>.tres`, so two textures of one name in two folders
## never share a file.
static func file_name(shader: StringName, texture: Texture2D = null) -> String:
	if texture == null:
		return "%s.tres" % shader
	var path: String = texture.resource_path
	return "%s__%s_%s.tres" % [shader, path.get_file().get_basename(), path.md5_text().left(8)]


## Saves every material into `<out_dir>/materials/`, each material taking over its file's path, so
## a scene saved afterwards names the file. Returns one line a fault: a texture with no file of its
## own (it would be held inside the material), a folder or file that cannot be written.
func save(out_dir: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for key: String in _materials:
		var held: Array = [_textures[key]] + _more.get(key, [])
		for texture: Texture2D in held:
			if texture != null and (texture.resource_path.is_empty() or texture.resource_path.contains("::")):
				out.append("material %s: its texture has no file of its own, so it would be held inside the material" % key)
	if not out.is_empty() or _materials.is_empty():
		return out
	var folder: String = out_dir + "/" + FOLDER
	var made: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if made != OK and made != ERR_ALREADY_EXISTS:
		out.append("cannot make %s: %s" % [folder, error_string(made)])
		return out
	for key: String in _materials:
		var path: String = folder + "/" + key
		# `FLAG_CHANGE_PATH` left the path empty for a `user://` file on 4.7.2 (probed, story 011);
		# `take_over_path` sets it, so a scene saved afterwards names the file.
		var saved: Error = ResourceSaver.save(_materials[key], path)
		if saved != OK:
			out.append("cannot write %s: %s" % [path, error_string(saved)])
			continue
		_materials[key].take_over_path(path)
	return out
