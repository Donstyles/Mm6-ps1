## Input story 004 (TR-input-013), the reader half: `InputReader` buffers every event and focus
## note in arrival order, marks each event handled, and `take` copies and empties the buffer.
extends "res://tests/support/test_case.gd"


func _reader() -> InputReader:
	var reader: InputReader = InputReader.new()
	reader.setup(Log.new(RecordingLogSink.new()))
	scene_root.add_child(reader)
	return reader


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	return event


func test_take_gives_events_and_focus_notes_in_arrival_order() -> void:
	var reader: InputReader = _reader()
	var first: InputEventKey = _key(KEY_A)
	var second: InputEventKey = _key(KEY_B)
	reader.push_event(first)
	reader.push_focus(false)
	reader.push_event(second)
	reader.push_focus(true)
	var batch: RawBatch = RawBatch.new()

	reader.take(batch)

	assert_eq(batch.notes, PackedByteArray([RawBatch.Note.EVENT, RawBatch.Note.FOCUS_OUT, RawBatch.Note.EVENT, RawBatch.Note.FOCUS_IN]))
	assert_eq(batch.events.size(), 4)
	assert_eq(batch.events[0], first)
	assert_null(batch.events[1])
	assert_eq(batch.events[2], second)


func test_the_buffer_is_empty_after_each_take() -> void:
	var reader: InputReader = _reader()
	reader.push_event(_key(KEY_A))
	var batch: RawBatch = RawBatch.new()
	reader.take(batch)

	reader.take(batch)

	assert_eq(batch.notes.size(), 0)
	assert_eq(batch.events.size(), 0)


func test_take_resets_the_batch_it_fills() -> void:
	var reader: InputReader = _reader()
	var batch: RawBatch = RawBatch.new()
	reader.push_event(_key(KEY_A))
	reader.take(batch)
	reader.push_event(_key(KEY_B))

	reader.take(batch)

	assert_eq(batch.events.size(), 1)


func test_input_buffers_the_event_and_marks_it_handled() -> void:
	var reader: InputReader = _reader()
	var event: InputEventKey = _key(KEY_A)

	reader._input(event)
	var batch: RawBatch = RawBatch.new()
	reader.take(batch)

	assert_eq(batch.events.size(), 1)
	assert_true(reader.get_viewport().is_input_handled())


func test_window_focus_notifications_become_focus_notes() -> void:
	var reader: InputReader = _reader()
	var batch: RawBatch = RawBatch.new()

	reader._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	reader._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
	reader.take(batch)

	assert_eq(batch.notes, PackedByteArray([RawBatch.Note.FOCUS_OUT, RawBatch.Note.FOCUS_IN]))
