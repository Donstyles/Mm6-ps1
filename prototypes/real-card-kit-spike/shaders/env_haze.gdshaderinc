// PROTOTYPE - NOT FOR PRODUCTION
// env_haze: the haze as ADR-0002 Decision 9 and Key Interfaces give it: the look test's env_haze
// (prototypes/look-test-room/shaders/env_haze.gdshaderinc, apply_haze), its share and its tone,
// read from the global shader values the record names (haze_reach, haze_curve, haze_most,
// haze_tone_span, haze_near_rgb, haze_far_rgb). Only the haze itself: the look test's lit air and
// low mist are not part of the record's include.
// Not built here: the haze colour by room (CUSTOM0.gba on world meshes, an instance uniform on
// movers and cards). The kit has no room with a colour of its own, so the tone below is the
// place's colour everywhere; a dark part sets near and far to its dark colour.
// The share is min(1 - exp(-pow(d / haze_reach, haze_curve)), haze_most): haze_most 0 is no haze.
// Cost: one pow, one exp, one smoothstep a fragment.

global uniform float haze_reach;
global uniform float haze_curve;
global uniform float haze_most;
global uniform vec2 haze_tone_span;
global uniform vec3 haze_near_rgb;
global uniform vec3 haze_far_rgb;

// h: the share of a surface at view_pos (view space) the haze takes.
float haze_share(vec3 view_pos) {
	float d = length(view_pos);
	return min(1.0 - exp(-pow(d / haze_reach, haze_curve)), haze_most);
}

// The haze's colour at view_pos: from its near colour to its far colour over haze_tone_span.
vec3 haze_tone(vec3 view_pos) {
	float d = length(view_pos);
	return mix(haze_near_rgb, haze_far_rgb, smoothstep(haze_tone_span.x, haze_tone_span.y, d));
}
