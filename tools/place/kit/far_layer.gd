## The far layer (place pipeline story 038, lead rulings 2 and 3): `far_layer(name, profile,
## distance, height)` is one ridge or mountain silhouette, a single vertical strip standing
## `distance` metres from an eye point (the place's vista, or the middle of its cells) on an arc of
## `far_layer_arc_degrees` about a bearing, so it closes the horizon that way. Its top line is a
## seeded recipe named by `profile` (`ridge`, `peaks`, `mesa`, `broken`: the `profiles` rows of
## `place_far_forms_knobs.json`), drawn from the seed the builder gave the layer's name
## (`PlaceBuilder.seed_for`). It is `far_layer_columns` columns, two triangles each, held to
## `far_layer_triangles_max`.
##
## **How it is carried.** Never through the builder's triangles: it is in no cell, no room, no
## collision, no navigation, no light bake and no sun split. The layers of a place are saved once as
## `far.scn` beside the cells (as the sky is), one `MeshInstance3D` each with its own honest box, and
## `PlaceManifest.far_path` names the scene. Each draws on the plain far shader `spatial_env_far`,
## casts nothing, and carries one dark tone (`far_layer_tone`) in its vertex colour.
##
## **Paler with distance.** `spatial_env_far` sinks the tone into the place's air by true distance
## along the one curve, so the haze is never baked twice. The bake works the same sum at every
## corner from the eye point with the place's `HazeFigures` (`mean_luminance`, in 255ths) and fails
## when a layer is not paler than the nearer one by `layer_step`, naming both (`step_lines`).
##
## Example:
## [codeblock]
## builder.far_layer(&"east_1", &"ridge", 150.0, 44.0, {"from": eye, "toward": Vector3.RIGHT})
## [/codeblock]
class_name PlaceKitFarLayer
extends RefCounted

## The knobs file, the far shader, and the scene's name beside the cells.
const FILE: String = "res://tools/place/data/place_far_forms_knobs.json"
const SHADER: String = "res://src/render/shaders/spatial_env_far.gdshader"
const FILE_NAME: String = "far.scn"
const NODE_NAME: StringName = &"FarForms"
## The figures the knobs file must hold, and each profile row's.
const FIGURES: Array[String] = ["far_layer_triangles_max", "layer_step", "far_layer_columns", "far_layer_arc_degrees",
		"far_layer_foot_drop", "haze_end"]
const RECIPE: Array[String] = ["floor", "bumps", "octaves", "gain", "sharp", "plateau", "notches", "notch_depth", "notch_width"]
## The weights of a colour's luminance.
const LUMA: Vector3 = Vector3(0.2126, 0.7152, 0.0722)

## The layer's name, its profile, its distance from `from` and its greatest height over it, metres.
var layer_name: StringName = &""
var profile: StringName = &""
var distance: float = 0.0
var height: float = 0.0
## The eye point the layer is measured from, and the unit bearing its arc is about.
var from: Vector3 = Vector3.ZERO
var toward: Vector3 = Vector3.RIGHT
## Its corners, three a triangle, clockwise seen from `from`.
var corners: PackedVector3Array = PackedVector3Array()


## Reads the knobs file at `path`: its `knobs` and `profiles` in one dictionary (`profiles` under
## that key). A fault appends a line to `problems` and answers an empty dictionary.
static func read_knobs(path: String, problems: PackedStringArray) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary) or not ((parsed as Dictionary).get("knobs") is Dictionary) \
			or not ((parsed as Dictionary).get("profiles") is Dictionary):
		problems.append("far forms: %s is not a table of knobs and profiles" % path)
		return {}
	var out: Dictionary = ((parsed as Dictionary)["knobs"] as Dictionary).duplicate(true)
	var faults: int = problems.size()
	for key: String in FIGURES:
		if not (out.get(key) is float) or float(out[key]) <= 0.0:
			problems.append("far forms: knob '%s' is missing or not above 0 in %s" % [key, path])
	var tone: Variant = out.get("far_layer_tone")
	if not (tone is Array) or (tone as Array).size() != 3:
		problems.append("far forms: knob 'far_layer_tone' is not three numbers in %s" % path)
	var rows: Dictionary = (parsed as Dictionary)["profiles"]
	for row_name: String in rows:
		for key: String in RECIPE:
			if not (rows[row_name] is Dictionary) or not ((rows[row_name] as Dictionary).get(key) is float):
				problems.append("far forms: profile '%s' has no '%s' in %s" % [row_name, key, path])
	out["profiles"] = rows
	return out if problems.size() == faults else {}


## Returns the layer's tone from `knobs`.
static func tone_of(knobs: Dictionary) -> Color:
	var tone: Array = knobs["far_layer_tone"]
	return Color(float(tone[0]), float(tone[1]), float(tone[2]), 1.0)


## Returns the top line of profile recipe `row` over `columns` columns from `seed_value`:
## `columns + 1` shares of the layer's height, each from the row's `floor` to 1.
static func top_line(row: Dictionary, columns: int, seed_value: int) -> PackedFloat64Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var octaves: int = maxi(1, int(row["octaves"]))
	var lattices: Array[PackedFloat64Array] = []
	for k: int in octaves:
		var lattice: PackedFloat64Array = PackedFloat64Array()
		for i: int in ceili(float(row["bumps"]) * pow(2.0, k)) + 2:
			lattice.append(rng.randf())
		lattices.append(lattice)
	var notches: PackedFloat64Array = PackedFloat64Array()
	for i: int in int(row["notches"]):
		notches.append(rng.randf_range(0.1, 0.9))
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in columns + 1:
		var t: float = float(i) / float(columns)
		var value: float = 0.0
		var weight: float = 0.0
		for k: int in octaves:
			var at: float = t * float(row["bumps"]) * pow(2.0, k)
			var cell: int = floori(at)
			var gain: float = pow(float(row["gain"]), k)
			value += gain * lerpf(lattices[k][cell], lattices[k][cell + 1], smoothstep(0.0, 1.0, at - cell))
			weight += gain
		value = pow(clampf(value / weight, 0.0, 1.0), float(row["sharp"]))
		if float(row["plateau"]) > 0.0:
			value = minf(value / float(row["plateau"]), 1.0)
		for notch: float in notches:
			var near: float = 1.0 - clampf(absf(t - notch) / maxf(float(row["notch_width"]), 1e-6), 0.0, 1.0)
			value *= 1.0 - float(row["notch_depth"]) * near
		out.append(lerpf(float(row["floor"]), 1.0, value))
	return out


## Builds layer `name` of `profile`, `distance` m from `from` about bearing `toward`, rising at most
## `height` m over `from`, its top line from `seed_value`. A fault appends a line naming the layer
## to `problems` and answers null.
static func build(name: StringName, profile_name: StringName, distance_m: float, height_m: float, from_point: Vector3,
		bearing: Vector3, seed_value: int, knobs: Dictionary, problems: PackedStringArray) -> PlaceKitFarLayer:
	var rows: Dictionary = knobs.get("profiles", {})
	var flat: Vector3 = Vector3(bearing.x, 0.0, bearing.z)
	if not rows.has(String(profile_name)):
		problems.append("far layer '%s': profile '%s' is not one of %s" % [name, profile_name, rows.keys()])
		return null
	if distance_m <= 0.0 or height_m <= 0.0 or flat.length_squared() < 1e-8:
		problems.append("far layer '%s': a distance of %s m, a height of %s m and a bearing of %s do not make a layer"
				% [name, distance_m, height_m, bearing])
		return null
	var layer: PlaceKitFarLayer = PlaceKitFarLayer.new()
	layer.layer_name = name
	layer.profile = profile_name
	layer.distance = distance_m
	layer.height = height_m
	layer.from = from_point
	layer.toward = flat.normalized()
	var columns: int = int(knobs["far_layer_columns"])
	var tops: PackedFloat64Array = top_line(rows[String(profile_name)], columns, seed_value)
	var right: Vector3 = layer.toward.cross(Vector3.UP)
	var arc: float = deg_to_rad(float(knobs["far_layer_arc_degrees"]))
	var foot: float = from_point.y - float(knobs["far_layer_foot_drop"])
	var feet: PackedVector3Array = PackedVector3Array()
	var heads: PackedVector3Array = PackedVector3Array()
	for i: int in columns + 1:
		var angle: float = lerpf(-0.5 * arc, 0.5 * arc, float(i) / float(columns))
		var at: Vector3 = from_point + (layer.toward * cos(angle) + right * sin(angle)) * distance_m
		feet.append(Vector3(at.x, foot, at.z))
		heads.append(Vector3(at.x, from_point.y + height_m * tops[i], at.z))
	for i: int in columns:
		layer.corners.append_array(PackedVector3Array([feet[i], heads[i], heads[i + 1], feet[i], heads[i + 1], feet[i + 1]]))
	return layer


## Returns how many triangles the layer is.
func triangle_count() -> int:
	return corners.size() / 3


## Returns the colour `tone` shows `dist` m off in the air of `haze` whose even climb ends at `end`:
## the sum `spatial_env_far` works (`apply_haze`), in GDScript.
static func hazed(tone: Color, dist: float, haze: HazeFigures, end: float) -> Color:
	var share: float = HazeFormulas.haze_amount(dist, haze.reach, haze.curve, haze.most, end)
	var air: Color = haze.near_colour.lerp(haze.far_colour, smoothstep(haze.tone_span.x, haze.tone_span.y, dist))
	return tone.lerp(air, share)


## Returns the layer's mean haze luminance, in 255ths: `tone` sunk into `haze` at each corner's true
## distance from `from`.
func mean_luminance(tone: Color, haze: HazeFigures, end: float) -> float:
	var total: float = 0.0
	for corner: Vector3 in corners:
		var shown: Color = hazed(tone, corner.distance_to(from), haze, end)
		total += 255.0 * LUMA.dot(Vector3(shown.r, shown.g, shown.b))
	return total / maxi(corners.size(), 1)


## Returns one line a fault of `layers` under `haze`: a layer over `far_layer_triangles_max`, and
## each layer whose mean haze luminance does not exceed the next nearer layer's by `layer_step`,
## naming both.
static func step_lines(layers: Array[PlaceKitFarLayer], haze: HazeFigures, knobs: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var ordered: Array[PlaceKitFarLayer] = layers.duplicate()
	ordered.sort_custom(func(a: PlaceKitFarLayer, b: PlaceKitFarLayer) -> bool: return a.distance < b.distance)
	var tone: Color = tone_of(knobs)
	for i: int in ordered.size():
		var layer: PlaceKitFarLayer = ordered[i]
		if layer.triangle_count() > int(knobs["far_layer_triangles_max"]):
			out.append("far layer '%s': %d triangles is over far_layer_triangles_max %d" % [layer.layer_name,
					layer.triangle_count(), int(knobs["far_layer_triangles_max"])])
		if i == 0:
			continue
		var nearer: PlaceKitFarLayer = ordered[i - 1]
		var gap: float = layer.mean_luminance(tone, haze, float(knobs["haze_end"])) \
				- nearer.mean_luminance(tone, haze, float(knobs["haze_end"]))
		if gap < float(knobs["layer_step"]):
			out.append(("far layer '%s' (%.0f m) is %.2f in 255 paler than the nearer layer '%s' (%.0f m); layer_step asks"
					+ " for %.2f") % [layer.layer_name, layer.distance, gap, nearer.layer_name, nearer.distance,
					float(knobs["layer_step"])])
	return out


## Returns the layer's mesh: its corners with `tone` in the vertex colour, on `material`, casting
## nothing.
func mesh_instance(tone: Color, material: Material) -> MeshInstance3D:
	var colours: PackedColorArray = PackedColorArray()
	colours.resize(corners.size())
	colours.fill(tone)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colours
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = String(layer_name).validate_node_name()
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return node


## Builds the far layers the place script declared (`declared`, `PlaceBuilder.far_layers()`), holds
## them to `step_lines` under `manifest.haze` and to the sky's dome (radius by `margin`, which must
## reach past every corner), saves them at `<out_dir>/far.scn` and names it in `manifest.far_path`.
## Returns one line a fault; `notes` takes the report's lines. A place with none writes nothing.
static func save(declared: Array[Dictionary], manifest: PlaceManifest, margin: float, out_dir: String,
		notes: PackedStringArray, knobs_path: String = FILE) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if declared.is_empty():
		return problems
	var knobs: Dictionary = read_knobs(knobs_path, problems)
	if knobs.is_empty():
		return problems
	var bounds: AABB = PlaceKitSky.bounds_of(manifest.cells)
	var layers: Array[PlaceKitFarLayer] = []
	for row: Dictionary in declared:
		var from_point: Vector3 = row["from"] if bool(row["has_from"]) else bounds.get_center()
		var layer: PlaceKitFarLayer = build(row["name"], row["profile"], row["distance"], row["height"], from_point,
				row["toward"], row["seed"], knobs, problems)
		if layer != null:
			layers.append(layer)
	if manifest.haze == null:
		problems.append("far layers: the place has no haze figures to pale them by")
	if not problems.is_empty():
		return problems
	problems.append_array(step_lines(layers, manifest.haze, knobs))
	var radius: float = PlaceKitSky.radius_of(bounds, margin)
	var shader: Shader = ResourceLoader.load(SHADER) as Shader
	if shader == null:
		problems.append("far layers: no shader at %s" % SHADER)
		return problems
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	var root: Node3D = Node3D.new()
	root.name = NODE_NAME
	var tone: Color = tone_of(knobs)
	for layer: PlaceKitFarLayer in layers:
		var reach: float = 0.0
		for corner: Vector3 in layer.corners:
			reach = maxf(reach, corner.distance_to(bounds.get_center()))
		if manifest.sky_path != "" and reach >= radius:
			problems.append(("far layer '%s' reaches %.1f m from the middle of the place, past the sky's dome of %.1f m;"
					+ " raise sky_dome_margin") % [layer.layer_name, reach, radius])
		var node: MeshInstance3D = layer.mesh_instance(tone, material)
		root.add_child(node)
		node.owner = root
		notes.append("far layer '%s': %s, %.0f m, %d triangles, mean haze luminance %.2f in 255" % [layer.layer_name,
				layer.profile, layer.distance, layer.triangle_count(),
				layer.mean_luminance(tone, manifest.haze, float(knobs["haze_end"]))])
	if problems.is_empty():
		var scene: PackedScene = PackedScene.new()
		var packed: Error = scene.pack(root)
		var path: String = out_dir.path_join(FILE_NAME)
		var saved: Error = ResourceSaver.save(scene, path) if packed == OK else packed
		if saved != OK:
			problems.append("cannot write %s: %s" % [path, error_string(saved)])
		else:
			manifest.far_path = path
	root.free()
	return problems
