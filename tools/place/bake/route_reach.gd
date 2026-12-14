## The bake's report line on route reach and the activity job's frames (place pipeline story 081;
## ADR-0020 Decision 6 and amendment 2026-12-14 (b), "Its latency is reported, not assumed";
## creature-behaviour story 106 ruling 3). An observation for the level designer: warnings, never
## failures.
##
## For each size class, the most pieces any one piece reaches within `route_reach_max` over the
## class's route graph, the first piece (lowest number) that reaches them, and the frames a job from
## it takes at `activity_settle_max`, `ceil(pieces / activity_settle_max)`; a warning when those
## frames pass `activity_job_frames_warn`, naming the place, the class, the piece and the frames.
## One more line gives the worst piece's sum over every class, since one job searches every class
## with living creatures (creature-behaviour story 107); it is never warned (story 081 lead ruling 1).
##
## The search is the activity job's own, `ActivitySearch`: a bounded Dijkstra over the graph
## reversed (creature to party), run from every piece as the party's piece, so a piece "reaches" the
## pieces whose creatures could walk to it. Every gate is read as open, the most a job can settle.
## Its cost is one search a piece and class: at ADR-0020's `place_pieces_max` (4,096) that is the
## step's cost to watch, seen in the report's per-step seconds (story 080).
##
## The graph is handed in as story 069 plans to write it: per class, CSR arrays of the edges leaving
## each piece (`offsets` of `pieces + 1`, `targets`, `costs` in metres); gates are not needed.
##
## Example:
## [codeblock]
## var reach := PlaceRouteReach.measure(place, names, pieces, offsets, targets, costs, knobs)
## reach.report_into(context.report)
## [/codeblock]
class_name PlaceRouteReach
extends RefCounted

## The class names, in class order.
var class_names: PackedStringArray = PackedStringArray()
## Per class: the most pieces one piece reaches within `route_reach_max` (itself included).
var most: PackedInt32Array = PackedInt32Array()
## Per class: the first piece that reaches `most`; -1 with no pieces.
var piece: PackedInt32Array = PackedInt32Array()
## Per class: the frames a job from that piece takes at `activity_settle_max`.
var frames: PackedInt32Array = PackedInt32Array()
## Over every class: the most pieces one piece reaches in all, its first piece, and the frames.
var all_most: int = 0
var all_piece: int = -1
var all_frames: int = 0
## The report's lines.
var lines: PackedStringArray = PackedStringArray()
## The report's warnings.
var warnings: PackedStringArray = PackedStringArray()


## Measures `place`'s classes `names` over `pieces` pieces; class `k`'s graph is `offsets[k]`,
## `targets[k]` and `costs[k]` (CSR, edges leaving each piece), with `knobs`' figures.
static func measure(place: String, names: PackedStringArray, pieces: int, offsets: Array[PackedInt32Array],
		targets: Array[PackedInt32Array], costs: Array[PackedFloat32Array], knobs: PlaceReportKnobs) -> PlaceRouteReach:
	var reach: PlaceRouteReach = new()
	reach.class_names = names
	var settle_max: int = knobs.activity_settle_max
	if pieces <= 0:
		reach.lines.append("route reach: no pieces, so no class's reach is measured")
		return reach
	var graph: Graph = Graph.new(pieces, offsets, targets, costs)
	var search: ActivitySearch = ActivitySearch.new(graph)
	search.size_to(names.size(), pieces)
	var sums: PackedInt32Array = PackedInt32Array()
	sums.resize(pieces)
	sums.fill(0)
	for nav_class: int in names.size():
		var best: int = 0
		var best_piece: int = -1
		for start: int in pieces:
			search.new_round()
			search.begin(nav_class, start, knobs.route_reach_max)
			var count: int = search.settle(pieces)
			sums[start] += count
			if count > best:
				best = count
				best_piece = start
		var job: int = Graph.frames_of(best, settle_max)
		reach.most.append(best)
		reach.piece.append(best_piece)
		reach.frames.append(job)
		reach.lines.append("route reach: class %s: piece %d reaches %d pieces within route_reach_max %s m; a job from it takes %d frames at activity_settle_max %d"
				% [names[nav_class], best_piece, best, _metres(knobs.route_reach_max), job, settle_max])
		if job > knobs.activity_job_frames_warn:
			reach.warnings.append("route reach: place %s, class %s: a job from piece %d takes %d frames at activity_settle_max %d (%d pieces within %s m), past activity_job_frames_warn %d"
					% [place, names[nav_class], best_piece, job, settle_max, best, _metres(knobs.route_reach_max),
					knobs.activity_job_frames_warn])
	for start: int in pieces:
		if sums[start] > reach.all_most:
			reach.all_most = sums[start]
			reach.all_piece = start
	reach.all_frames = Graph.frames_of(reach.all_most, settle_max)
	reach.lines.append("route reach: every class: piece %d reaches %d pieces in all; a job over every class from it takes %d frames at activity_settle_max %d (not warned: the warning is per class)"
			% [reach.all_piece, reach.all_most, reach.all_frames, settle_max])
	return reach


## Adds a line to `report` for a place with no route graph baked (place pipeline stories 068 and
## 069 not yet built), naming the figures the line will use.
static func report_none(report: BakeReport, knobs: PlaceReportKnobs) -> void:
	report.note("route reach: no route graph is baked yet (place pipeline stories 068 and 069), so no class's reach is measured; route_reach_max %s m, activity_settle_max %d, warned past activity_job_frames_warn %d"
			% [_metres(knobs.route_reach_max), knobs.activity_settle_max, knobs.activity_job_frames_warn])


## Adds the lines and the warnings to `report`; never a failure.
func report_into(report: BakeReport) -> void:
	for line: String in lines:
		report.note(line)
	for line: String in warnings:
		report.warn(line)


static func _metres(value: float) -> String:
	return str(int(value)) if value == floorf(value) else "%.2f" % value


## One place's route graphs as `ActivitySearch` reads them: the edges into each piece (the graph
## reversed), every gate open. Allocates nothing per call once the search's arrays are grown.
class Graph:
	extends ActivityPlace

	var _pieces: int = 0
	# Per class, CSR of the reversed graph: the edges arriving at each piece.
	var _offsets: Array[PackedInt32Array] = []
	var _from: Array[PackedInt32Array] = []
	var _costs: Array[PackedFloat32Array] = []

	## Reverses each class's CSR `offsets`, `targets` and `costs` over `pieces` pieces. An edge to a
	## piece outside the place is left out.
	func _init(pieces: int, offsets: Array[PackedInt32Array], targets: Array[PackedInt32Array],
			costs: Array[PackedFloat32Array]) -> void:
		_pieces = pieces
		for k: int in offsets.size():
			var into: PackedInt32Array = PackedInt32Array()
			into.resize(pieces + 1)
			into.fill(0)
			var leaving: PackedInt32Array = offsets[k]
			for p: int in mini(pieces, leaving.size() - 1):
				for e: int in range(leaving[p], leaving[p + 1]):
					var to: int = targets[k][e]
					if to >= 0 and to < pieces:
						into[to + 1] += 1
			for p: int in pieces:
				into[p + 1] += into[p]
			var fill: PackedInt32Array = into.duplicate()
			var from: PackedInt32Array = PackedInt32Array()
			from.resize(into[pieces])
			var cost: PackedFloat32Array = PackedFloat32Array()
			cost.resize(into[pieces])
			for p: int in mini(pieces, leaving.size() - 1):
				for e: int in range(leaving[p], leaving[p + 1]):
					var to: int = targets[k][e]
					if to < 0 or to >= pieces:
						continue
					from[fill[to]] = p
					cost[fill[to]] = costs[k][e]
					fill[to] += 1
			_offsets.append(into)
			_from.append(from)
			_costs.append(cost)

	## The frames a job of `count` pieces takes at `settle_max` a frame: `ceil(count / settle_max)`.
	static func frames_of(count: int, settle_max: int) -> int:
		return (count + settle_max - 1) / settle_max if settle_max > 0 else 0

	## No point lookup in the bake: -1.
	func piece_at(_point: Vector3) -> int:
		return -1

	## The place's pieces.
	func piece_count() -> int:
		return _pieces

	## No visibility row in this line: `out` is left as it is.
	func row_of(_from_piece: int, _out: PackedByteArray) -> void:
		pass

	## The edges of `nav_class` arriving at `piece`, every one with no gate.
	func edges_into(nav_class: int, piece: int, from_out: PackedInt32Array,
			cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> int:
		if nav_class < 0 or nav_class >= _offsets.size() or piece < 0 or piece >= _pieces:
			return 0
		var first: int = _offsets[nav_class][piece]
		var count: int = _offsets[nav_class][piece + 1] - first
		if from_out.size() < count:
			from_out.resize(count)
			cost_out.resize(count)
			gate_out.resize(count)
		for i: int in count:
			from_out[i] = _from[nav_class][first + i]
			cost_out[i] = _costs[nav_class][first + i]
			gate_out[i] = NO_GATE
		return count

	## Every gate open: the most a job can settle.
	func gate_open(_gate: int) -> bool:
		return true

	## The gates never change here.
	func gate_serial() -> int:
		return 0
