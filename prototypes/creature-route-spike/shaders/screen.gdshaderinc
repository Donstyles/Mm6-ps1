// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// Copied unchanged from prototypes/figure-route-spike/shaders/ for the owner's look (this line added).
// Shared by the spike's shaders (copied from the mover shadow spike).
// Copied unchanged from prototypes/dynamic-light-spike/shaders/ for the figure route spike.
// The project's textures and baked light are display values: what a texture holds is what the
// screen shows. to_light() turns a display value into the measure of light (the sRGB curve).
vec3 to_light(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// ADR-0002 Decision 2: Compatibility takes display values as they are; the others want light.
vec3 to_screen(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;
#else
	return to_light(c);
#endif
}

// The inverse of to_light(): a measure of light back to a display value.
vec3 to_display(vec3 l) {
	l = max(l, vec3(0.0));
	return mix(l * 12.92, 1.055 * pow(l, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l));
}

// What the renderer itself turns a display value handed to ALBEDO into: the light the light
// function's DIFFUSE_LIGHT then multiplies. Measured (probe3, probe5): Compatibility uses a
// cubic in place of the sRGB curve, which is darker at the dark end (0.10 shows as 22 in 255,
// 0.05 as 7, 0.025 as 0); the cubic below reproduces those to the last bit. Mobile and Forward+
// are handed to_light() by to_screen(), so it is exactly to_light() there.
vec3 engine_light(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878);
#else
	return to_light(c);
#endif
}
