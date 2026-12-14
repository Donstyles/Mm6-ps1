## Stage 10 stand-in for `WorldQuery` (ADR-0005 amendment (2); boot story 014): every query reports
## no hit, every cell is QUERYABLE and there is no fall-out height. Holds nothing. Replaced by
## `PhysicsWorldQuery` from the world-queries-and-navigation epic (story 014), which deletes this
## file.
class_name NoWorldQuery
extends WorldQuery


## Reports no hit.
func ray(from: Vector3, _to: Vector3, _mask: int, out: RayHit) -> bool:
	out.hit = false
	out.point = from
	out.fraction = 0.0
	return false


## Reports no hit: the whole motion is safe.
func sweep(feet: Vector3, motion: Vector3, _radius: float, _height: float, _mask: int,
		_exclude_part: StringName, out: SweepHit) -> bool:
	out.hit = false
	out.fraction = 1.0
	out.point = feet + motion
	out.part_id = &""
	return false


## Reports no hit: the whole rise is safe.
func up_cast_fraction(_feet: Vector3, _rise: float, _radius: float, _height: float,
		_mask: int) -> float:
	return 1.0


## Reports no overlap and no part.
func overlap(_feet: Vector3, _radius: float, _height: float, _mask: int,
		out_parts: Array[StringName]) -> bool:
	out_parts.clear()
	return false


## Reports no ground.
func ground_at(at: Vector3, _top: float, _bottom: float, _gap_radius: float,
		_along: Vector3, out: GroundHit) -> bool:
	out.found = false
	out.point = at
	out.by_gap = false
	return false


## Every cell is queryable.
func cell_state(_at: Vector3) -> WorldQuery.CellState:
	return WorldQuery.CellState.QUERYABLE


## No place is loaded.
func fall_out_height() -> float:
	return -INF
