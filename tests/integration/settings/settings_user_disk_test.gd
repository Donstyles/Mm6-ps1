## Settings story 013 (TR-settings-013): `UserSettingsDisk` reads a file and reports a missing
## file and a missing folder on the real engine, under the runner's throwaway `user://`
## (ADR-0015 Validation 14, read half).
extends "res://tests/support/test_case.gd"

const _DIR: String = "user://test_settings/"


func before_each() -> void:
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])
	DirAccess.make_dir_recursive_absolute(_DIR)


func after_each() -> void:
	DirAccess.remove_absolute(_DIR + "settings.json")
	DirAccess.remove_absolute(_DIR)


func test_a_written_file_reads_back_ok_with_the_same_text() -> void:
	var file: FileAccess = FileAccess.open(_DIR + "settings.json", FileAccess.WRITE)
	file.store_string('{"schema": 1}')
	file.close()
	var disk: UserSettingsDisk = UserSettingsDisk.new(_DIR)
	var out: PackedStringArray = PackedStringArray()

	assert_true(disk.exists("settings.json"))
	assert_eq(disk.read_text("settings.json", out), OK)
	assert_eq(out[0], '{"schema": 1}')


func test_a_missing_file_does_not_exist_and_is_not_found() -> void:
	var disk: UserSettingsDisk = UserSettingsDisk.new(_DIR)
	var out: PackedStringArray = PackedStringArray()

	assert_false(disk.exists("nothing.json"))
	assert_eq(disk.read_text("nothing.json", out), ERR_FILE_NOT_FOUND)


func test_a_missing_folder_gives_the_same_and_logs_no_absolute_path() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var disk: UserSettingsDisk = UserSettingsDisk.new("user://no_such_folder/", Log.new(sink))
	var out: PackedStringArray = PackedStringArray()

	assert_false(disk.exists("settings.json"))
	assert_eq(disk.read_text("settings.json", out), ERR_FILE_NOT_FOUND)
	for entry: Array in sink.entries:
		assert_false(str(entry[2]).contains(OS.get_user_data_dir()), str(entry))
		assert_false(str(entry[2]).begins_with("/"), str(entry))
