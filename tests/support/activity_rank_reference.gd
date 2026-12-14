## The ranking of `ActivityRules.rank` as stories 101 to 109 shipped it (an in-place heap sort over
## a seven-key comparison), kept as a test-side reference for creature behaviour story 110: the
## packed-key rank must give this order on every fixture. Not used by game code. Loaded by path
## (no class name), so the global class cache is untouched.
##
## Example:
## [codeblock]
## const RankReference: GDScript = preload("res://tests/support/activity_rank_reference.gd")
## var expected: PackedInt32Array = RankReference.order_of(rows, count)
## [/codeblock]
extends RefCounted


## The reference order of the first `count` rows of `rows` (-1: all), best first.
static func order_of(rows: ActivityRows, count: int = -1) -> PackedInt32Array:
	if count < 0:
		count = rows.size()
	var order: PackedInt32Array = PackedInt32Array()
	order.resize(count)
	rank(rows, order, count)
	return order


## Today's (story 109's) `ActivityRules.rank`, word for word: keys not quiet first; then
## candidates; then the first band; then route cost, least first; then straight distance, nearest
## first; then placement number, lowest first; then index.
static func rank(rows: ActivityRows, out_order: PackedInt32Array, count: int = -1) -> void:
	if count < 0:
		count = rows.size()
		if out_order.size() != count:
			out_order.resize(count)
	elif out_order.size() < count:
		out_order.resize(count)
	for i: int in count:
		out_order[i] = i
	var start: int = count / 2 - 1
	while start >= 0:
		_sift(rows, out_order, start, count)
		start -= 1
	var last: int = count - 1
	while last > 0:
		var top: int = out_order[0]
		out_order[0] = out_order[last]
		out_order[last] = top
		_sift(rows, out_order, 0, last)
		last -= 1


## True when row `a` ranks before row `b` (today's seven keys).
static func before(rows: ActivityRows, a: int, b: int) -> bool:
	if rows.quiet[a] != rows.quiet[b]:
		return rows.quiet[a] < rows.quiet[b]
	if rows.candidate[a] != rows.candidate[b]:
		return rows.candidate[a] > rows.candidate[b]
	if rows.first_band[a] != rows.first_band[b]:
		return rows.first_band[a] > rows.first_band[b]
	if rows.route_cost[a] != rows.route_cost[b]:
		return rows.route_cost[a] < rows.route_cost[b]
	if rows.distance[a] != rows.distance[b]:
		return rows.distance[a] < rows.distance[b]
	if rows.placement[a] != rows.placement[b]:
		return rows.placement[a] < rows.placement[b]
	return a < b


static func _sift(rows: ActivityRows, order: PackedInt32Array, root: int, count: int) -> void:
	var at: int = root
	while true:
		var child: int = 2 * at + 1
		if child >= count:
			return
		if child + 1 < count and before(rows, order[child], order[child + 1]):
			child += 1
		if not before(rows, order[at], order[child]):
			return
		var held: int = order[at]
		order[at] = order[child]
		order[child] = held
		at = child
