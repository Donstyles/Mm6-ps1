// PROTOTYPE - NOT FOR PRODUCTION
// fx_probe_cap: ADR-0013's scene S5. A plain quad whose colour is ONE instance uniform; past the
// driver's cap an instance silently shows the default (black). Compatibility first. Reads: 0.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

instance uniform vec3 probe_colour = vec3(0.0);

void fragment() {
	ALBEDO = probe_colour;
}
