# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Navigation at a cell border with the smallest border the rule allows (radius plus one cell),
# on exact binary cell sizes. Run: godot --headless --fixed-fps 60 --path . -s p5.gd
var frame := 0
const CS := 0.125

func _process(_d: float) -> bool:
	frame += 1
	if frame != 2:
		return frame > 3
	for r in [0.25, 0.375, 0.625, 1.5]:
		var b: float = r + CS
		var e := _bake(r, b)
		print("NAV_MIN|cell_size=", CS, "|r=", r, "|border=", b, "|x=[", snappedf(e.x, 0.001), ",", snappedf(e.y, 0.001), "]")
	return false

# Floor from x=0 to 32; the cell is x in [0, 16]; ground goes on past x = 16 only.
func _bake(radius: float, border: float) -> Vector2:
	var src := NavigationMeshSourceGeometryData3D.new()
	src.add_faces(PackedVector3Array([Vector3(0,0,0), Vector3(32,0,0), Vector3(32,0,16),
		Vector3(0,0,0), Vector3(32,0,16), Vector3(0,0,16)]), Transform3D())
	var nm := NavigationMesh.new()
	nm.cell_size = CS
	nm.cell_height = CS
	nm.agent_radius = radius
	nm.agent_height = 1.75
	nm.agent_max_climb = 0.375
	nm.border_size = border
	nm.filter_baking_aabb = AABB(Vector3(-border, -1, -border), Vector3(16 + 2 * border, 2, 16 + 2 * border))
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	var lo := INF; var hi := -INF
	for v in nm.get_vertices():
		lo = min(lo, v.x); hi = max(hi, v.x)
	return Vector2(lo, hi)
