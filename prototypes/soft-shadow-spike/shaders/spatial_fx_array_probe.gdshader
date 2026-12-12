// PROTOTYPE - NOT FOR PRODUCTION
// array_probe: does a global shader value take an array? Red if feet_probe[3].x is 0.5.
// Written for the soft-shadow spike by the project's agent.
shader_type spatial;
render_mode unshaded;

global uniform vec4 feet_probe[16];

void fragment() {
	ALBEDO = vec3(feet_probe[3].x, 0.0, 0.0);
}
