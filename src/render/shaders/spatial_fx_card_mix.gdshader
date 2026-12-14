// Draws: a see-through fight card (ADR-0002 Decisions 5 and 10, ruling R79): dust, smoke, spray. A
// flat quad the shader turns to face the eye, laid over what is behind it by plain blending. Unlike
// the other blended surfaces it is lit: it sits in the place's light and takes the torch, through the
// shared light() of env_ground_light.gdshaderinc with its baked light handed in as an instance
// uniform, `s` 0 (GROUND_NO_SUN) and no patch (NO_PATCH). A dynamic light lights it as if it faced the eye,
// which suits a soft mass of smoke. In the haze its colour is mixed toward the card's haze colour
// and its see-through value is kept (Decision 10). Every card shares RenderPriorities.FIGHT_CARD,
// so the engine sorts it back to front with the added cards. It does not animate itself.
// The instance uniforms (3 of the 16 a shader allows): `baked_light` (read as light x 2, like the
// bake's vertex colour: 0.5 is no change), `haze_colour` (env_haze), `fade` (0 to 1).
// Texture reads: one. Cost: about 40 ALU for the haze and the split, and the light loop on its pixels.
// Used by: dust, smoke, spray of combat presentation. Target: Compatibility; compiles under Mobile and
// Forward+. Mesh: a unit quad centred on its origin (QuadMesh); the node's scale is its size in metres.
// Its two forms share one body, fx_card_mix.gdshaderinc: this one holds the three as instance uniforms;
// spatial_fx_card_mix_own.gdshader holds them as ordinary uniforms for a card past `instance_uniform_max`.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, ambient_light_disabled, specular_disabled;

#define HAZE_FROM_INSTANCE
#define NO_PATCH
#include "res://src/render/shaders/fx_card_mix.gdshaderinc"
