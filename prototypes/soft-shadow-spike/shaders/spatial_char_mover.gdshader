// PROTOTYPE - NOT FOR PRODUCTION
// mover: a flat-coloured figure for the spike. It casts the engine's shadow; it takes none.
// Written for the soft-shadow spike by the project's agent.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/screen.gdshaderinc"

uniform vec3 colour = vec3(0.30, 0.22, 0.17);

void fragment() {
	ALBEDO = to_screen(colour);
}
