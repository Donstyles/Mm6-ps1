# PROTOTYPE - NOT FOR PRODUCTION
# Generates the spike's test data: a 3 x 3 place of cells plus one large cell, each in two forms.
# Run: timeout 600 godot --headless --path . -s res://gen.gd
extends SceneTree

const OUT := "res://data"
const CELL := 32.0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var t0 := Time.get_ticks_msec()
	for cz in 3:
		for cx in 3:
			_make_cell("c_%d_%d" % [cx, cz], Vector3(cx * CELL, 0, cz * CELL), CELL, 1)
	_make_cell("large", Vector3(200, 0, 0), CELL * 2.0, 2)
	_make_place_scene()
	print("GEN|done|ms=", Time.get_ticks_msec() - t0)
	quit()

static func height(x: float, z: float) -> float:
	return 0.3 * sin(x * 0.37) + 0.25 * cos(z * 0.29)

# scale 1: 30k render tris, 10k collision tris, 256 nav polys, 256 px textures; scale 2: four times.
func _make_cell(name: String, origin: Vector3, size: float, scale: int) -> void:
	var dir := OUT + "/" + name
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var n_render := 122 * scale
	var n_coll := 71 * scale
	var n_nav := 16 * scale
	var tex_px := 256 * scale
	# separate resources form
	var texs: Array[Texture2D] = []
	for i in 4:
		var p := "%s/tex_%d.res" % [dir, i]
		ResourceSaver.save(_texture(tex_px, i, name), p)
		texs.append(ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D)
	var mesh := _render_mesh(origin, size, n_render, _material(texs))
	ResourceSaver.save(mesh, dir + "/mesh.res")
	var shape := _collision(origin, size, n_coll)
	ResourceSaver.save(shape, dir + "/collision.res")
	# the same collision cut into chunks of about 2,500 triangles (4 for a cell, 16 for the large)
	var k := 2 * scale
	var per := n_coll / k
	for cz in k:
		for cx in k:
			var cf := PackedVector3Array()
			var r_end := n_coll if cz == k - 1 else (cz + 1) * per
			var c_end := n_coll if cx == k - 1 else (cx + 1) * per
			for r in range(cz * per, r_end):
				for c in range(cx * per, c_end):
					cf.append_array([_pt(origin, size, n_coll, c, r), _pt(origin, size, n_coll, c + 1, r),
						_pt(origin, size, n_coll, c, r + 1), _pt(origin, size, n_coll, c + 1, r),
						_pt(origin, size, n_coll, c + 1, r + 1), _pt(origin, size, n_coll, c, r + 1)])
			var cs := ConcavePolygonShape3D.new()
			cs.backface_collision = true
			cs.set_faces(cf)
			ResourceSaver.save(cs, "%s/chunk_%d.res" % [dir, cz * k + cx])
	var nav := _navmesh(origin, size, n_nav)
	ResourceSaver.save(nav, dir + "/nav.res")
	# ADR-0001 shape: cell.scn holds the meshes only; textures are external files
	var root := Node3D.new()
	root.name = "Cell"
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	mi.mesh = _render_mesh(origin, size, n_render, _material(texs))
	root.add_child(mi)
	mi.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	ResourceSaver.save(ps, dir + "/cell.scn")
	root.free()
	# packed scene form: everything embedded, a StaticBody3D and a NavigationRegion3D in the scene
	var embedded: Array[Texture2D] = []
	for i in 4:
		embedded.append(_texture(tex_px, i, name))
	var full := Node3D.new()
	full.name = "CellFull"
	var mi2 := MeshInstance3D.new()
	mi2.name = "Mesh"
	mi2.mesh = _render_mesh(origin, size, n_render, _material(embedded))
	full.add_child(mi2)
	mi2.owner = full
	var body := StaticBody3D.new()
	body.name = "Body"
	full.add_child(body)
	body.owner = full
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	cs.shape = _collision(origin, size, n_coll)
	body.add_child(cs)
	cs.owner = full
	var reg := NavigationRegion3D.new()
	reg.name = "Nav"
	reg.navigation_mesh = _navmesh(origin, size, n_nav)
	full.add_child(reg)
	reg.owner = full
	var ps2 := PackedScene.new()
	ps2.pack(full)
	ResourceSaver.save(ps2, dir + "/full.scn")
	full.free()
	print("GEN|cell=", name, "|render_tris=", n_render * n_render * 2, "|coll_tris=", n_coll * n_coll * 2,
		"|nav_polys=", n_nav * n_nav, "|tex_px=", tex_px)

func _texture(px: int, i: int, seed_name: String) -> Texture2D:
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	var h := hash(seed_name) + i * 7919
	for y in px:
		for x in px:
			var v := float((x * 31 + y * 17 + h) % 251) / 251.0
			img.set_pixel(x, y, Color(v, fmod(v * 3.1 + i * 0.2, 1.0), 1.0 - v, 1.0))
	img.generate_mipmaps()
	var err := img.compress(Image.COMPRESS_S3TC)
	if err != OK:
		print("GEN|warn|s3tc compress failed ", err)
	return ImageTexture.create_from_image(img)

func _material(texs: Array[Texture2D]) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = texs[0]
	m.normal_enabled = true
	m.normal_texture = texs[1]
	m.roughness_texture = texs[2]
	m.ao_enabled = true
	m.ao_texture = texs[3]
	m.vertex_color_use_as_albedo = true
	return m

# A height grid of n x n quads, split in three surfaces of rows, with normals, UV, colour and
# CUSTOM0 as RGBA float, indexed. Vertices are local to the cell's origin.
func _render_mesh(origin: Vector3, size: float, n: int, mat: Material) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var rows_per := ceili(n / 3.0)
	for s in 3:
		var r0 := s * rows_per
		var r1 := mini(n, r0 + rows_per)
		var v := PackedVector3Array(); var nr := PackedVector3Array(); var uv := PackedVector2Array()
		var col := PackedColorArray(); var cu := PackedFloat32Array(); var idx := PackedInt32Array()
		var w := n + 1
		for r in range(r0, r1 + 1):
			for c in w:
				var lx := size * c / n
				var lz := size * r / n
				var y := height(origin.x + lx, origin.z + lz)
				v.append(Vector3(lx, y, lz))
				nr.append(Vector3(0, 1, 0))
				uv.append(Vector2(lx / 4.0, lz / 4.0))
				col.append(Color(0.8, 0.7, 0.6, 0.5))
				cu.append_array([0.5, 0.3, 0.3, 0.35])
		for r in r1 - r0:
			for c in n:
				var a := r * w + c
				idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nr
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_COLOR] = col
		arr[Mesh.ARRAY_CUSTOM0] = cu
		arr[Mesh.ARRAY_INDEX] = idx
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {},
			Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		mesh.surface_set_material(s, mat)
	return mesh

# Collision trimesh in the cell's local frame (the body carries the origin), backface collision on.
func _collision(origin: Vector3, size: float, n: int) -> ConcavePolygonShape3D:
	var f := PackedVector3Array()
	for r in n:
		for c in n:
			var p00 := _pt(origin, size, n, c, r)
			var p10 := _pt(origin, size, n, c + 1, r)
			var p01 := _pt(origin, size, n, c, r + 1)
			var p11 := _pt(origin, size, n, c + 1, r + 1)
			f.append_array([p00, p10, p01, p10, p11, p01])
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(f)
	return s

func _pt(origin: Vector3, size: float, n: int, c: int, r: int) -> Vector3:
	var lx := size * c / n
	var lz := size * r / n
	return Vector3(lx, height(origin.x + lx, origin.z + lz), lz)

# n x n quads as navigation polygons, in the cell's local frame; border vertices are shared
# with the neighbour's (same world positions), so edges meet.
func _navmesh(origin: Vector3, size: float, n: int) -> NavigationMesh:
	var nm := NavigationMesh.new()
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	var verts := PackedVector3Array()
	var w := n + 1
	for r in w:
		for c in w:
			verts.append(_pt(origin, size, n, c, r))
	nm.vertices = verts
	for r in n:
		for c in n:
			var a := r * w + c
			# clockwise seen from above (+y): a, a+w, a+w+1, a+1 is counter-clockwise in x/z
			nm.add_polygon(PackedInt32Array([a, a + 1, a + w + 1, a + w]))
	return nm

# A place scene that instances the nine full.scn files (nine external dependencies).
func _make_place_scene() -> void:
	var root := Node3D.new()
	root.name = "Place"
	for cz in 3:
		for cx in 3:
			var ps := ResourceLoader.load("%s/c_%d_%d/full.scn" % [OUT, cx, cz]) as PackedScene
			var inst := ps.instantiate() as Node3D
			inst.position = Vector3(cx * CELL, 0, cz * CELL)
			root.add_child(inst)
			inst.owner = root
	var place := PackedScene.new()
	place.pack(root)
	ResourceSaver.save(place, OUT + "/place_all.scn")
	root.free()
