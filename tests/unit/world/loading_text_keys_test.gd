## World structure story 009, criterion 1 (ADR-0008 Validation 12, the loader's parts): every
## failure key the loader gives has English words in the `sys` text group the game ships.
extends "res://tests/support/test_case.gd"


func test_every_loading_failure_key_has_english_words_in_the_sys_group() -> void:
	var text: Text = Text.new(ResDataSource.new(), Log.new(RecordingLogSink.new()))
	text.load_language(&"en", ValidationReport.new())
	for key: StringName in [LoadPlaceTask.KEY_PLACE_UNKNOWN, CellJob.KEY_FILE_FAILED,
			CellJob.KEY_WRONG_TYPE, CellJob.KEY_PROBE_FAILED, WorldStructure.KEY_ARRIVAL_UNKNOWN]:
		assert_true(String(key).begins_with("sys."), "%s is in the sys group" % key)
		assert_true(text.has_words(key), "%s has English words" % key)
