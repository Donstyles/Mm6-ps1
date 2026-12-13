## The bake's room work (ADR-0001 Decision 12; ADR-0002 Decision 12 and Validation Criterion 21 (e)):
## every lit triangle's room against the game's own `RoomAt`, every lit vertex against its room's
## boxes grown by `room_box_slack`, overlaps between rooms, and each cell's room extents.
##
## **The check.** A lit (grounded) triangle's middle, moved `room_nudge` along its normal, is looked
## up with `RoomAt.in_cell` in the cell's extents, so a wall built once from each side is tested in
## the room it faces. Another room is an error naming the builder call and both rooms; no room is
## a warning. Each vertex, moved `room_nudge` toward the middle and along the normal, must lie in
## one of its room's boxes grown by `room_box_slack`; one past them is a warning naming the call,
## the vertex and the room. Each call is named once per kind of fault.
##
## Example: `PlaceRooms.check(tris, rooms, parts, 64.0, 0.5, 0.05, errors, warnings)`.
class_name PlaceRooms
extends RefCounted


## Checks every lit triangle of `triangles` against `rooms` as described above, cells being
## `cell_size` squares; appends to `errors` and `warnings`.
static func check(triangles: Array[BuilderTriangle], rooms: Array[RoomInfo], parts: Array[PlacePart],
		cell_size: float, slack: float, nudge: float, errors: PackedStringArray, warnings: PackedStringArray) -> void:
	var extents: Dictionary[Vector2i, CellRooms] = {}
	var named: Dictionary[String, bool] = {}
	for t: BuilderTriangle in triangles:
		if t.room < 0 or t.room >= rooms.size() or not PlaceShaderTable.is_grounded(t.shader):
			continue
		var label: String = _label(t, parts)
		var n: Vector3 = t.facing()
		var middle: Vector3 = t.middle()
		var probe: Vector3 = middle + n * nudge
		var key: Vector2i = Vector2i(floori(probe.x / cell_size), floori(probe.z / cell_size))
		if not extents.has(key):
			extents[key] = cell_rooms(rooms, Rect2(key.x * cell_size, key.y * cell_size, cell_size, cell_size))
		var found: int = RoomAt.in_cell(extents[key], probe)
		if found < 0 and not named.has(label + "/none"):
			named[label + "/none"] = true
			warnings.append("rooms: %s: a lit triangle under room '%s' has its middle %s in no room by room_at"
					% [label, rooms[t.room].name, PlaceBuilder.point_text(probe)])
		elif found >= 0 and found != t.room and not named.has(label + "/other"):
			named[label + "/other"] = true
			errors.append("rooms: %s: a lit triangle built under room '%s' has its middle %s in room '%s' by room_at"
					% [label, rooms[t.room].name, PlaceBuilder.point_text(probe), rooms[found].name])
		if named.has(label + "/past") or not t.offsets.is_empty():
			continue
		for corner: Vector3 in [t.a, t.b, t.c]:
			var moved: Vector3 = corner + (middle - corner).normalized() * nudge + n * nudge
			if not _in_grown(rooms[t.room], moved, slack):
				named[label + "/past"] = true
				warnings.append("rooms: %s: vertex %s, moved in to %s, lies past room '%s''s boxes grown by room_box_slack %.2f m"
						% [label, PlaceBuilder.point_text(corner), PlaceBuilder.point_text(moved), rooms[t.room].name, slack])
				break


## Returns one line for each pair of rooms, neither the open air, whose boxes overlap by more than
## `warn` cubic metres (`room_overlap_warn`).
static func overlaps(rooms: Array[RoomInfo], warn: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for i: int in rooms.size():
		for j: int in range(i + 1, rooms.size()):
			if rooms[i].open_air or rooms[j].open_air:
				continue
			var volume: float = 0.0
			for a: AABB in rooms[i].boxes:
				for b: AABB in rooms[j].boxes:
					var both: AABB = a.intersection(b)
					volume += both.size.x * both.size.y * both.size.z
			if volume > warn:
				out.append("rooms: rooms '%s' and '%s' overlap by %.2f m3, over room_overlap_warn %.2f m3"
						% [rooms[i].name, rooms[j].name, volume, warn])
	return out


## Returns the room extents of the cell whose square is `square` (x and z): the one room when only
## one room's boxes touch the square and one of them covers it, else every touching box clipped to
## the square (other rooms in declared order, the open air last) and the 8 m column index.
static func cell_rooms(rooms: Array[RoomInfo], square: Rect2) -> CellRooms:
	var out: CellRooms = CellRooms.new()
	var order: Array[int] = []
	var open_air: Array[int] = []
	for r: int in rooms.size():
		var touches: bool = false
		for box: AABB in rooms[r].boxes:
			touches = touches or _flat(box).intersects(square)
		if touches:
			(open_air if rooms[r].open_air else order).append(r)
	order.append_array(open_air)
	if order.size() == 1:
		for box: AABB in rooms[order[0]].boxes:
			if _flat(box).encloses(square):
				out.single_room = order[0]
				return out
	for r: int in order:
		for box: AABB in rooms[r].boxes:
			var flat: Rect2 = _flat(box).intersection(square)
			if flat.size.x <= 0.0 or flat.size.y <= 0.0:
				continue
			out.boxes.append(AABB(Vector3(flat.position.x, box.position.y, flat.position.y),
					Vector3(flat.size.x, box.size.y, flat.size.y)))
			out.box_rooms.append(r)
	out.column_origin = square.position
	out.column_count = Vector2i(maxi(1, ceili(square.size.x / RoomAt.COLUMN)), maxi(1, ceili(square.size.y / RoomAt.COLUMN)))
	for cz: int in out.column_count.y:
		for cx: int in out.column_count.x:
			out.column_starts.append(out.column_boxes.size())
			var lo: Vector2 = square.position + Vector2(cx, cz) * RoomAt.COLUMN
			var hi: Vector2 = lo + Vector2(RoomAt.COLUMN, RoomAt.COLUMN)
			for b: int in out.boxes.size():
				var box: AABB = out.boxes[b]
				if box.position.x <= hi.x and box.end.x >= lo.x and box.position.z <= hi.y and box.end.z >= lo.y:
					out.column_boxes.append(b)
	out.column_starts.append(out.column_boxes.size())
	return out


static func _flat(box: AABB) -> Rect2:
	return Rect2(box.position.x, box.position.z, box.size.x, box.size.z)


static func _in_grown(room: RoomInfo, point: Vector3, slack: float) -> bool:
	for box: AABB in room.boxes:
		if box.grow(slack).has_point(point):
			return true
	return false


static func _label(t: BuilderTriangle, parts: Array[PlacePart]) -> String:
	if t.part >= 0 and t.part < parts.size():
		return "%s (part '%s')" % [t.call_label(), parts[t.part].id]
	return t.call_label()
