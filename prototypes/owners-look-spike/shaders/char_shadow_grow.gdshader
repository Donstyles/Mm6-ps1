// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/figure-route-spike/shaders/ for the owner's look (this line added).
// char_shadow_grow (fourth pass): the mover's shadow caster. A second instance of the skinned mesh,
// drawn only into the sun's shadow map (SHADOWS_ONLY), with every vertex pushed out along its
// skinned normal by `grow` metres, so the soft filter's edge grows outward from the true outline
// instead of eating a thin body's core. The visible mesh casts nothing. Reads: 0.
shader_type spatial;
render_mode unshaded, cull_back;

uniform float grow = 0.06;

void vertex() {
	VERTEX += NORMAL * grow;
}

void fragment() {
	ALBEDO = vec3(0.0);
}
