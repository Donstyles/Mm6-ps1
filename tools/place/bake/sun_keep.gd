## A mover's full shadow at one corner (ADR-0001 Decision 6 as revised 2026-12-14, "Two tones from
## the bake"; place pipeline story 079): `sun_keep`, the share of light the sun's call keeps there,
## worked in the space the shader multiplies, and its packing into `CUSTOM1`.
##
## The baked light is drawn as a display value (`tex x bake x 2`, the vertex colour holding half the
## light) and the sun's call scales `to_light()` of it, so per channel
## `sun_keep = to_light(min(sky, 1)) / to_light(min(sky + sun, 1))`, rounded up to the next 1/255 and
## never below 1/255; a channel with no sun part keeps 1. With a texture of 1 a mover's full shadow
## then draws the corner's own sky part, never darker and within one 1/255 step of it in light.
##
## **Packing.** Each channel's whole number of 1/255 steps (1 to 255), packed `r + 256 g + 65536 b`
## into one float (exact in float32, under 2^24), written as `CUSTOM1` in `ARRAY_CUSTOM_R_FLOAT`;
## 0 means none was written and the shader takes `shadow_keep`. Never a byte or half format: under
## Compatibility on 4.7.2 those custom formats reach the shader incomplete (technical director's
## probe, 2026-12-14).
##
## `to_light()` is the sRGB curve, as `src/render/shaders/screen.gdshaderinc` has it; the bake has
## no shader include and may not read the picture tests' helper, so it is written once here.
##
## Example: `var packed: float = PlaceSunKeep.pack(PlaceSunKeep.corner_keep(sky, sun))`.
class_name PlaceSunKeep
extends RefCounted

## Steps a channel is counted in.
const STEPS: float = 255.0
## The packing's place values for green and blue.
const GREEN_PLACE: float = 256.0
const BLUE_PLACE: float = 65536.0
## The sRGB curve's figures (`screen.gdshaderinc`'s `to_light()`).
const LINEAR_BELOW: float = 0.04045
## The light below which `to_display()` is the straight line (`screen.gdshaderinc`).
const LIGHT_BELOW: float = 0.0031308
const LINEAR_SLOPE: float = 12.92
const CURVE_OFFSET: float = 0.055
const CURVE_SCALE: float = 1.055
const CURVE_POWER: float = 2.4


## The measure of light a display value `c` stands for: the sRGB curve.
static func to_light(c: float) -> float:
	return c / LINEAR_SLOPE if c < LINEAR_BELOW else pow((c + CURVE_OFFSET) / CURVE_SCALE, CURVE_POWER)


## The display value a measure of light `l` stands for: `to_light()`'s inverse, as
## `screen.gdshaderinc`'s `to_display()` has it (story 081, the floor under cover). Below 0 reads as 0.
static func to_display(l: float) -> float:
	l = maxf(l, 0.0)
	return l * LINEAR_SLOPE if l < LIGHT_BELOW else CURVE_SCALE * pow(l, 1.0 / CURVE_POWER) - CURVE_OFFSET


## One channel's keep: the share of `to_light(min(sky + sun, 1))` that leaves `to_light(min(sky, 1))`,
## rounded up to 1/255, at least 1/255; 1 with no sun part.
static func channel_keep(sky: float, sun: float) -> float:
	if sun <= 0.0:
		return 1.0
	var whole: float = to_light(minf(sky + sun, 1.0))
	var part: float = to_light(minf(maxf(sky, 0.0), 1.0))
	if whole <= 0.0:
		return 1.0
	return clampf(ceilf(STEPS * part / whole), 1.0, STEPS) / STEPS


## A corner's `sun_keep` from its sky part `sky` and its sun part at full sun `sun` (linear, as
## `BakeMesh.corner_sky` and `corner_sun` hold them); alpha 1.
static func corner_keep(sky: Color, sun: Color) -> Color:
	return Color(channel_keep(sky.r, sun.r), channel_keep(sky.g, sun.g), channel_keep(sky.b, sun.b), 1.0)


## `keep` as `CUSTOM1.r`: its three whole numbers of 1/255 steps, `r + 256 g + 65536 b`. 0 when any
## channel is under half a step (none written: a travelling part, a corner the tones step never saw).
static func pack(keep: Color) -> float:
	var r: int = roundi(keep.r * STEPS)
	var g: int = roundi(keep.g * STEPS)
	var b: int = roundi(keep.b * STEPS)
	if r < 1 or g < 1 or b < 1:
		return 0.0
	return float(mini(r, 255)) + GREEN_PLACE * mini(g, 255) + BLUE_PLACE * mini(b, 255)


## `pack()`'s inverse, as the shader unpacks it in `vertex()`; black with alpha 0 for 0 (none).
static func unpack(packed: float) -> Color:
	var u: int = int(packed + 0.5)
	if u == 0:
		return Color(0, 0, 0, 0)
	return Color(float(u & 255) / STEPS, float((u >> 8) & 255) / STEPS, float((u >> 16) & 255) / STEPS, 1.0)
