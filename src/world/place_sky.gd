## A place's sky as the game reads it (place pipeline story 037, lead ruling 10): the painted sky
## and the horizon's softness, read once from the scene the manifest's `sky_path` names. The bake
## saves that scene as one mesh named `Sky` on the plain sky shader (`tools/place/kit/sky.gd`); the
## game does not draw that mesh. The far picture already holds a dome on the same shader, so the
## loader hands this pair to the ledger, `PlaceRenderView.sky_texture()` and `sky_horizon_soft()`
## answer it, and the render bridge gives it to the far picture's dome: one dome, not two.
##
## Example:
## [codeblock]
## var sky: PlaceSky = PlaceSky.read(files.take(manifest.sky_path) as PackedScene)
## if sky != null:
##     ledger.set_sky(sky)
## [/codeblock]
class_name PlaceSky
extends RefCounted

## The dome's node name and the sky shader's two inputs (copies of `PlaceKitSky`'s: src does not
## name tools; `place_sky_in_game_test.gd` holds them equal).
const NODE_NAME: StringName = &"Sky"
const TEXTURE_PARAMETER: StringName = &"sky_tex"
const SOFT_PARAMETER: StringName = &"horizon_soft"

## The painted sky: left to right once round the compass, top row the zenith.
var texture: Texture2D = null
## The height above the horizon by which the far haze tone has let go of the sky.
var horizon_soft: float = 0.0


## Reads the sky from `scene`: its root must be a `MeshInstance3D` whose `material_override` is a
## `ShaderMaterial` holding a `sky_tex` picture and a `horizon_soft` above 0. Null for anything
## else (the loader fails the load with `sys.loading.wrong_type`). Instances the scene and frees
## the instance before it answers: nothing is added to any tree. Allocates (a load step).
static func read(scene: PackedScene) -> PlaceSky:
	if scene == null or not scene.can_instantiate():
		return null
	var node: Node = scene.instantiate()
	if node == null:
		return null
	var found: PlaceSky = _of(node as MeshInstance3D)
	node.free()
	return found


static func _of(dome: MeshInstance3D) -> PlaceSky:
	if dome == null:
		return null
	var material: ShaderMaterial = dome.material_override as ShaderMaterial
	if material == null:
		return null
	var picture: Texture2D = material.get_shader_parameter(TEXTURE_PARAMETER) as Texture2D
	var soft: Variant = material.get_shader_parameter(SOFT_PARAMETER)
	if picture == null or not (soft is float) or float(soft) <= 0.0:
		return null
	var sky: PlaceSky = PlaceSky.new()
	sky.texture = picture
	sky.horizon_soft = float(soft)
	return sky
