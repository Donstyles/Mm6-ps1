// PROTOTYPE - NOT FOR PRODUCTION
// spatial_fx_renderer: asks the shader language which renderer is compiling it.
// Written for the spike by the project's agent. Red: Compatibility. Green: Mobile. Blue: Forward+.
shader_type spatial;
render_mode unshaded, cull_disabled;

void fragment() {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = vec3(1.0, 0.0, 0.0);
#elif CURRENT_RENDERER == RENDERER_MOBILE
	ALBEDO = vec3(0.0, 1.0, 0.0);
#else
	ALBEDO = vec3(0.0, 0.0, 1.0);
#endif
}
