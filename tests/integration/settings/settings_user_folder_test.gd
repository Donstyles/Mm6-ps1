## Settings story 014 (TR-settings-014): the game's user folder has the fixed custom name
## `folded_kingdom` (ADR-0015 Decision 1, Validation 18, Linux part). Under the runner's throwaway
## `XDG_DATA_HOME` the folder is `TEST_USER_ROOT/folded_kingdom`. Windows and macOS are recorded by hand.
extends "res://tests/support/test_case.gd"


func test_project_settings_name_the_custom_user_dir() -> void:
	assert_true(ProjectSettings.get_setting("application/config/use_custom_user_dir", false))
	assert_eq(ProjectSettings.get_setting("application/config/custom_user_dir_name", ""), "folded_kingdom")


func test_the_user_folder_is_the_throwaway_root_plus_folded_kingdom() -> void:
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")

	assert_eq(OS.get_user_data_dir(), throwaway + "/folded_kingdom")
