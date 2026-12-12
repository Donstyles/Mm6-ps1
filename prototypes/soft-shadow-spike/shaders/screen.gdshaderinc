// PROTOTYPE - NOT FOR PRODUCTION
// Shared by the spike's shaders. Written for the spike by the project's agent.
// The look test's colours are display values: what a texture holds is what the screen shows.
// to_light() turns a display value into the measure of light a renderer expects where it
// converts for the screen itself.
vec3 to_light(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// Record Decision 2: Compatibility takes display values as they are; the others want light.
vec3 to_screen(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;
#else
	return to_light(c);
#endif
}
