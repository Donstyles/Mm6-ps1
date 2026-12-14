## Heroes and party stories 015 and 018, the call check (ADR-0018 Implementation Guidelines 6 and
## 5): Creature behaviour is the only caller of `add_creature_bearer` and `remove_creature_bearer`,
## so `tools/ci/party_call_check.sh` (run by `tools/ci/spine_check.sh`) fails on a call in any `src/`
## folder but `src/gameplay/creatures/` and `src/party/`; a `func` line declaring one (Movement's
## `PartyStats` stand-in) is not a call. Story 018: `change_health(` is called only under
## `src/gameplay/hits/`, `src/gameplay/hero_actions/` and `src/party/` (the hero receiver adapter).
##
## The check runs over the real tree (it passes) and over a scratch tree planted under the run's
## throwaway `user://` folder (`tests/run.sh` moves it), so no file is ever written into `src/`.
extends "res://tests/support/test_case.gd"

const CHECK: String = "res://tools/ci/party_call_check.sh"
const SPINE: String = "res://tools/ci/spine_check.sh"
const SCRATCH_ROOT: String = "user://party_call_check/"
## A file under `src/gameplay/hits/` with one call of each (comments count).
const HITS_FILE: String = "src/gameplay/hits/planted.gd"
const HITS_TEXT: String = "func f() -> void:\n\tparty.add_creature_bearer(id, bases)\n" \
		+ "\t# party.remove_creature_bearer(id)\n"
## Calls in the two allowed folders.
const CREATURES_FILE: String = "src/gameplay/creatures/maker.gd"
const PARTY_FILE: String = "src/party/module.gd"
const ALLOWED_TEXT: String = "func f() -> void:\n\tstats.add_creature_bearer(id, bases)\n" \
		+ "\tstats.remove_creature_bearer(id)\n"
## A declaration outside them, as `movement_stat_values.gd` has.
const STAND_IN_FILE: String = "src/gameplay/movement/stand_in.gd"
const STAND_IN_TEXT: String = "func add_creature_bearer(_id: BearerId, _bases: Dictionary) -> bool:\n" \
		+ "\treturn false\nfunc remove_creature_bearer(_id: BearerId) -> bool:\n\treturn false\n"

## Story 018: a `change_health(` call outside the three allowed folders (comments count).
const CONDITIONS_FILE: String = "src/gameplay/conditions/planted.gd"
const POOL_TEXT: String = "func f() -> void:\n\tpools.change_health(slot, -3, &\"venom\", answer)\n" \
		+ "\t# pools.change_health(slot, 3, &\"cure\", answer)\n"
## And in the three allowed folders, plus a declaration elsewhere (a stand-in's override).
const HERO_ACTIONS_FILE: String = "src/gameplay/hero_actions/draught.gd"
const POOL_ALLOWED_TEXT: String = "func f() -> void:\n\tpools.change_health(slot, 20, &\"draught\", answer)\n"
const POOL_STAND_IN_FILE: String = "src/gameplay/movement/pools_stand_in.gd"
const POOL_STAND_IN_TEXT: String = "func change_health(_slot: int, _amount: int, _reason: StringName, " \
		+ "_out: PoolAnswer) -> void:\n\treturn\n"

var _planted: Array[String] = []


func after_each() -> void:
	for path: String in _planted:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_ROOT + path))
	_planted.clear()
	for dir: String in ["src/gameplay/hits", "src/gameplay/creatures", "src/gameplay/movement",
			"src/gameplay/conditions", "src/gameplay/hero_actions",
			"src/gameplay", "src/party", "src", ""]:
		var path: String = ProjectSettings.globalize_path(SCRATCH_ROOT + dir)
		if DirAccess.dir_exists_absolute(path):
			DirAccess.remove_absolute(path)


func _plant(path: String, text: String) -> void:
	var full: String = SCRATCH_ROOT + path
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(full.get_base_dir()))
	var file: FileAccess = FileAccess.open(full, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	_planted.append(path)


func _run(root: String) -> Dictionary:
	var output: Array = []
	var code: int = OS.execute("bash", [ProjectSettings.globalize_path(CHECK),
			ProjectSettings.globalize_path(root)], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func test_the_check_passes_the_source_tree() -> void:
	var result: Dictionary = _run("res://")

	assert_eq(result["code"], 0, result["out"])


func test_a_call_under_hits_fails_the_check_naming_each_line_comments_included() -> void:
	_plant(HITS_FILE, HITS_TEXT)
	_plant(CREATURES_FILE, ALLOWED_TEXT)

	var result: Dictionary = _run(SCRATCH_ROOT)

	var out: String = result["out"]
	assert_eq(result["code"], 1, out)
	assert_eq(out.count(HITS_FILE + ":"), 2, "both lines named:\n" + out)
	assert_false(out.contains(CREATURES_FILE), "creatures may call:\n" + out)


func test_calls_in_creatures_and_party_and_a_declaration_elsewhere_pass() -> void:
	_plant(CREATURES_FILE, ALLOWED_TEXT)
	_plant(PARTY_FILE, ALLOWED_TEXT)
	_plant(STAND_IN_FILE, STAND_IN_TEXT)

	var result: Dictionary = _run(SCRATCH_ROOT)

	assert_eq(result["code"], 0, result["out"])


func test_the_spine_check_runs_the_call_check() -> void:
	var spine: String = FileAccess.get_file_as_string(SPINE)

	assert_true(spine.contains("party_call_check.sh"), "spine_check.sh runs it")


func test_a_change_health_call_outside_hits_hero_actions_and_party_fails_naming_each_line() -> void:
	_plant(CONDITIONS_FILE, POOL_TEXT)
	_plant(HITS_FILE, POOL_ALLOWED_TEXT)

	var result: Dictionary = _run(SCRATCH_ROOT)

	var out: String = result["out"]
	assert_eq(result["code"], 1, out)
	assert_true(out.contains("change_health call outside"), "the label:\n" + out)
	assert_eq(out.count(CONDITIONS_FILE + ":"), 2, "both lines named:\n" + out)
	assert_false(out.contains(HITS_FILE), "hits may call:\n" + out)


func test_change_health_in_hits_hero_actions_and_party_and_a_declaration_elsewhere_pass() -> void:
	_plant(HITS_FILE, POOL_ALLOWED_TEXT)
	_plant(HERO_ACTIONS_FILE, POOL_ALLOWED_TEXT)
	_plant(PARTY_FILE, POOL_ALLOWED_TEXT)
	_plant(POOL_STAND_IN_FILE, POOL_STAND_IN_TEXT)

	var result: Dictionary = _run(SCRATCH_ROOT)

	assert_eq(result["code"], 0, result["out"])
