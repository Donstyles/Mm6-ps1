## Hits stories 002 and 003 (TR-hits-002, TR-hits-008): `BearerId` threaded through Hits' records
## and base (ADR-0018 Decision 5, Key Interfaces; ADR-0010 Decision 11's direct shape), and
## ADR-0018's `order_reach` and `order_burst` mapping rule 13's order onto bearers.
extends "res://tests/support/test_case.gd"


func _typed_as(object: Object, property: String) -> StringName:
	for entry: Dictionary in object.get_property_list():
		if entry["name"] == property:
			return entry["class_name"]
	return &""


func _bearers(count: int) -> Array[BearerId]:
	var out: Array[BearerId] = []
	for number: int in count:
		out.append(BearerId.for_creature(number + 1))
	return out


func test_strike_names_its_striker_and_null_is_the_world() -> void:
	var blow: Strike = HitsStrikes.reach()
	assert_null(blow.striker, "a new strike is the world's")
	assert_eq(_typed_as(blow, "striker"), &"BearerId")
	blow.striker = BearerId.hero(1)
	assert_true(blow.striker.equals(BearerId.hero(1)))


func test_a_direct_strike_names_its_receivers() -> void:
	var blow: Strike = HitsStrikes.reach()
	blow.shape = Strike.Shape.DIRECT
	assert_true(blow.receivers.is_empty())
	blow.receivers.append(BearerId.for_creature(4))
	assert_eq(blow.receivers.get_typed_script(), BearerId, "typed Array[BearerId]")
	assert_eq(HitsRules.strike_fault(blow, HitsStrikes.tuning(), HitsStrikes.kinds()), &"")


func test_hit_result_names_its_receiver() -> void:
	var result: HitResult = HitResult.new()
	assert_null(result.receiver)
	assert_eq(_typed_as(result, "receiver"), &"BearerId")


func test_hit_account_names_striker_and_receiver() -> void:
	var account: HitAccount = HitAccount.new()
	assert_null(account.striker)
	assert_null(account.receiver)
	assert_eq(_typed_as(account, "striker"), &"BearerId")
	assert_eq(_typed_as(account, "receiver"), &"BearerId")


func test_strike_sink_announces_staggered_with_a_bearer() -> void:
	var sink: Hits = Hits.new(HitsStrikes.kind_list(), HitsStrikes.tuning(), Log.new(RecordingLogSink.new()))
	var found: bool = false
	for entry: Dictionary in sink.get_signal_list():
		if entry["name"] == "staggered":
			found = true
			var args: Array = entry["args"]
			assert_eq(args.size(), 1)
			assert_eq(args[0]["name"], "receiver")
			assert_eq(args[0]["class_name"], &"BearerId")
	assert_true(found, "StrikeSink declares staggered")


func test_order_reach_takes_nearest_by_angle_then_gap() -> void:
	# AC-10 on bearers: 5 degrees right, 20 right, 12 left; then two at one angle.
	var ids: Array[BearerId] = _bearers(3)
	var out: Array[BearerId] = []
	HitsRules.order_reach(ids, PackedFloat32Array([5.0, 20.0, 12.0]), PackedFloat32Array([0.5, 0.5, 0.5]), 2, out)
	assert_eq(out.size(), 2)
	assert_true(out[0].equals(ids[0]))
	assert_true(out[1].equals(ids[2]))
	HitsRules.order_reach(ids, PackedFloat32Array([10.0, 10.0, 30.0]), PackedFloat32Array([0.9, 0.4, 0.1]), 1, out)
	assert_eq(out.size(), 1, "out is cleared first")
	assert_true(out[0].equals(ids[1]), "the smaller gap")


func test_order_reach_ties_by_bearer_order() -> void:
	var ids: Array[BearerId] = _bearers(3)
	var out: Array[BearerId] = []
	HitsRules.order_reach(ids, PackedFloat32Array([8.0, 8.0, 8.0]), PackedFloat32Array([1.0, 1.0, 1.0]), 3, out)
	for at: int in 3:
		assert_true(out[at].equals(ids[at]))


func test_order_burst_takes_nearest_by_distance() -> void:
	var ids: Array[BearerId] = _bearers(4)
	var out: Array[BearerId] = []
	HitsRules.order_burst(ids, PackedFloat32Array([3.0, 1.0, 2.0, 1.0]), 3, out)
	assert_eq(out.size(), 3)
	assert_true(out[0].equals(ids[1]))
	assert_true(out[1].equals(ids[3]), "a tie keeps bearer order")
	assert_true(out[2].equals(ids[2]))
