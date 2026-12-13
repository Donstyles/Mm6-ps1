## Stage 10 stand-in for `WorldQuery` (ADR-0005 amendment (2); boot story 014): every query reports
## no hit. Holds nothing. Replaced by `PhysicsWorldQuery` from the world-queries-and-navigation
## epic, which deletes this file.
class_name NoWorldQuery
extends WorldQuery


## Reports no hit.
func ray(from: Vector3, _to: Vector3, _mask: int, out: RayHit) -> bool:
	out.hit = false
	out.point = from
	out.fraction = 0.0
	return false
