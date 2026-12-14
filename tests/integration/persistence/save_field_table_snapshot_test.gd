## Save and load story 002, the whole game's field-table snapshot (ADR-0003 Decision 10, the
## snapshot and its CI check; Decision 12, `game/chance` and its required field; Implementation
## Guidelines). Story type: Logic. Gate: BLOCKING. Run by `bash tests/run.sh persistence`.
##
## The live table is built the way Boot builds it, through each owner's own registration and over
## the shipped data: App's stage 7 store lines through `BootStages.stage_7` on a `Services` with
## only the logger set (no `data`, so stage 7 builds the store and an empty `LoadedPlace` and
## nothing else), then World structure's `register_fields` on an unset-up `WorldStructure` (it
## needs only the store; the node is never in the tree and is freed by the test), then Heroes and
## party's `register_fields` over `DataCatalog.load_all("res://assets/data")`. App registers `hero`
## through the same `register_fields` at stage 9 (heroes-and-party story 022); building the owners
## alone keeps this check free of a booted App, and story 022's `app_party_build_paths_test` checks
## that the booted store holds the same kind.
##
## The comparison (`_differences`) is the CI check: it returns one line per difference, naming the
## kind and field, and is empty when the live table and required list equal the snapshot. Order of
## kinds and fields is not compared: Decision 10 is about what the table holds, and the order of
## registration is Boot's. The failure cases (AC-3) rebuild a store in the test from the owners'
## live table with one change made, so neither the committed fixture nor game code is touched; a
## control case rebuilds it unchanged and finds no difference.
extends "res://tests/support/test_case.gd"

# The committed field-table snapshot of the current save format (ADR-0003 Decision 10).
const SNAPSHOT_PATH: String = "res://tests/fixtures/save/field_table_snapshot.json"
const DATA_ROOT: String = "res://assets/data"
const FORMAT: int = 1
# The snapshot's top-level keys that are not kinds.
const NOT_KINDS: Array[String] = ["format", "note", "required"]
# The snapshot's words for a class and a type (story 019's words).
const CLASS_WORDS: Dictionary = {"kept": StateClass.KEPT, "rest": StateClass.REST, "unload": StateClass.UNLOAD}
const TYPE_WORDS: Dictionary = {"bool": TYPE_BOOL, "int": TYPE_INT, "float": TYPE_FLOAT,
		"String": TYPE_STRING, "StringName": TYPE_STRING_NAME, "Vector3": TYPE_VECTOR3}
const CHANCE_KIND: StringName = &"chance"
const SEED_ID: String = "game/chance"
const SEED_FIELD: String = "master_seed"
const HERO_KIND: StringName = &"hero"
# Rule 2's fields of kind `hero`, as heroes-and-party story 019 wrote them into the snapshot.
const HERO_FIELDS: Array[String] = ["slot", "name_text", "calling", "portrait_set", "voice_set",
		"brawn", "aim", "quickness", "grit", "wits", "spirit", "fortune", "health", "mana"]
# The one range end below `ChanceStreams.MASTER_SEED_MAX` (AC-3, a range changed).
const SEED_MAX_LESS_ONE: int = 9007199254740990
# A field no owner registers (AC-3, a field added).
const ADDED_FIELD: String = "luck"

var _sink: RecordingLogSink = null


func before_each() -> void:
	_sink = RecordingLogSink.new()


func after_each() -> void:
	_sink = null


# ---- helpers ----------------------------------------------------------------------------------

# The snapshot parsed, with every range end made whole (JSON gives each number as a float; 2^53 - 1
# is exact in a double). Returns `{}` and fails when the file is not a JSON object.
func _snapshot() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SNAPSHOT_PATH))
	assert_true(parsed is Dictionary, "the snapshot is a JSON object")
	if not parsed is Dictionary:
		return {}
	var snapshot: Dictionary = parsed
	for key: String in snapshot:
		if key in NOT_KINDS:
			continue
		for field: String in snapshot[key]:
			var whole: Array = []
			for end: Variant in snapshot[key][field]["range"]:
				whole.append(int(end))
			snapshot[key][field]["range"] = whole
	return snapshot


# The snapshot's kinds alone: kind -> field -> {"class", "type", "range"}.
func _snapshot_kinds(snapshot: Dictionary) -> Dictionary:
	var kinds: Dictionary = {}
	for key: String in snapshot:
		if not key in NOT_KINDS:
			kinds[key] = snapshot[key]
	return kinds


# `store.field_table()` in the snapshot's words: kind (as a String) -> field -> {"class", "type",
# "range"}. A class or type with no word becomes null, and so differs from every snapshot entry.
func _in_words(table: Dictionary) -> Dictionary:
	var kinds: Dictionary = {}
	for kind: StringName in table:
		var fields: Dictionary = {}
		for field: String in table[kind]:
			var entry: Dictionary = table[kind][field]
			fields[field] = {"class": CLASS_WORDS.find_key(entry["state_class"]),
					"type": TYPE_WORDS.find_key(entry["type"]), "range": entry["range"]}
		kinds[String(kind)] = fields
	return kinds


# Each required pair as one line, `id field`, sorted, so the two lists compare as sets.
func _pair_lines(pairs: Array) -> Array[String]:
	var lines: Array[String] = []
	for pair: Array in pairs:
		lines.append("%s %s" % [pair[0], pair[1]])
	lines.sort()
	return lines


# The keys of `dictionary` sorted (String keys sort by their text; StringName keys do not).
func _sorted_keys(dictionary: Dictionary) -> Array:
	var keys: Array = dictionary.keys()
	keys.sort()
	return keys


# The CI check (ADR-0003 Decision 10): one line per difference between the live table and required
# list of `store` and the snapshot, each naming the kind and field (or the required id and field).
# Empty when they are equal. Additions are differences too: they are written into the snapshot in
# the same commit.
func _differences(store: WorldState, snapshot: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var live: Dictionary = _in_words(store.field_table())
	var kept: Dictionary = _snapshot_kinds(snapshot)
	for kind: String in _sorted_keys(kept):
		if not live.has(kind):
			found.append("kind %s: in the snapshot, not registered" % kind)
	for kind: String in _sorted_keys(live):
		if not kept.has(kind):
			found.append("kind %s: registered, not in the snapshot" % kind)
			continue
		var live_fields: Dictionary = live[kind]
		var kept_fields: Dictionary = kept[kind]
		for field: String in _sorted_keys(kept_fields):
			if not live_fields.has(field):
				found.append("%s.%s: in the snapshot, not registered" % [kind, field])
		for field: String in _sorted_keys(live_fields):
			if not kept_fields.has(field):
				found.append("%s.%s: registered, not in the snapshot" % [kind, field])
				continue
			for part: String in ["class", "type", "range"]:
				if live_fields[field][part] != kept_fields[field][part]:
					found.append("%s.%s: %s %s, the snapshot has %s" % [kind, field, part,
							live_fields[field][part], kept_fields[field][part]])
	var live_required: Array[String] = _pair_lines(store.required_fields())
	var kept_required: Array[String] = _pair_lines(snapshot.get("required", []))
	for line: String in kept_required:
		if not line in live_required:
			found.append("required %s: in the snapshot, not required" % line)
	for line: String in live_required:
		if not line in kept_required:
			found.append("required %s: required, not in the snapshot" % line)
	return found


# Heroes and party over the shipped data, as App builds it.
func _shipped_party(logger: Log) -> HeroesAndParty:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	catalog.load_all(DATA_ROOT, RealSchemas.all())
	var callings: Array[CallingDef] = []
	callings.assign(catalog.records(PartySchema.CALLINGS_FILE_ID))
	var heroes: Array[FirstHeroDef] = []
	heroes.assign(catalog.records(PartySchema.FIRST_PARTY_FILE_ID))
	return HeroesAndParty.new(callings, heroes, catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning,
			Deferrer.new(PartyData.DEFERRED_CALLS_MAX, logger), logger)


# One store registered the way Boot registers it: App's stage 7 store lines, World structure's
# `register_fields` (stage 10 (e)), Heroes and party's `register_fields`. Faults go to `_sink`.
func _booted_store() -> WorldState:
	var logger: Log = Log.new(_sink)
	var services: Services = Services.new()
	services.logger = logger
	BootStages.new().stage_7(services)
	var store: WorldState = services.world_state
	var world: WorldStructure = WorldStructure.new()
	world.register_fields(store)
	world.free()
	_shipped_party(logger).register_fields(store)
	return store


# A store made in the test holding `table` (as `field_table()` gives it, in its order) and
# requiring each pair of `required`. Every kind is registered through one writer of its own.
func _store_holding(table: Dictionary, required: Array) -> WorldState:
	var store: WorldState = WorldState.new(Log.new(_sink))
	for kind: StringName in table:
		var writer: FieldWriter = null
		for field: String in table[kind]:
			var entry: Dictionary = table[kind][field]
			if writer == null:
				writer = store.register(kind, field, entry["state_class"], entry["type"], entry["range"])
			else:
				writer.register(kind, field, entry["state_class"], entry["type"], entry["range"])
	for pair: Array in required:
		store.require(pair[0], pair[1])
	return store


# True when one line of `found` begins with `prefix` (the kind and field it must name).
func _names(found: Array[String], prefix: String) -> bool:
	for line: String in found:
		if line.begins_with(prefix):
			return true
	return false


# Every `.gd` file under `root`, recursively.
func _scripts_under(root: String) -> Array[String]:
	var paths: Array[String] = []
	for file: String in DirAccess.get_files_at(root):
		if file.ends_with(".gd"):
			paths.append(root.path_join(file))
	for directory: String in DirAccess.get_directories_at(root):
		paths.append_array(_scripts_under(root.path_join(directory)))
	return paths


# ---- AC-1: the snapshot holds the whole game ----------------------------------------------------

func test_the_snapshot_is_format_1_with_kinds_chance_world_and_hero_and_the_required_seed() -> void:
	# Arrange + Act
	var snapshot: Dictionary = _snapshot()
	var kinds: Dictionary = _snapshot_kinds(snapshot)
	# Assert
	assert_eq(int(snapshot.get("format", -1)), FORMAT, "still format 1")
	assert_eq(_sorted_keys(kinds), ["chance", "hero", "world"], "three kinds")
	assert_eq(kinds.get("chance"), {SEED_FIELD: {"class": "kept", "type": "int",
			"range": [0, ChanceStreams.MASTER_SEED_MAX]}}, "chance.master_seed")
	assert_eq(kinds.get("world"), {"place": {"class": "kept", "type": "StringName", "range": []}},
			"world.place")
	assert_eq((kinds.get("hero", {}) as Dictionary).keys(), HERO_FIELDS, "hero's 14 fields")
	assert_eq(snapshot.get("required"), [[SEED_ID, SEED_FIELD]], "the required list")
	assert_true(String(snapshot.get("note", "")).contains("Save and load's suite checks it"),
			"the note says which suite checks it")


# ---- AC-2: the live table matches it -----------------------------------------------------------

func test_the_live_table_over_the_shipped_data_matches_the_committed_snapshot() -> void:
	# Arrange
	var snapshot: Dictionary = _snapshot()
	# Act
	var store: WorldState = _booted_store()
	# Assert: any difference fails; an addition is written into the snapshot in the same commit.
	assert_eq(_differences(store, snapshot), [] as Array[String], "the live table is the snapshot")
	assert_eq(_sorted_keys(_in_words(store.field_table())),
			[String(CHANCE_KIND), String(HERO_KIND), String(WorldStructure.WORLD_KIND)],
			"the three kinds registered")
	assert_eq(_sink.fault_count(), 0, "no registration was refused")


func test_a_store_rebuilt_unchanged_from_the_live_table_matches_the_snapshot() -> void:
	# Arrange: the control for AC-3's cases, which each make one change to this rebuild.
	var live: WorldState = _booted_store()
	# Act
	var store: WorldState = _store_holding(live.field_table(), live.required_fields())
	# Assert
	assert_eq(_differences(store, _snapshot()), [] as Array[String])
	assert_eq(_sink.fault_count(), 0)


# ---- AC-3: any difference fails, additions too ------------------------------------------------

func test_a_changed_range_of_master_seed_fails_naming_chance_master_seed() -> void:
	# Arrange
	var live: WorldState = _booted_store()
	var table: Dictionary = live.field_table()
	table[CHANCE_KIND][SEED_FIELD]["range"] = [0, SEED_MAX_LESS_ONE]
	# Act
	var found: Array[String] = _differences(_store_holding(table, live.required_fields()), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "chance.master_seed: range"), "names chance.master_seed: %s" % [found])
	assert_eq(_sink.fault_count(), 0, "the changed table was registered, not refused")


func test_place_registered_as_string_fails_naming_world_place() -> void:
	# Arrange
	var live: WorldState = _booted_store()
	var table: Dictionary = live.field_table()
	table[WorldStructure.WORLD_KIND][WorldStructure.PLACE_FIELD]["type"] = TYPE_STRING
	# Act
	var found: Array[String] = _differences(_store_holding(table, live.required_fields()), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "world.place: type"), "names world.place: %s" % [found])
	assert_eq(_sink.fault_count(), 0)


func test_a_hero_field_registered_rest_fails_naming_that_hero_field() -> void:
	# Arrange
	var live: WorldState = _booted_store()
	var table: Dictionary = live.field_table()
	table[HERO_KIND]["brawn"]["state_class"] = StateClass.REST
	# Act
	var found: Array[String] = _differences(_store_holding(table, live.required_fields()), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "hero.brawn: class"), "names hero.brawn: %s" % [found])
	assert_eq(_sink.fault_count(), 0)


func test_a_removed_field_fails_naming_that_field() -> void:
	# Arrange
	var live: WorldState = _booted_store()
	var table: Dictionary = live.field_table()
	(table[HERO_KIND] as Dictionary).erase("mana")
	# Act
	var found: Array[String] = _differences(_store_holding(table, live.required_fields()), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "hero.mana: in the snapshot, not registered"), "names hero.mana: %s" % [found])
	assert_eq(_sink.fault_count(), 0)


func test_a_removed_kind_fails_naming_that_kind() -> void:
	# Arrange: `world` not registered.
	var live: WorldState = _booted_store()
	var table: Dictionary = live.field_table()
	table.erase(WorldStructure.WORLD_KIND)
	# Act
	var found: Array[String] = _differences(_store_holding(table, live.required_fields()), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "kind world: in the snapshot, not registered"), "names kind world: %s" % [found])
	assert_eq(_sink.fault_count(), 0)


func test_an_added_field_not_in_the_snapshot_fails_naming_that_field() -> void:
	# Arrange: an addition, which is written into the snapshot in the same commit.
	var live: WorldState = _booted_store()
	var table: Dictionary = live.field_table()
	table[HERO_KIND][ADDED_FIELD] = {"state_class": StateClass.KEPT, "type": TYPE_INT, "range": [1, 50]}
	# Act
	var found: Array[String] = _differences(_store_holding(table, live.required_fields()), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "hero.luck: registered, not in the snapshot"), "names hero.luck: %s" % [found])
	assert_eq(_sink.fault_count(), 0)


func test_master_seed_not_required_fails_naming_game_chance_master_seed() -> void:
	# Arrange: `require` not called for `master_seed`.
	var live: WorldState = _booted_store()
	# Act
	var found: Array[String] = _differences(_store_holding(live.field_table(), []), _snapshot())
	# Assert
	assert_eq(found.size(), 1, "one difference: %s" % [found])
	assert_true(_names(found, "required game/chance master_seed: in the snapshot, not required"),
			"names (game/chance, master_seed): %s" % [found])
	assert_eq(_sink.fault_count(), 0)


# ---- AC-4: the check lives in one place --------------------------------------------------------

func test_no_other_suite_reads_the_snapshot() -> void:
	# Arrange
	var this_suite: String = (get_script() as Script).resource_path
	var readers: Array[String] = []
	# Act
	for path: String in _scripts_under("res://tests"):
		if path == this_suite:
			continue
		if FileAccess.get_file_as_string(path).contains(SNAPSHOT_PATH.get_file()):
			readers.append(path)
	# Assert
	assert_eq(readers, [] as Array[String], "only this suite reads %s" % SNAPSHOT_PATH.get_file())
