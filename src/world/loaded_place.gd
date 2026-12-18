## The ledger of the held place (ADR-0008 Decision 6, Guidelines 2 and 12, Key Interfaces
## `LoadedPlace`): per cell its chunk bodies and the shapes they use, its regions and its scene
## node and its pieces' mesh instance RIDs (place-pipeline story 076); per part its body, shape
## and picture. Every RID is entered in the call that makes it and
## leaves in the call that frees it. Made once at Boot stage 7, refilled for every place and never
## replaced; written by World structure and its jobs only, read through its four views, which are
## made once with it and follow whichever place is held.
##
## `free_all` frees in Decision 6's order: every cell `NOT_LOADED` in `CellStates`; per cell, per
## body `free_rid` and then its shape dropped; per region `free_rid`; per part `remove_part`
## through the `PartRegistrar`, then its body freed and its shape dropped; any scratch space left
## (its bodies are freed by then); the `Place` node removed
## and `free()`d (never queued); the record cleared. A shape is held here for as long as its body
## lives (P2: a body whose only shape reference went lost its collision silently).
##
## Not thread-safe: every call on the main thread, like every server call (ADR-0008 Guidelines).
## The views allocate nothing per call; the entry calls allocate (inside the place tasks only).
##
## Usage:
## [codeblock]
## var ledger: LoadedPlace = LoadedPlace.new()                       # Boot stage 7, once
## var kinds: GroundKinds = ledger.ground_view()                      # handed out, kept
## ledger.hold(&"gate_court", manifest, place_node)                  # LoadPlaceTask.begin()
## ledger.add_body("0_0", body, shape, chunk)                        # CellJob, in the call that makes it
## ledger.add_region("0_0", 0, region, NavigationServer3D.map_get_iteration_id(map))
## ledger.add_part(part, part_body, part_shape, null)                 # PartJob
## ledger.done = true                                                # LoadPlaceTask DONE
## ledger.free_all(cells, registry.registrar())                     # free_held
## [/codeblock]
class_name LoadedPlace
extends RefCounted

## The held place's name; `&""` when none is held. Set by `hold`.
var place_name: StringName:
	get:
		return _held.place_name

## The held `Place` node; null when none is held. Set by `hold`.
var place_node: Node3D:
	get:
		return _held.place_node

## The load reached `DONE` (the store was told). Set by `LoadPlaceTask`; cleared by `free_all`.
var done: bool:
	get:
		return _held.done
	set(value):
		_held.done = value

## ADR-0008 Decision 4's played flag, set by World structure; cleared by `free_all`.
var played: bool:
	get:
		return _held.played
	set(value):
		_held.played = value

var _held: HeldPlace = HeldPlace.new()
var _ground: GroundKinds
var _lights: ChunkLightView
var _render: LedgerRenderView
var _sounds: RoomSounds
# The held place's pieces (ADR-0020 Key Interfaces), refilled by `hold` and `free_all`.
var _pieces: PieceTable = PieceTable.new()
# Cell id to its entry, and the ids in entry order.
var _cells: Dictionary[String, _Cell] = {}
var _cell_order: PackedStringArray = PackedStringArray()
var _parts: Array[_Part] = []
var _spaces: Array[RID] = []
var _rid_count: int = 0
# The tests' seam: when set, `free_all` appends one line per free (criterion 1 of story 005).
var _free_log: Array[String] = []
var _logging: bool = false


func _init() -> void:
	_ground = GroundKinds.new(_held)
	_lights = ChunkLightView.new(_held)
	_render = LedgerRenderView.new(_held)
	_sounds = RoomSounds.new(_held, _render)


## Holds `manifest` as the place `name_value`, whose `Place` node is `node` (null in tests that
## build no node): not done, not played, no entry yet. Called by `LoadPlaceTask.begin()` with no
## place held (after `free_all`).
func hold(name_value: StringName, manifest: PlaceManifest, node: Node3D) -> void:
	_held.hold(name_value, manifest, node)
	_pieces.refill(manifest)


## Records the held place's sky (place pipeline story 037): the picture and softness `LoadPlaceTask`
## read from the manifest's `sky_path`. The render view answers it once the load is `DONE`; it is
## forgotten by `free_all` and by the next `hold`. Does nothing with no place held.
##
## Example:
## [codeblock]
## ledger.set_sky(PlaceSky.read(scene))
## [/codeblock]
func set_sky(sky: PlaceSky) -> void:
	if _held.is_held():
		_held.sky = sky


## Records the held place's far forms (place pipeline story 038): the scene of far layers
## `LoadPlaceTask` took from the manifest's `far_path`. The render view answers it once the load is
## `DONE`; it is forgotten by `free_all` and by the next `hold`. Does nothing with no place held.
##
## Example:
## [codeblock]
## ledger.set_far_forms(files.take(manifest.far_path) as PackedScene)
## [/codeblock]
func set_far_forms(scene: PackedScene) -> void:
	if _held.is_held():
		_held.far_forms = scene


## Enters chunk body `body` of cell `cell_id`, made with `shape` (held until the body is freed) for
## `chunk` (its face table and light). Makes the chunk's `ChunkLight` once, from the shape's faces
## and the body's transform at this call. Cells are kept in the order of their first entry.
func add_body(cell_id: String, body: RID, shape: Shape3D, chunk: CellChunk) -> void:
	var cell: _Cell = _cell(cell_id)
	cell.bodies.append(body)
	cell.shapes.append(shape)
	cell.chunks.append(chunk)
	_rid_count += 1
	_held.chunk_of[body] = chunk
	var light: ChunkLight = ChunkLight.new()
	var concave: ConcavePolygonShape3D = shape as ConcavePolygonShape3D
	if concave != null:
		light.faces = concave.get_faces()
	if chunk != null:
		light.face_light = chunk.face_light
	var xform: Transform3D = PhysicsServer3D.body_get_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM)
	light.to_local = xform.affine_inverse()
	_held.light_of[body] = light


## Enters `region`, cell `cell_id`'s navigation region for `size_class`, with the class map's
## iteration id read when it was added (ADR-0008 Decision 5: ready once the map moves past it).
func add_region(cell_id: String, size_class: int, region: RID, iteration_id: int) -> void:
	var cell: _Cell = _cell(cell_id)
	cell.regions.append(region)
	cell.region_classes.append(size_class)
	cell.iteration_ids.append(iteration_id)
	_rid_count += 1


## Enters cell `cell_id`'s scene node (freed with the `Place` node, or alone when it is not under
## it).
func add_scene(cell_id: String, scene: Node3D) -> void:
	_cell(cell_id).scene = scene
	_held.record_cell_meshes(cell_id, scene)


## Enters `part`'s body (made with `shape`, held until the body is freed) and its picture (null
## when the picture comes later: `set_part_picture`). Keeps the part's kind tables for
## `GroundKinds`.
func add_part(part: PlacePart, body: RID, shape: Shape3D, picture: Node3D) -> void:
	var entry: _Part = _Part.new()
	entry.part = part
	entry.body = body
	entry.shape = shape
	entry.picture = picture
	_parts.append(entry)
	_rid_count += 1
	_held.part_of_body[body] = part
	if picture != null:
		_held.record_part_picture(part.id, picture)


## Enters the picture of the part entered as `part_id`; does nothing for a part not entered.
func set_part_picture(part_id: StringName, picture: Node3D) -> void:
	var entry: _Part = _part(part_id)
	if entry != null:
		entry.picture = picture
		_held.record_part_picture(part_id, picture)


## Enters `space`, a scratch physics space made with `space_create()` for this load's builds
## (ADR-0008 Decision 6: every scratch space is in the ledger). Freed by `free_space` once its
## bodies have moved out, or by `free_all` after every body.
func add_space(space: RID) -> void:
	_spaces.append(space)
	_rid_count += 1


## Frees scratch space `space` entered with `add_space`; does nothing for one not entered. Every
## body built in it must have moved to the world space or been freed first (a space freed with
## bodies in it crashes Jolt, probed on 4.7.2).
func free_space(space: RID) -> void:
	var at: int = _spaces.find(space)
	if at < 0:
		return
	_spaces.remove_at(at)
	PhysicsServer3D.free_rid(space)
	_rid_count -= 1
	_log("free_space")


## Frees cell `cell_id` alone, as `free_all` frees a cell (every body, then its shape dropped; its
## regions; its scene node), and forgets it; does nothing for a cell not entered. For an abandoned
## load's half-made cells (ADR-0008 Decision 4): the caller sets the cell `NOT_LOADED` and clears
## any class map entry. Its bodies may still be in the scratch space: freed before that space.
func free_cell(cell_id: String) -> void:
	var cell: _Cell = _cells.get(cell_id, null)
	if cell == null:
		return
	for n: int in cell.bodies.size():
		PhysicsServer3D.free_rid(cell.bodies[n])
		_rid_count -= 1
		_held.chunk_of.erase(cell.bodies[n])
		_held.light_of.erase(cell.bodies[n])
		_log("free_body %s %d" % [cell_id, n])
		cell.shapes[n] = null
		_log("drop_shape %s %d" % [cell_id, n])
	for at: int in cell.regions.size():
		NavigationServer3D.free_rid(cell.regions[at])
		_rid_count -= 1
		_log("free_region %s %d" % [cell_id, cell.region_classes[at]])
	if is_instance_valid(cell.scene):
		_free_node(cell.scene)
	_cells.erase(cell_id)
	_cell_order.remove_at(_cell_order.find(cell_id))


## Frees the part entered as `part_id` alone, as `free_all` frees a part (`remove_part` through
## `parts` when it is not null, the body, then its shape dropped, its picture), and forgets it; does
## nothing for a part not entered. For an abandoned load's part body still out of the world.
func free_part(part_id: StringName, parts: PartRegistrar) -> void:
	var entry: _Part = _part(part_id)
	if entry == null:
		return
	if parts != null:
		parts.remove_part(entry.part.id)
	PhysicsServer3D.free_rid(entry.body)
	_rid_count -= 1
	_held.part_of_body.erase(entry.body)
	_log("free_body %s" % entry.part.id)
	entry.shape = null
	_log("drop_shape %s" % entry.part.id)
	if is_instance_valid(entry.picture):
		_free_node(entry.picture)
	_parts.erase(entry)


## The held place's manifest from `hold` on, done or not; null when none is held. For World
## structure and its tasks (the render bridge reads `render_view().manifest()`).
func held_manifest() -> PlaceManifest:
	return _held.manifest


## The cells entered, in entry order (a new array: not for a hot path).
func cell_ids() -> PackedStringArray:
	return _cell_order.duplicate()


## The bodies, regions and scratch spaces entered and not freed (ADR-0008's `live_rid_count`).
func rid_count() -> int:
	return _rid_count


## Cell `cell_id`'s chunk bodies in entry order; empty for a cell not entered (a new array).
func bodies_of(cell_id: String) -> Array[RID]:
	var cell: _Cell = _cells.get(cell_id, null)
	if cell == null:
		return [] as Array[RID]
	return cell.bodies.duplicate()


## The chunk record `body` was entered with; null when `body` is not a chunk of the held place.
func chunk_of(body: RID) -> CellChunk:
	return _held.chunk_of.get(body, null)


## Cell `cell_id`'s scene node; null when none was entered.
func scene_of(cell_id: String) -> Node3D:
	var cell: _Cell = _cells.get(cell_id, null)
	return cell.scene if cell != null else null


## Cell `cell_id`'s region for `size_class`; `RID()` when none was entered.
func region_of(cell_id: String, size_class: int) -> RID:
	var cell: _Cell = _cells.get(cell_id, null)
	if cell == null:
		return RID()
	var at: int = cell.region_classes.find(size_class)
	return cell.regions[at] if at >= 0 else RID()


## The iteration id recorded with cell `cell_id`'s region for `size_class`; -1 when none.
func iteration_id_of(cell_id: String, size_class: int) -> int:
	var cell: _Cell = _cells.get(cell_id, null)
	if cell == null:
		return -1
	var at: int = cell.region_classes.find(size_class)
	return cell.iteration_ids[at] if at >= 0 else -1


## The largest iteration id recorded for any region of `size_class`; -1 when the held place has no
## region of that class (its map then counts as synced at once, ADR-0008 Decision 4 step 3).
func largest_iteration_id(size_class: int) -> int:
	var largest: int = -1
	for cell_id: String in _cell_order:
		var cell: _Cell = _cells[cell_id]
		for at: int in cell.region_classes.size():
			if cell.region_classes[at] == size_class:
				largest = maxi(largest, cell.iteration_ids[at])
	return largest


## How many parts are entered.
func part_count() -> int:
	return _parts.size()


## The body of the part entered as `part_id`; `RID()` when none.
func part_body(part_id: StringName) -> RID:
	var entry: _Part = _part(part_id)
	return entry.body if entry != null else RID()


## The picture of the part entered as `part_id`; null when none.
func part_picture(part_id: StringName) -> Node3D:
	var entry: _Part = _part(part_id)
	return entry.picture if entry != null else null


## The read-only view handed to `PhysicsWorldQuery`; the same object for the ledger's life.
func ground_view() -> GroundKinds:
	return _ground


## The read-only view handed to App for Sound's `ListenerView` (ADR-0012); same lifetime.
func room_sound_view() -> RoomSounds:
	return _sounds


## The read-only view for ADR-0014's `GroundLightSource` adapter; same lifetime.
func chunk_light_view() -> ChunkLightView:
	return _lights


## The read-only view for ADR-0002's render bridge (Boot stage 10 (b)); same lifetime.
func render_view() -> PlaceRenderView:
	return _render


## The held place's pieces, read-only (ADR-0008 amendment 2026-12-14; place pipeline story 076):
## the one `PieceTable`, made with the ledger, refilled by `hold` and emptied by `free_all`, handed
## to the render bridge and Creature behaviour as its base. Example:
## `var piece: int = ledger.piece_view().piece_at(feet)`.
func piece_view() -> PieceView:
	return _pieces


## Tests only: from now on `free_all` appends one line per step to `log` (`free_body <cell> <n>`,
## `drop_shape <cell> <n>`, `free_region <cell> <class>`, `free_body <part>`, `drop_shape <part>`,
## `free_space`, `free_place`), so a test can see each body freed before its shape is dropped.
func record_free_order(log: Array[String]) -> void:
	_free_log = log
	_logging = true


## Frees everything the ledger holds, in Decision 6's order (see the class comment), and clears the
## record; the views then answer as with no place held. `cells` (may be null) has every cell
## cleared first; `parts` (may be null) takes every part out. Safe to call with nothing held.
func free_all(cells: CellStates, parts: PartRegistrar) -> void:
	if cells != null:
		cells.clear_all()
	for cell_id: String in _cell_order:
		var cell: _Cell = _cells[cell_id]
		for n: int in cell.bodies.size():
			PhysicsServer3D.free_rid(cell.bodies[n])
			_rid_count -= 1
			_log("free_body %s %d" % [cell_id, n])
			cell.shapes[n] = null
			_log("drop_shape %s %d" % [cell_id, n])
	for cell_id: String in _cell_order:
		var cell: _Cell = _cells[cell_id]
		for at: int in cell.regions.size():
			NavigationServer3D.free_rid(cell.regions[at])
			_rid_count -= 1
			_log("free_region %s %d" % [cell_id, cell.region_classes[at]])
	for entry: _Part in _parts:
		if parts != null:
			parts.remove_part(entry.part.id)
		PhysicsServer3D.free_rid(entry.body)
		_rid_count -= 1
		_log("free_body %s" % entry.part.id)
		entry.shape = null
		_log("drop_shape %s" % entry.part.id)
	for space: RID in _spaces:
		PhysicsServer3D.free_rid(space)
		_rid_count -= 1
		_log("free_space")
	_spaces.clear()
	# A node already freed is never assigned to a typed variable (4.7 reports that as an error).
	if is_instance_valid(_held.place_node):
		_free_node(_held.place_node)
		_log("free_place")
	for cell_id: String in _cell_order:
		if is_instance_valid(_cells[cell_id].scene):
			_free_node(_cells[cell_id].scene)
	for entry: _Part in _parts:
		if is_instance_valid(entry.picture):
			_free_node(entry.picture)
	_cells.clear()
	_cell_order.clear()
	_parts.clear()
	_pieces.refill(null)
	_held.clear()


func _cell(cell_id: String) -> _Cell:
	var cell: _Cell = _cells.get(cell_id, null)
	if cell == null:
		cell = _Cell.new()
		_cells[cell_id] = cell
		_cell_order.append(cell_id)
	return cell


func _part(part_id: StringName) -> _Part:
	for entry: _Part in _parts:
		if entry.part != null and entry.part.id == part_id:
			return entry
	return null


func _log(line: String) -> void:
	if _logging:
		_free_log.append(line)


# Removed from its parent, then freed at once (ADR-0008 Decision 6: `free()`, never queued).
static func _free_node(node: Node) -> void:
	var parent: Node = node.get_parent()
	if parent != null:
		parent.remove_child(node)
	node.free()


class _Cell:
	extends RefCounted
	var bodies: Array[RID] = []
	var shapes: Array[Shape3D] = []
	var chunks: Array[CellChunk] = []
	var regions: Array[RID] = []
	var region_classes: PackedInt32Array = PackedInt32Array()
	var iteration_ids: PackedInt64Array = PackedInt64Array()
	var scene: Node3D = null


class _Part:
	extends RefCounted
	var part: PlacePart = null
	var body: RID = RID()
	var shape: Shape3D = null
	var picture: Node3D = null
