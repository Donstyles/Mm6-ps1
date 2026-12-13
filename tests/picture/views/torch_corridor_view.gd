## Picture-test view `torch_corridor` (period rendering story 017; story 013's ruling 5): the
## stand-in corridor lit only by the party's torch, an `OmniLight3D` the real `LightPool` makes,
## drawn through the shared `light()` of `env_ground_light.gdshaderinc`. Since story 015 the place has
## its sun (a `DirectionalLight3D` with its shadow on, set by hand) and the corridor a baked shade
## (`SHADE_BAKE`, enclosed ground: `s` 0), so the far end falls to the place's shadow tone and never
## to black. No haze. Its kept picture is `tests/picture/kept/torch_corridor.png`.
extends "res://tests/fixtures/render/stand_in_corridor.gd"

## Story 027's mark: the torch is a dynamic light, so the other renderer draws this view and does not
## compare it (ADR-0002 Decision 3 and Validation 2).
const HAS_DYNAMIC_LIGHT: bool = true
const LIT_SHADER: String = "res://tests/fixtures/render/spatial_test_ground_light_vertex.gdshader"
## room_light_reach_max is null in the shipped data; the view sets one through the test factory.
const REACH_MAX: float = 12.0
const TORCH_AT: Vector3 = Vector3(0.0, 1.3, -1.0)
const TORCH_STRENGTH: float = 1.5
const TORCH_REACH: float = 8.0
const TORCH_COLOUR: Color = Color(1.0, 0.86, 0.68)
## The corridor's baked light (0.5 is none): 0.30 leaves 0.6 of each colour, the place's shadow tone.
const SHADE_BAKE: float = 0.30

var _pool: LightPool = null


## Adds the stand-in's camera and mesh, lights the mesh with the shared function and adds the torch.
func build(into: Node) -> void:
	super.build(into)
	for child: Node in into.get_children():
		if child is MeshInstance3D:
			var material: ShaderMaterial = ShaderMaterial.new()
			material.shader = load(LIT_SHADER) as Shader
			material.set_shader_parameter("bake_rgb", Vector3.ONE * SHADE_BAKE)
			(child as MeshInstance3D).material_override = material
	# The place's sun (one DirectionalLight3D, shadow on): enclosed, so `s` is 0 and it only carries the
	# bake and the haze through light().
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	sun.shadow_enabled = true
	into.add_child(sun)
	var knobs: RenderKnobs = RenderDataFactory.record({"room_light_reach_max": REACH_MAX})
	_pool = LightPool.new(knobs, 0, Log.new(RecordingLogSink.new()))
	into.add_child(_pool.lights_node())
	_pool.set_party(TORCH_AT, TORCH_STRENGTH, TORCH_REACH, TORCH_COLOUR)
	_pool.present()
