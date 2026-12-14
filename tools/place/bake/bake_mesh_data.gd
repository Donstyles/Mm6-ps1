## The bake's welded and cut triangles as saved beside the manifest (place pipeline story 007):
## what two bakes of the same sources are compared by, and what later steps' checks read. A bake
## tool's file, never read by the game (`assets/baked/<place>/bake_mesh.res`, git-ignored).
##
## Example: `(load(path) as BakeMeshData).corners.size() / 3` is the triangle count.
class_name BakeMeshData
extends Resource

## Every vertex, by id (`BakeMesh.positions`).
@export var positions: PackedVector3Array = PackedVector3Array()
## Three vertex ids per triangle.
@export var corners: PackedInt32Array = PackedInt32Array()
## Each triangle's builder triangle.
@export var sources: PackedInt32Array = PackedInt32Array()
## Each triangle's cell, x and z, two entries a triangle (ADR-0001 Decision 6, step 9).
@export var cells: PackedInt32Array = PackedInt32Array()
## Each corner's share of sun `s` (story 008).
@export var shares: PackedFloat32Array = PackedFloat32Array()
## Each corner's baked light, linear (story 008).
@export var lights: PackedColorArray = PackedColorArray()
## Each corner's haze colour (story 010).
@export var hazes: PackedColorArray = PackedColorArray()
## Each corner's `sun_keep` (story 079).
@export var keeps: PackedColorArray = PackedColorArray()


## Returns the data of `mesh`, with each triangle's cell for squares of `cell_size`.
static func of(mesh: BakeMesh, cell_size: float) -> BakeMeshData:
	var data: BakeMeshData = BakeMeshData.new()
	data.positions = mesh.positions.duplicate()
	data.corners = mesh.corners.duplicate()
	data.sources = mesh.sources.duplicate()
	data.shares = mesh.corner_share.duplicate()
	data.hazes = mesh.corner_haze.duplicate()
	data.keeps = mesh.corner_keep.duplicate()
	for i: int in mesh.corner_share.size():
		data.lights.append(mesh.corner_light(i))
	for t: int in mesh.triangle_count():
		var cell: Vector2i = PlaceCellCut.cell_of(mesh, t, cell_size)
		data.cells.append(cell.x)
		data.cells.append(cell.y)
	return data
