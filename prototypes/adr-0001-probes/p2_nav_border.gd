# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Nav bake per body radius at a cell border. godot --headless --fixed-fps 60 --path . -s p2.gd
var frame := 0

func _process(_d: float) -> bool:
	frame += 1
	if frame != 2:
		return frame > 3
	for r in [0.3, 0.4, 0.6, 1.5]:
		var alone := _bake(r, false)
		var with_nb := _bake(r, true)
		print("NAV|r=", r, "|cell_alone_x=[", snappedf(alone.x, 0.01), ",", snappedf(alone.y, 0.01),
			"]|with_neighbour_x=[", snappedf(with_nb.x, 0.01), ",", snappedf(with_nb.y, 0.01), "]")
	return false

# A flat floor from x=0 to 16 (the cell), and, if neighbour, ground on to x=32.
func _bake(radius: float, neighbour: bool) -> Vector2:
	var src := NavigationMeshSourceGeometryData3D.new()
	var x1 := 32.0 if neighbour else 16.0
	var faces := PackedVector3Array([Vector3(0,0,0), Vector3(x1,0,0), Vector3(x1,0,16),
		Vector3(0,0,0), Vector3(x1,0,16), Vector3(0,0,16)])
	src.add_faces(faces, Transform3D())
	var nm := NavigationMesh.new()
	nm.agent_radius = radius
	nm.agent_height = 1.8
	nm.cell_size = 0.1
	nm.cell_height = 0.1
	nm.agent_max_climb = 0.4
	if neighbour:
		var b := 2.0
		nm.filter_baking_aabb = AABB(Vector3(-b, -1, -b), Vector3(16 + 2 * b, 2, 16 + 2 * b))
		nm.border_size = b
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	var lo := INF; var hi := -INF
	for v in nm.get_vertices():
		lo = min(lo, v.x); hi = max(hi, v.x)
	return Vector2(lo, hi)
