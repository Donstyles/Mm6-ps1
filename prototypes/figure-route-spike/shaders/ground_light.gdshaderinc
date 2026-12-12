// PROTOTYPE - NOT FOR PRODUCTION
// ground_light: the varyings, the haze and the light function shared by every shader that takes
// Copied unchanged from prototypes/dynamic-light-spike/shaders/ for the figure route spike.
// light (grounded world surfaces, the blend, the cut-out and the mover). One copy.
//
//   colour = texture x ( baked light x sun-shadow factor  +  sum of the dynamic lights ), then haze
//
// Measured (spike probes 3 and 4): every renderer, Compatibility included, works in a measure
// of light: the screen shows to_display(to_light(albedo) x DIFFUSE_LIGHT + to_light(emission)),
// where Compatibility applies to_light() to ALBEDO and EMISSION itself and to_screen() does it for
// the others. So what light() adds is light, not a display value, under all three.
// Two ways are kept, chosen by bake_in_albedo:
//  - true (the default): ALBEDO is exactly what the yardstick shows (texture x baked light, then
//    haze, as a display value). Where nothing shades it the sun hands back exactly 1, so the
//    yardstick holds to the last bit. Of that 1, the share v_lit is the lit part, which the
//    sun-shadow factor darkens; the rest (the haze) it does not. Every other light is multiplied
//    by v_tex = light(texture) x (1 - h) / light(albedo), so it lights the texture's own colour.
//  - false: ALBEDO is the texture alone and the bake comes in through v_lit = light(lit) /
//    light(texture).
// "light()" of a display value here is engine_light(): what the renderer itself makes of ALBEDO.
// Under Compatibility that is not the sRGB curve (screen.gdshaderinc); with to_light() in its
// place the second way was off by up to 3 in 255 and dynamic light on dark albedo came out weak.
// Either way the bake rides only on the one DirectionalLight3D (the place's sun), times the
// sun-shadow factor of ADR-0002 Decision 7, and every other light adds its own light.
// Why the haze is not EMISSION: measured, Compatibility draws a sun whose shadow is on in a pass
// of its own and adds the passes as display values, so EMISSION (drawn in the first pass) and
// the sun's light do not add up to the yardstick's picture there.

// The share of its light a surface keeps in a mover's full shadow (from the place's manifest).
uniform vec3 shadow_keep = vec3(0.30, 0.32, 0.36);
// What the dynamic lights are multiplied by before they are added (a tuning figure).
uniform float dyn_gain = 1.0;
// See above. Spike switch only.
uniform bool bake_in_albedo = true;
// With bake_in_albedo false: 0 hands light() the exact ratio, 1 the baked light x 2 as it is,
// 2 the baked light x 2 raised to 2.2. Spike switch only.
uniform int bake_mode = 0;

global uniform vec3 haze_colour;
global uniform float haze_far;

varying float v_sun;    // s, the baked share of sun (CUSTOM0.r), set in vertex()
varying vec3 v_lit;     // the part of the sun's share the sun-shadow factor darkens
varying vec3 v_base;    // the part it does not (the haze)
varying vec3 v_tex;     // what a dynamic light is multiplied by, so it lights the texture

const float BAKE_RANGE = 2.0;
// The darkest albedo used when the bake rides in it, so a black bake can still be lit.
const float DARKEST = 0.004;

float haze_share(vec3 view_pos) {
	return clamp(length(view_pos) / haze_far, 0.0, 1.0);
}

// tex: the texture (display value). bake: the vertex colour. h: the haze's share.
// Returns the display value to hand to ALBEDO (through to_screen) and, in the out arguments, what
// fragment() must copy into v_lit, v_base and v_tex (a function may not write a varying).
vec3 ground_prepare(vec3 tex, vec3 bake, float h, out vec3 vl, out vec3 vb, out vec3 vt) {
	vec3 lit = min(tex * bake * BAKE_RANGE, vec3(1.0));
	vec3 hazed = mix(lit, haze_colour, h);
	vec3 albedo;
	if (bake_in_albedo) {
		albedo = max(hazed, vec3(DARKEST));
		vec3 whole = engine_light(albedo);
		vl = to_light(lit) * (1.0 - h) / to_light(albedo);
		vb = vec3(1.0) - vl;
		vt = engine_light(tex) * (1.0 - h) / whole;
	} else {
		albedo = tex;
		vec3 t = max(engine_light(tex), vec3(1e-6));
		vec3 b = bake * BAKE_RANGE;
		if (bake_mode == 1) { vl = b; }
		else if (bake_mode == 2) { vl = pow(b, vec3(2.2)); }
		else { vl = engine_light(lit) / t; }
		vl *= 1.0 - h;
		vb = max(engine_light(hazed) - engine_light(lit) * (1.0 - h), vec3(0.0)) / t;
		vt = vec3(1.0 - h);
	}
	return albedo;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// The place's sun: carries the bake, takes nothing from the light but its shadow.
		float cut = v_sun * (1.0 - ATTENUATION);
		DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut);
	} else {
		// A torch, a shot, a burst: its own light, smooth fall-off, no highlight.
		float facing = max(dot(NORMAL, LIGHT), 0.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex;
	}
}
