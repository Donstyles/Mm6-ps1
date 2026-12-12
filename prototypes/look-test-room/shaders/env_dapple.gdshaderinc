// PROTOTYPE - NOT FOR PRODUCTION
// Shared by the look test's lit surfaces. Written for the look test by the project's agent.
// Purpose: sun flecks under leaves (the owner's "More references", 2026-12-12: warm,
// soft-edged patches of light on a darker road and on the trunks). The bake lights a vertex
// every half metre, which is too coarse for the small gaps between leaves. So the bake
// stores, in the vertex alpha, how much of a surface's sun is held back by leaves, and this
// lays a fixed pattern of light there. The pattern is read in the plane that faces the sun,
// so one shaft of light runs unbroken from the road up a trunk. It never moves: it is the
// world's own light, baked in all but name.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: three texture reads.

group_uniforms dapple;
// The pattern, repeating: red is soft round spots in clusters, green is slow noise that
// says where the leaves leave no gap at all. Made by main.gd. No mipmaps: averaged out, the
// flecks on a far road would fade to nothing.
uniform sampler2D dapple_tex : filter_linear, repeat_enable;
// The way to the sun, in the world.
uniform vec3 sun_dir = vec3(-0.42, 0.74, 0.52);
// The light a fleck adds, as a display value on top of the baked shade.
uniform vec3 dapple_rgb = vec3(0.9, 0.74, 0.48);
// Metres one repeat of the pattern covers: the spots, the spots again at a smaller size and
// turned a quarter round, and the slow noise.
uniform vec3 dapple_metres = vec3(7.0, 4.3, 31.0);
// Slow-noise values between which the flecks come in: below the first there are none.
uniform vec2 dapple_cut = vec2(0.3, 0.52);
group_uniforms;

// A world position, flattened onto the plane that faces the sun.
vec2 sun_plane(vec3 world) {
	vec3 to_sun = normalize(sun_dir);
	vec3 across = normalize(cross(to_sun, vec3(0.0, 1.0, 0.0)));
	return vec2(dot(world, across), dot(world, cross(across, to_sun)));
}

// The light the flecks add at a spot; weight is the vertex alpha the bake wrote.
vec3 dapple_light(vec2 at, float weight) {
	float spots = texture(dapple_tex, at / dapple_metres.x).r;
	float specks = texture(dapple_tex, vec2(at.y, -at.x) / dapple_metres.y + vec2(0.2, 0.6)).r * 0.85;
	float gaps = smoothstep(dapple_cut.x, dapple_cut.y, texture(dapple_tex, at.yx / dapple_metres.z + vec2(0.37, 0.11)).g);
	return dapple_rgb * (max(spots, specks) * gaps * weight);
}
