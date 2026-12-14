## The bake's one table of welded triangles (ADR-0001 Decision 6, steps 2 and 3): a vertex table,
## three vertex ids per triangle, and for each triangle the builder triangle it came from, so its
## room, shader, ground kind, part and texture coordinates are found there. `PlaceWeld.weld` makes
## it; `PlaceCellCut.cut` adds to it. Corners keep the builder's front-face order (clockwise from
## the front, `BuilderTriangle.facing()`).
##
## Example: `mesh.corner(t, 0)` is the first corner of triangle `t`; `mesh.sources[t]` its source.
class_name BakeMesh
extends RefCounted

## Every vertex, by id. The ids `PlaceWeld` gives are in position order (x, then y, then z); the
## ids from `weld_vertex_count` on were added by cuts, in the order Decision 6 sets.
var positions: PackedVector3Array = PackedVector3Array()
## Three vertex ids per triangle.
var corners: PackedInt32Array = PackedInt32Array()
## For each triangle, the index of its builder triangle in the list `PlaceWeld.weld` was given.
var sources: PackedInt32Array = PackedInt32Array()
## How many vertices the weld made; later ids are cut vertices.
var weld_vertex_count: int = 0
## For the report: corners that joined a vertex another corner had made.
var welded: int = 0
## For the report: edge splits at a vertex lying on another triangle's edge (one per edge and vertex).
var t_splits: int = 0
## For the report: triangles left out because welding or splitting gave them two equal corners.
var collapsed: int = 0
## For the report: vertices made by cutting at cell borders.
var cut_vertices: int = 0
## For the report: vertices made by the haze cuts and the halving beside openings (story 010).
var haze_vertices: int = 0
## Each corner's share of sun `s`, 0 to 1, three a triangle (story 008); empty before the light
## step. Corners, not vertices: a floor and a wall meeting at a vertex face different ways.
var corner_share: PackedFloat32Array = PackedFloat32Array()
## Each corner's sky part of the light, linear (story 008).
var corner_sky: PackedColorArray = PackedColorArray()
## Each corner's sun part of the light at full sun, linear (story 008); the light is
## `corner_sky + corner_share x corner_sun`.
var corner_sun: PackedColorArray = PackedColorArray()
## Each corner's `sun_keep` (story 079; ADR-0001 Decision 6 as revised 2026-12-14): per channel the
## share of light a mover's full shadow keeps there, in the shader's light space, `PlaceSunKeep`;
## alpha 1. Empty before the shadow tones step.
var corner_keep: PackedColorArray = PackedColorArray()
## Each corner's haze colour, `HazeFade.colour_at()` for its triangle's room, alpha 1; 0 (alpha 0
## too) on a part that travels (story 010). Empty before the haze colour step.
var corner_haze: PackedColorArray = PackedColorArray()


## Returns how many triangles there are.
func triangle_count() -> int:
	return corners.size() / 3


## Returns corner `k` (0 to 2) of triangle `t`.
func corner(t: int, k: int) -> Vector3:
	return positions[corners[t * 3 + k]]


## Returns triangle `t`'s middle, worked in 64-bit floats, so a triangle lying in a border plane
## keeps that plane's coordinate exactly.
func middle(t: int) -> Vector3:
	var a: Vector3 = corner(t, 0)
	var b: Vector3 = corner(t, 1)
	var c: Vector3 = corner(t, 2)
	return Vector3((float(a.x) + b.x + c.x) / 3.0, (float(a.y) + b.y + c.y) / 3.0,
			(float(a.z) + b.z + c.z) / 3.0)


## Returns corner `i`'s baked light, linear: its sky part plus `s` times its sun part (ADR-0001
## Decision 6, "Two tones from the bake"); alpha 1. Black before the light step.
func corner_light(i: int) -> Color:
	if i >= corner_share.size():
		return Color(0, 0, 0, 1)
	var sky: Color = corner_sky[i]
	var sun: Color = corner_sun[i]
	var s: float = corner_share[i]
	return Color(sky.r + sun.r * s, sky.g + sun.g * s, sky.b + sun.b * s, 1.0)
