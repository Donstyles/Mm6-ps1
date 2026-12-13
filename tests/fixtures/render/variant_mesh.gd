## Builds the test geometry of period rendering story 020: the light spike's sheets, cards and leaf
## sprays (`prototypes/dynamic-light-spike/main.gd`, scene `l3`), carrying what the real bake will
## carry (ADR-0001 is Blocked, so the fixture writes it): the vertex colour is the bake (light x 2
## reads as 1 at 0.5; alpha, the sun flecks' weight, left 0), `CUSTOM0` as RGBA float with `s` in r
## and the room's haze colour in gba, and `UV2` the blend shader's two weights or the sprite
## shader's corner offsets (ADR-0002 Decision 7). Not a game class: tests preload it.
##
## Example:
## [codeblock]
## var mesh: VariantMesh = VariantMesh.new()
## mesh.sheet(Vector3(-4, 0, -5), Vector3(8, 0, 0), Vector3(0, 3, 0), Vector3.BACK, bake, sun, haze, 1.0, weight)
## var array_mesh: ArrayMesh = mesh.build()
## [/codeblock]
extends RefCounted

## The size of a sheet's squares, in metres (the light spike's `_sheet` step).
const STEP: float = 0.5
## A triangle pair over the unit square, (along, up) corners in the engine's front-face order when
## along x up points the way of the normal (the light spike's).
const FRONT: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
## The same pair wound the other way round.
const BACK: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]

var _tool: SurfaceTool = SurfaceTool.new()
var _box: AABB = AABB()
var _has_box: bool = false
var _points: PackedVector3Array = PackedVector3Array()


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tool.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)


## A flat sheet from `corner` along `along` and `up`, cut into `STEP` squares, facing `normal`.
## `bake.call(p) -> Color` is the vertex colour at world point p, `sun.call(p) -> float` its `s`;
## `haze` the room's haze colour. UV runs in metres times `uv_per_metre`. `weight.call(p) -> Vector2`
## (optional) is written to UV2; without it UV2 is zero.
func sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, bake: Callable, sun: Callable,
		haze: Vector3, uv_per_metre: float = 1.0, weight: Callable = Callable()) -> void:
	var order: Array[Vector2i] = FRONT if along.cross(up).dot(normal) >= 0.0 else BACK
	var na: int = maxi(1, roundi(along.length() / STEP))
	var nu: int = maxi(1, roundi(up.length() / STEP))
	for iu: int in nu:
		for ia: int in na:
			for c: Vector2i in order:
				var fa: float = float(ia + c.x) / float(na)
				var fu: float = float(iu + c.y) / float(nu)
				var p: Vector3 = corner + along * fa + up * fu
				var w: Vector2 = weight.call(p) if weight.is_valid() else Vector2.ZERO
				_vertex(p, normal, bake.call(p), float(sun.call(p)), haze,
						Vector2(fa * along.length(), fu * up.length()) * uv_per_metre, w)


## A card from `corner` along `along` and `up`, its texture once across it (UV 0 to 1, v down),
## facing `normal`, one bake colour and one `s`. `wound_back` turns its winding round (the engine
## then turns its normal round where it is seen).
func card(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, bake: Color, sun: float,
		haze: Vector3, wound_back: bool = false) -> void:
	for c: Vector2i in (BACK if wound_back else FRONT):
		_vertex(corner + along * c.x + up * c.y, normal, bake, sun, haze, Vector2(c.x, 1 - c.y), Vector2.ZERO)


## A leaf spray of half size `half` metres at `at`: every corner stored at its centre, its offset in
## the eye's right and up written to UV2 (`spatial_env_sprite` moves it there). Wound with its front
## face to the eye, as ADR-0002's Guidelines ask, unless `wound_back`.
func sprite(at: Vector3, half: float, bake: Color, sun: float, haze: Vector3, wound_back: bool = false) -> void:
	for c: Vector2i in (BACK if wound_back else FRONT):
		_vertex(at, Vector3.BACK, bake, sun, haze, Vector2(c.x, 1 - c.y), Vector2(c.x * 2 - 1, c.y * 2 - 1) * half)
	# The engine boxes the stored corners (all at the centre): widen the box to the spray's reach.
	_grow(AABB(at - Vector3.ONE * half * 2.0, Vector3.ONE * half * 4.0))


## The mesh of everything added, with `CUSTOM0` as RGBA float. A mesh holding a spray gets a box
## around every vertex and the sprays' reach, since a spray's corners all sit at its centre.
func build() -> ArrayMesh:
	var mesh: ArrayMesh = _tool.commit()
	if _has_box:
		for p: Vector3 in _points:
			_box = _box.expand(p)
		mesh.custom_aabb = _box
	return mesh


func _vertex(p: Vector3, normal: Vector3, bake: Color, sun: float, haze: Vector3, uv: Vector2, uv2: Vector2) -> void:
	_tool.set_color(bake)
	_tool.set_uv(uv)
	_tool.set_uv2(uv2)
	_tool.set_custom(0, Color(sun, haze.x, haze.y, haze.z))
	_tool.set_normal(normal)
	_tool.add_vertex(p)
	_points.append(p)


func _grow(box: AABB) -> void:
	_box = box if not _has_box else _box.merge(box)
	_has_box = true
