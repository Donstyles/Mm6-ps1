## Boot story 006b (ADR-0005 Decision 3, the `CollectStep`, `SaveWriter` and `PlaceTasks` rows):
## the recording fakes of the save and place bases keep what a holder's test reads. Criterion 1
## (each base abstract and stateless) is in `app_narrow_bases_test.gd`.
extends "res://tests/support/test_case.gd"


# A store with one kept record in it, so a write to it would change its dump.
func _filled_store(sink: RecordingLogSink) -> WorldState:
	var store: WorldState = WorldState.new(Log.new(sink))
	var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
	doors.set_field("vale/door/1", &"door", "open", true)
	return store


# Runs `task` from `begin()` until it reports DONE or FAILED, at most `slices` slices.
func _run_to_end(task: LoadingTask, slices: int) -> LoadingTask.Status:
	var clocks: ClockView = ClockView.new()
	task.begin()
	var status: LoadingTask.Status = LoadingTask.Status.WORKING
	for _slice: int in slices:
		status = task.run_slice(clocks)
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			break
	return status


# ---- AC 2: the collect step counts its calls; the writers journal their labels ----------------

func test_a_collect_step_counts_two_collects_and_journals_each_in_order() -> void:
	var journal: Array[StringName] = []
	var step: RecordingCollectStep = RecordingCollectStep.new(journal)

	step.collect()
	step.collect()

	assert_eq(step.collect_calls(), 2)
	assert_eq(journal, [&"collect", &"collect"] as Array[StringName])


func test_a_collect_step_shares_its_journal_with_others_in_call_order() -> void:
	var journal: Array[StringName] = [&"before"]
	var step: RecordingCollectStep = RecordingCollectStep.new(journal)

	step.collect()
	journal.append(&"area_left")

	assert_eq(journal, [&"before", &"collect", &"area_left"] as Array[StringName])


func test_a_collect_step_made_with_no_journal_still_counts() -> void:
	var step: RecordingCollectStep = RecordingCollectStep.new()
	var other: RecordingCollectStep = RecordingCollectStep.new()

	step.collect()

	assert_eq(step.collect_calls(), 1)
	assert_eq(other.collect_calls(), 0, "each fake made without a journal has its own")


func test_two_writers_journal_their_labels_in_call_order_and_leave_the_store_unchanged() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var store: WorldState = _filled_store(sink)
	var before: String = store.dump()
	var journal: Array[StringName] = []
	var a: RecordingSaveWriter = RecordingSaveWriter.new(&"a", journal)
	var b: RecordingSaveWriter = RecordingSaveWriter.new(&"b", journal)

	b.write_to(store)
	a.write_to(store)

	assert_eq(journal, [&"b", &"a"] as Array[StringName])
	assert_eq(store.dump(), before, "the store is unchanged")
	assert_eq(sink.entries.size(), 0, "nothing was logged")


func test_a_writer_keeps_each_store_it_was_handed() -> void:
	var store: WorldState = _filled_store(RecordingLogSink.new())
	var journal: Array[StringName] = []
	var writer: RecordingSaveWriter = RecordingSaveWriter.new(&"w", journal)

	writer.write_to(store)
	writer.write_to(store)

	assert_eq(writer.stores_handed.size(), 2)
	assert_true(writer.stores_handed.all(func(held: WorldState) -> bool: return held == store),
			"both calls were handed the same store")


# ---- AC 3: the place tasks fake records its calls and hands out tasks that finish -------------

func test_place_tasks_records_one_leave_and_one_load_call() -> void:
	var places: RecordingPlaceTasks = RecordingPlaceTasks.new()

	var leave: LoadingTask = places.leave_place_task(&"vale")
	var load_task: LoadingTask = places.load_place_task(&"")

	assert_eq(places.leave_calls, [&"vale"] as Array[StringName])
	assert_eq(places.load_calls, [&""] as Array[StringName])
	assert_true(leave is RecordingLoadingTask, "the leave task is a RecordingLoadingTask")
	assert_true(load_task is RecordingLoadingTask, "the load task is a RecordingLoadingTask")


func test_each_task_the_place_tasks_fake_hands_out_runs_to_done() -> void:
	var places: RecordingPlaceTasks = RecordingPlaceTasks.new()

	var leave: LoadingTask = places.leave_place_task(&"vale")
	var load_task: LoadingTask = places.load_place_task(&"")

	assert_eq(_run_to_end(leave, 3), LoadingTask.Status.DONE)
	assert_eq(_run_to_end(load_task, 3), LoadingTask.Status.DONE)
	assert_false(leave == load_task, "each call makes a new task")
	assert_eq(places.task_log.size(), 4, "begin and one slice each, on the fake's own log")


func test_a_new_place_tasks_fake_has_recorded_nothing() -> void:
	var places: RecordingPlaceTasks = RecordingPlaceTasks.new()

	assert_eq(places.leave_calls, [] as Array[StringName])
	assert_eq(places.load_calls, [] as Array[StringName])
	assert_eq(places.task_log, [] as Array[String])
