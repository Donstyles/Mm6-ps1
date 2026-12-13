// Draws: nothing by itself. The one include that hands a display colour to the screen and the
// renderer's own light conversion to a shader (ADR-0002 Decisions 2 and 3).
// Texture reads: none. Used by: every shader drawn into the world picture (plain, grounded, mover,
// card, sky and effect shaders) through `#include "res://src/render/shaders/screen.gdshaderinc"`.
// Target: Compatibility (OpenGL ES 3.0); compiles and draws under Mobile and Forward+ too.
//
// The project's textures and baked light are display values: what a texture holds is what the
// screen shows where nothing shades it. No colour or texture in a world shader carries a
// colour-space hint, and every such shader ends `ALBEDO = to_screen(...)`.
//
// This file is the ONLY place a shader may test the renderer, and only with `#if` here (the
// preprocessor picks the branch, so no branch runs on the graphics card and no script sets a
// switch). tools/ci/render_check.sh fails the build on a renderer test anywhere else.
//
// Which function to use (ADR-0002 Implementation Guidelines):
//   to_screen(c)     the last line of every shader: ALBEDO = to_screen(colour).
//   engine_light(c)  a share that scales the light a dynamic light adds (v_tex and any such share).
//   to_light(c)      ONLY the sun's split of the colour into v_lit and v_base (story 015), as
//                    measured; never for a share a dynamic light scales.

// The measure of light a display value stands for: the sRGB curve.
vec3 to_light(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// The inverse of to_light(): a measure of light back to a display value.
vec3 to_display(vec3 l) {
	l = max(l, vec3(0.0));
	return mix(l * 12.92, 1.055 * pow(l, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l));
}

// A display value as the screen shows it. Compatibility takes display values as they are (its dark
// end shows unshaded 0.10 as 22 in 255, 0.05 as 7, 0.025 as 0, within 1 from 0.2 up, no banding);
// Mobile and Forward+ want light, so they are handed the measure of light.
vec3 to_screen(vec3 display_rgb) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return display_rgb;
#else
	return to_light(display_rgb);
#endif
}

// What the renderer itself turns a display value handed to ALBEDO into: the light a light
// function's DIFFUSE_LIGHT then multiplies. Compatibility uses a cubic in place of the sRGB curve
// (darker at the dark end; the light spike measured the sRGB curve off by up to 3 in 255 there);
// the others use the sRGB curve, exactly to_light().
vec3 engine_light(vec3 display_rgb) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return display_rgb * (display_rgb * (display_rgb * 0.305306011 + 0.682171111) + 0.012522878);
#else
	return to_light(display_rgb);
#endif
}
