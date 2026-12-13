// PROTOTYPE - NOT FOR PRODUCTION
// blob_shadow: a soft dark ellipse on the ground under the creature, laid along its body
// (multiplied into the floor, unlit). Route B's only shadow; under route A a lighter one keeps the
// feet on the floor where the torch casts no shadow. Reads: 0.
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled, shadows_disabled;

uniform float strength = 0.5;   // how dark the middle is (0 none, 1 black)
uniform float inner = 0.15;     // full darkness inside this share of the ellipse

void fragment() {
	float r = length((UV - 0.5) * 2.0);
	float k = (1.0 - smoothstep(inner, 1.0, r)) * strength;
	ALBEDO = vec3(1.0 - k);
}
