## The root of the windowed child process `render_bridge_globals_test.gd` runs (period rendering
## story 005): a bridge set up with the engine's own writer, then a test shader declaring every
## global ADR-0002 names as `global uniform`, loaded after `setup` and drawn into a SubViewport.
## Then the material is freed, the bridge torn down, a second one (both switches off) set up in the
## same process, and a new material drawn. Prints `PROBE` lines; the test reads them and the engine's errors.
extends Node

const _SIZE: int = 16
const _FIRST_READ: int = 6
const _SECOND_READ: int = 14
const _SETTLE: int = 2
const _QUIT: int = 18
const _SHADER: String = """shader_type spatial;
render_mode unshaded;
global uniform float haze_reach;
global uniform float haze_curve;
global uniform float haze_most;
global uniform vec2 haze_tone_span;
global uniform vec3 haze_near_rgb;
global uniform vec3 haze_far_rgb;
global uniform vec3 shadow_keep;
global uniform sampler2D mover_feet : filter_nearest;
global uniform int mover_count;
global uniform float patch_on;
global uniform float skirt_on;
global uniform float patch_reach_h;
global uniform float world_time;
global uniform float stage_time;
global uniform float interface_time;
global uniform sampler2D dapple_pattern : filter_linear, repeat_enable;
global uniform vec3 sun_toward;
void fragment() {
	vec4 feet = texelFetch(mover_feet, ivec2(15, 3), 0);
	float zeroes = haze_most + feet.a + float(mover_count);
	float rest = haze_reach + haze_curve + haze_tone_span.x + haze_near_rgb.r + haze_far_rgb.r
			+ world_time + stage_time + interface_time + texture(dapple_pattern, vec2(0.5)).r + sun_toward.y;
	ALBEDO = vec3(patch_on, skirt_on, patch_reach_h) * shadow_keep + vec3(zeroes) + vec3(rest * 0.0);
}
"""

var _rig: RenderRig = null
var _viewport: SubViewport = null
var _frame: int = 0


func _ready() -> void:
	_rig = RenderRig.new()
	_rig.set_up()
	print("PROBE set up first")
	_draw_after_setup()


# Each material is freed before its bridge is torn down, and each is made after its bridge's
# setup, so any "Shader uses global parameter" line means a global the bridge did not add
# (measured on 4.7.2: Compatibility draws a never-added global as 0 and only warns).
func _process(_delta: float) -> void:
	_frame += 1
	if _frame == _FIRST_READ or _frame == _SECOND_READ:
		_print_pixel("first" if _frame == _FIRST_READ else "second")
		_viewport.free()
		_viewport = null
	elif _frame == _FIRST_READ + _SETTLE:
		_rig.free_all()
		_rig = RenderRig.new({"shade_patch": false, "shadow_skirt": false})
		_rig.set_up()
		print("PROBE set up second")
		_draw_after_setup()
	elif _frame == _SECOND_READ + _SETTLE:
		_rig.free_all()
		_rig = null
	elif _frame == _QUIT:
		get_tree().quit()


func _draw_after_setup() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(_SIZE, _SIZE)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.position = Vector3(0.0, 0.0, 2.0)
	_viewport.add_child(camera)
	var quad: MeshInstance3D = MeshInstance3D.new()
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = Vector2(8.0, 8.0)
	quad.mesh = mesh
	var shader: Shader = Shader.new()
	shader.code = _SHADER
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	quad.material_override = material
	_viewport.add_child(quad)
	add_child(_viewport)


func _print_pixel(which: String) -> void:
	var colour: Color = _viewport.get_texture().get_image().get_pixel(_SIZE / 2, _SIZE / 2)
	print("PROBE drew %s %d %d %d" % [which, colour.r8, colour.g8, colour.b8])
