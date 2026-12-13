## Settings story 006's clause, owed as a real-disk test (settings story 012 ruling 3): trailing
## NUL bytes after whole JSON read as good, through `UserSettingsDisk` and `Settings.load_files`
## on the real engine, under the runner's throwaway `user://` (ADR-0015 Decision 4, F5).
extends "res://tests/support/test_case.gd"

const _DIR: String = "user://test_settings_nul/"
const _FILES: Array[String] = ["settings.json", "settings.json.bak"]

var _sink: RecordingLogSink
var _settings: Settings


func before_each() -> void:
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])
	DirAccess.make_dir_recursive_absolute(_DIR)


func after_each() -> void:
	for file_name: String in _FILES:
		DirAccess.remove_absolute(_DIR + file_name)
	DirAccess.remove_absolute(_DIR)


func _write_with_nuls(file_name: String, text: String, nuls: int) -> void:
	var bytes: PackedByteArray = text.to_utf8_buffer()
	bytes.append_array(PackedByteArray([0, 0, 0, 0]).slice(0, nuls))
	var file: FileAccess = FileAccess.open(_DIR + file_name, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()


func _build() -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	var catalog: DataCatalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	var spec: FileSpec = InputSchema.saved_bindings_spec(InputDefs.defaults(), 1)
	var defs: Array[OptionDef] = [OptionDefs.whole(&"t.volume", 0, 10, 5)]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	_settings = Settings.new(defs, knobs, catalog, UserSettingsDisk.new(_DIR, logger),
			RecordingDisplayHost.new(), SettingsMigrations.shipped(), spec, logger)


func test_whole_json_then_trailing_nuls_reads_as_good_from_the_main_file() -> void:
	_write_with_nuls("settings.json", JSON.stringify({"schema": 1, "knobs": {"t.volume": 7}}), 4)
	_build()

	var read: SettingsRead = _settings.load_files()

	assert_eq(read.options_from, SettingsRead.Source.MAIN)
	assert_false(read.told_options)
	assert_eq(_settings.option_whole(&"t.volume"), 7)


func test_a_single_trailing_nul_reads_as_good_too() -> void:
	_write_with_nuls("settings.json", JSON.stringify({"schema": 1, "knobs": {"t.volume": 3}}), 1)
	_build()

	var read: SettingsRead = _settings.load_files()

	assert_eq(read.options_from, SettingsRead.Source.MAIN)
	assert_eq(_settings.option_whole(&"t.volume"), 3)


func test_the_good_bak_is_not_used_when_the_main_file_has_trailing_nuls() -> void:
	_write_with_nuls("settings.json", JSON.stringify({"schema": 1, "knobs": {"t.volume": 7}}), 2)
	_write_with_nuls("settings.json.bak", JSON.stringify({"schema": 1, "knobs": {"t.volume": 1}}), 0)
	_build()

	var read: SettingsRead = _settings.load_files()

	assert_eq(read.options_from, SettingsRead.Source.MAIN)
	assert_eq(_settings.option_whole(&"t.volume"), 7)
