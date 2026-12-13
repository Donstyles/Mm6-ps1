## One body-size class navigation is baked for (ADR-0001 Decision 15; ADR-0010 Decision 12). The
## manifest holds a copy of `world_nav_classes.json`, checked against it at Boot (ADR-0008
## Decision 11) with `same_list`.
##
## Example: `NavClass.same_list(manifest.nav_classes, classes_from_data)` is false when the bake is
## stale.
class_name NavClass
extends Resource

## The class's name, such as `&"small"`.
@export var name: StringName = &""
## The agent's radius in metres.
@export var agent_radius: float = 0.0
## The agent's height in metres.
@export var agent_height: float = 0.0
## The highest step the agent climbs, in metres.
@export var agent_max_climb: float = 0.0
## The steepest slope the agent walks, in degrees.
@export var agent_max_slope: float = 0.0


## Returns true only when `a` and `b` hold the same classes in the same order: each pair with the
## same name and the same four figures, compared exactly.
static func same_list(a: Array[NavClass], b: Array[NavClass]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		var x: NavClass = a[i]
		var y: NavClass = b[i]
		if x == null or y == null:
			if x != y:
				return false
			continue
		if x.name != y.name or x.agent_radius != y.agent_radius \
				or x.agent_height != y.agent_height or x.agent_max_climb != y.agent_max_climb \
				or x.agent_max_slope != y.agent_max_slope:
			return false
	return true
