// Draws: nothing by itself. The air: a smooth haze that thickens with distance and pales as it
// goes, so far things sink into the same air (ADR-0002 Decision 9, after the look test's env_haze,
// written fresh with the global names of ADR-0002 Key Interfaces).
// Texture reads: none. Cost: about 40 ALU. Used by: every shader drawn into the world picture
// except the sky's (plain surfaces now; grounded, mover and card shaders in stories 015 to 024).
// Target: Compatibility; compiles under Mobile and Forward+. Values are display values.
//
// The seven figures are global shader values the render bridge writes from the place's manifest
// (RenderBridge._add_globals), never uniforms of a material:
//   haze_reach     metres at which the haze has taken about two thirds of a surface
//   haze_curve     how quickly it sets in; above 1 keeps the near ground clear
//   haze_most      the most it may take (0: no haze at all), so the farthest ridge keeps a shape
//   haze_end       metres at which the even climb past the knee reaches the top (story 035); 0: none
//   haze_tone_span metres between which the haze tone goes from near colour to far colour
//   haze_near_rgb, haze_far_rgb   the haze tone near and far
//
// The haze colour by room (a place's air differs room to room) is the input of apply_haze_room():
//   #define HAZE_FROM_VERTEX    before the include: the bake's colour in CUSTOM0.gba, passed on
//                               in a varying (write `HAZE_SET_ROOM(CUSTOM0);` in vertex()).
//   #define HAZE_FROM_INSTANCE  before the include: `instance uniform vec3 haze_colour`, for
//                               movers, figures, travelling parts and cards.
//   #define HAZE_FROM_UNIFORM   before the include: an ordinary `uniform vec3 haze_colour`, for a card
//                               past instance_uniform_max on its own duplicated material (story 024).
// With none, only the place's own tone (apply_haze) is available.
// Story 014 feeds apply_haze_room() the colour directly; how a room's colour is combined with the
// distance tone is a later story's (015 and 022).

global uniform float haze_reach;
global uniform float haze_curve;
global uniform float haze_most;
global uniform float haze_end;
global uniform vec2 haze_tone_span;
global uniform vec3 haze_near_rgb;
global uniform vec3 haze_far_rgb;

// The one curve (art bible Section 2, "One air, one curve"; ADR-0020 Decision 4, condition 4;
// story 035): the share of a surface dist metres away the haze takes, for every surface in either
// picture. The near curve w up to the knee (0.60, or the top if lower), then an even climb to the
// top, min(haze_most, 0.92), at haze_end, held beyond. haze_end 0 (a fog place, or no place held):
// min(w, haze_most), no climb. The knee at the top, or haze_end inside the knee: min(w, top).
// The twin of HazeFormulas.haze_amount; tests/unit/render/render_far_haze_test.gd holds the table.
// This is h.
const float HAZE_CEILING = 0.92;
const float HAZE_KNEE = 0.60;
float haze_amount(float dist) {
	float reach = max(haze_reach, 0.0001);
	float w = 1.0 - exp(-pow(max(dist, 0.0) / reach, haze_curve));
	if (haze_end <= 0.0) {
		return min(w, haze_most);
	}
	float top = min(haze_most, HAZE_CEILING);
	float knee = min(HAZE_KNEE, top);
	if (knee <= 0.0) {
		return min(w, top);
	}
	float knee_at = reach * pow(-log(1.0 - knee), 1.0 / max(haze_curve, 0.0001));
	if (knee >= top || haze_end <= knee_at || dist <= knee_at) {
		return min(w, top);
	}
	return min(knee + (top - knee) * (dist - knee_at) / (haze_end - knee_at), top);
}

// The place's haze tone at dist metres: near colour to far colour across haze_tone_span.
vec3 haze_tone(float dist) {
	return mix(haze_near_rgb, haze_far_rgb, smoothstep(haze_tone_span.x, haze_tone_span.y, dist));
}

// A surface colour (a display value) sunk into the place's air dist metres off. h is the share the
// haze took; a lit surface's light function scales its own share by (1 - h) (story 015).
vec3 apply_haze(vec3 rgb, float dist, out float h) {
	h = haze_amount(dist);
	return mix(rgb, haze_tone(dist), h);
}

// The same with the haze colour handed in (a room's colour from haze_room_rgb()).
vec3 apply_haze_room(vec3 rgb, float dist, vec3 haze_rgb, out float h) {
	h = haze_amount(dist);
	return mix(rgb, haze_rgb, h);
}

#ifdef HAZE_FROM_INSTANCE
instance uniform vec3 haze_colour = vec3(0.0);

// Nothing to carry: the colour is the instance's. Kept so a shader's vertex() is the same either way.
#define HAZE_SET_ROOM(custom0)

vec3 haze_room_rgb() {
	return haze_colour;
}
#else
#ifdef HAZE_FROM_UNIFORM
uniform vec3 haze_colour = vec3(0.0);

#define HAZE_SET_ROOM(custom0)

vec3 haze_room_rgb() {
	return haze_colour;
}
#else
#ifdef HAZE_FROM_VERTEX
varying vec3 v_haze_room;

// Call from vertex() with CUSTOM0: the bake writes the room's haze colour into .gba. A macro, since
// the shading language lets a varying be assigned only in vertex() itself, not in a function.
#define HAZE_SET_ROOM(custom0) v_haze_room = (custom0).gba

vec3 haze_room_rgb() {
	return v_haze_room;
}
#endif
#endif
#endif
