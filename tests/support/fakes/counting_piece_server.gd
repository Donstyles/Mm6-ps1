## Place pipeline story 022's server seam double: counts and records every show or hide
## `PieceCuller` asks, and passes it on to the engine when made with `through` true (the RIDs must
## then be live instances). Recording allocates: the zero-allocation probe makes no call.
class_name CountingPieceServer
extends PieceCuller.Server

## Calls since made or since `clear_record`.
var calls: int = 0
## The RID of each call, in order.
var named: Array[RID] = []
## Whether each call showed (true) or hid (false), in order.
var shown_named: Array[bool] = []
var _shown: Dictionary[RID, bool] = {}
var _through: bool = false


func _init(through: bool = false) -> void:
	_through = through


## Counts and records the call; passes it to the engine when made with `through`.
func set_shown(rid: RID, shown: bool) -> void:
	calls += 1
	named.append(rid)
	shown_named.append(shown)
	_shown[rid] = shown
	if _through:
		super.set_shown(rid, shown)


## Whether `rid` is drawn: its last call's answer, or true (an instance starts drawn) when never named.
func is_shown(rid: RID) -> bool:
	return _shown.get(rid, true)


## Forgets the count and the calls in order; keeps what each RID shows.
func clear_record() -> void:
	calls = 0
	named.clear()
	shown_named.clear()
