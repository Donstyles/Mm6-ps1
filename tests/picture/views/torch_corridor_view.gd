## Picture-test view `torch_corridor` (period rendering story 017; story 013's ruling 5): the
## stand-in corridor lit only by the party's torch, an `OmniLight3D` the real `LightPool` makes,
## drawn through the shared `light()` of `env_ground_light.gdshaderinc`. No sun, no haze. Its kept
## picture is `tests/picture/kept/torch_corridor.png`.
extends "res://tests/fixtures/render/stand_in_corridor.gd"

const LIT_SHADER: String = "res://tests/fixtures/render/spatial_test_ground_light_vertex.gdshader"
## room_light_reach_max is null in the shipped data; the view sets one through the test factory.
const REACH_MAX: float = 12.0
const TORCH_AT: Vector3 = Vector3(0.0, 1.3, -1.0)
const TORCH_STRENGTH: float = 1.5
const TORCH_REACH: float = 8.0
const TORCH_COLOUR: Color = Color(1.0, 0.86, 0.68)

var _pool: LightPool = null


## Adds the stand-in's camera and mesh, lights the mesh with the shared function and adds the torch.
func build(into: Node) -> void:
	super.build(into)
	for child: Node in into.get_children():
		if child is MeshInstance3D:
			var material: ShaderMaterial = ShaderMaterial.new()
			material.shader = load(LIT_SHADER) as Shader
			(child as MeshInstance3D).material_override = material
	var knobs: RenderKnobs = RenderDataFactory.record({"room_light_reach_max": REACH_MAX})
	_pool = LightPool.new(knobs, 0, Log.new(RecordingLogSink.new()))
	into.add_child(_pool.lights_node())
	_pool.set_party(TORCH_AT, TORCH_STRENGTH, TORCH_REACH, TORCH_COLOUR)
	_pool.present()
