## Heroes and party's data (ADR-0007 TR-party-002 and TR-party-008 rows; ADR-0018 Decision 3 and
## Key Interfaces), four files under `assets/data/party/`, all required:
## - `party_knobs.json`: every Tuning Knobs value, whole, sealed `PartyTuning`; a value outside its
##   GDD safe range or missing refuses the file (no `on_bad`), and so do the two knob pairs:
##   `attr_natural_max` above `attr_final_max`, and `grave_pct` not below `hurt_pct`;
## - `party_callings.json`: rule 3's six callings, sealed `CallingDef`, each with the working name a
##   hero loaded with an empty name takes (`default_hero_name`, 1 to `DEFAULT_NAME_MAX` characters,
##   cut to `hero_name_max` when used; story 020); a spread not adding up to
##   `start_attr_total`, a calling number outside its safe range, or mana numbers on a calling
##   that casts nothing refuse that calling (a row check);
## - `party_first_party.json`: rule 22's heroes, sealed `FirstHeroDef`; a hero's `calling` is a
##   `ref`; its `name_text` is plain `text` (the player's words, 1 to `hero_name_max`
##   characters; lead ruling 2026-12-14), and a name outside that refuses the hero; a first party left under four
##   heroes once its bad rows are refused refuses the file, so Boot stops (Edge Cases; ruling R97);
## - `party_stats.json`: the party's own nine stat rows in the shared stat-row shape (rule 12;
##   `StatRows`, every base kind allowed, `calling` being H&P's own), keyed by name and bearer,
##   sealed `StatDef` (story 004).
##
## The spread check reads a knob. A row check sees only its row, so the knobs file's own row check
## notes `start_attr_total` on this instance; the catalog checks every knobs file before any table
## (ADR-0007 Decision 6), so the note is there when the tables are read. When the knobs file is
## refused the check is skipped: Boot stops already. One instance serves one `load_all`
## (lead-accepted 2026-12-14).
##
## Example (a test; App lists it in `BootStages.shipped_schemas()`):
## [codeblock]
## var report: ValidationReport = catalog.load_all("res://assets/data", [PartySchema.new()])
## var tuning: PartyTuning = catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
## var callings: Array[CallingDef] = catalog.records(PartySchema.CALLINGS_FILE_ID)
## [/codeblock]
class_name PartySchema
extends Schema

## The knobs file's id.
const KNOBS_FILE_ID: StringName = &"party_knobs"
## The callings table's id.
const CALLINGS_FILE_ID: StringName = &"party_callings"
## The first party table's id.
const FIRST_PARTY_FILE_ID: StringName = &"party_first_party"
## The stat rows file's id.
const STATS_FILE_ID: StringName = &"party_stats"
## The party is four heroes in slots 1 to 4 (rule 1). A rule of the GDD, not a knob.
const HEROES: int = 4
## The longest `default_hero_name`: `hero_name_max`'s highest safe value. Not tied to the knob, so
## lowering `hero_name_max` never refuses a calling; the build cuts the name to the knob (story 020).
const DEFAULT_NAME_MAX: int = 16
## The seven attributes, in rule 4's order. Ids are words; the shown names are text keys.
const ATTRIBUTES: Array[StringName] = [&"brawn", &"aim", &"quickness", &"grit", &"wits", &"spirit", &"fortune"]

const _OWNER: StringName = &"heroes-and-party"
const _NOT_NOTED: int = -1

var _start_attr_total: int = _NOT_NOTED


## Declares the four files.
func _init() -> void:
	super(&"party")
	knobs_file(KNOBS_FILE_ID, 1, true, _knobs(), PartyTuning.from_row)
	table_file(CALLINGS_FILE_ID, 1, true, _calling_rows(), CallingDef.from_row)
	table_file(FIRST_PARTY_FILE_ID, 1, true, _hero_rows(), FirstHeroDef.from_row)
	table_file(STATS_FILE_ID, 1, true, StatRows.spec(STATS_FILE_ID, _OWNER, StatRows.BASES), StatDef.from_row)
	check_across(refuse_first_party_short)


## Tuning Knobs: `attr_natural_max` must not exceed `attr_final_max` (AC-32), and `grave_pct` must
## be below `hurt_pct` (formula 5; AC-13). Either refuses the file naming both knobs.
static func refuse_broken_pairs(values: Dictionary, out: CheckSink) -> void:
	var natural_max: int = int(values["attr_natural_max"])
	var final_max: int = int(values["attr_final_max"])
	if natural_max > final_max:
		out.refuse_file("knobs.attr_natural_max and attr_final_max", "attr_natural_max at most attr_final_max",
				"%d above %d" % [natural_max, final_max])
	var grave: int = int(values["grave_pct"])
	var hurt: int = int(values["hurt_pct"])
	if grave >= hurt:
		out.refuse_file("knobs.grave_pct and hurt_pct", "grave_pct below hurt_pct", "%d not below %d" % [grave, hurt])


## Rule 3: a calling's spread must add up to `total` (`start_attr_total`); otherwise the calling
## is refused, one report naming it. Example: Warden 14 + 12 + 9 + 16 + 9 + 12 + 12 = 84.
static func refuse_spread_off_total(row: Dictionary, total: int, out: CheckSink) -> void:
	var spread: Dictionary = row["spread"]
	var sum: int = 0
	for key: Variant in spread:
		sum += int(spread[key])
	if sum != total:
		out.refuse_row("%s.%s.spread" % [CALLINGS_FILE_ID, row["id"]], "a spread adding up to start_attr_total (%d)" % total, sum)


## Formula 4: a calling that casts nothing has a mana base of 0, so its `base_mana` and
## `mana_per_point` must both be 0; otherwise the calling is refused naming the field.
static func refuse_mana_without_casting(row: Dictionary, out: CheckSink) -> void:
	if StringName(row["casting"]) != &"":
		return
	for field: String in ["base_mana", "mana_per_point"]:
		if int(row[field]) != 0:
			out.refuse_row("%s.%s.%s" % [CALLINGS_FILE_ID, row["id"], field], "0 for a calling that casts nothing (formula 4)", row[field])
			return


## Edge Cases, ruling R97: a first party left with fewer than four heroes once its bad rows are
## refused refuses its file, and Boot stops (Game flow rule 18).
static func refuse_first_party_short(view: DataView, out: CheckSink) -> void:
	var count: int = view.rows_of_table(FIRST_PARTY_FILE_ID).size()
	if count < HEROES:
		out.refuse_file(String(FIRST_PARTY_FILE_ID), "%d heroes in slots 1 to %d" % [HEROES, HEROES], "%d heroes" % count)


func _note_knobs(values: Dictionary, _out: CheckSink) -> void:
	_start_attr_total = int(values.get(&"start_attr_total", _NOT_NOTED))


func _check_spread(row: Dictionary, out: CheckSink) -> void:
	if _start_attr_total != _NOT_NOTED:
		refuse_spread_off_total(row, _start_attr_total, out)


func _knobs() -> RowSpec:
	var k: RowSpec = RowSpec.new()
	_knob(k, &"attr_baseline", 8, 12, "The value of an ordinary person; edge 0 starts here (formula 2).")
	_knob(k, &"attr_step", 2, 6, "Points of attribute per point of edge (formula 2); below 1 would divide by zero.")
	_knob(k, &"attr_natural_max", 30, 70, "Highest natural attribute (rule 4); not above attr_final_max.")
	_knob(k, &"attr_final_max", 60, 99, "Highest final attribute (rule 4).")
	_knob(k, &"attr_min", 1, 1, "Lowest attribute (rule 4). Not a knob: fixed at 1, kept as data.")
	_knob(k, &"start_attr_total", 70, 98, "What every calling's starting spread adds up to (rule 3).")
	_knob(k, &"pool_limit_cap", 500, 999, "Highest health or mana limit (formulas 3 and 4).")
	_knob(k, &"hurt_pct", 40, 75, "At or below this share of the limit a hero is Hurt (formula 5); above grave_pct.")
	_knob(k, &"grave_pct", 10, 40, "At or below this share of the limit a hero is Grave (formula 5).")
	_knob(k, &"flat_limit_low", -999, -1, "Lowest flat modifier (rule 13); wide by design, catches faulty data.")
	_knob(k, &"flat_limit_high", 1, 999, "Highest flat modifier (rule 13); wide by design, catches faulty data.")
	_knob(k, &"pct_limit_low", -100, -100, "Lowest percent modifier (rule 13); fixed at -100.")
	_knob(k, &"pct_limit_high", 200, 500, "Highest percent modifier (rule 13).")
	_knob(k, &"max_modifiers_per_bearer", 64, 256, "Most modifiers one bearer holds (rule 13).")
	_knob(k, &"hero_name_max", 8, 16, "Most characters in a hero's name (rule 2).")
	k.check_row(refuse_broken_pairs)
	k.check_row(_note_knobs)
	return k


func _calling_rows() -> RowSpec:
	var rows: RowSpec = RowSpec.new()
	rows.ident(&"id").means("The calling's id; its name is the text key party.calling.<id>.name (rule 3).").owned_by(_OWNER)
	rows.whole(&"base_health", 10, 80).means("Base health (formula 3).").owned_by(_OWNER)
	rows.whole(&"health_per_grit", 1, 6).means("Health per point of final Grit (formula 3).").owned_by(_OWNER)
	rows.word(&"casting", [&"", &"wits", &"spirit"] as Array[StringName]) \
			.means("The casting attribute: empty for none, wits or spirit (rule 3).").owned_by(_OWNER)
	rows.whole(&"base_mana", 0, 40).means("Base mana (formula 4); 0 when the calling casts nothing.").owned_by(_OWNER)
	rows.whole(&"mana_per_point", 0, 5).means("Mana per point of the casting attribute (formula 4); 0 when it casts nothing.").owned_by(_OWNER)
	var spread: RowSpec = RowSpec.new()
	for attribute: StringName in ATTRIBUTES:
		spread.whole(attribute, -WHOLE_LIMIT, WHOLE_LIMIT).lo_from_knob(KNOBS_FILE_ID, &"attr_min") \
				.hi_from_knob(KNOBS_FILE_ID, &"attr_natural_max") \
				.means("Starting natural %s, attr_min to attr_natural_max (rules 3 and 4)." % attribute).owned_by(_OWNER)
	rows.object(&"spread", spread, CallingDef.spread_from_row) \
			.means("The starting spread; adds up to start_attr_total (rule 3).").owned_by(_OWNER)
	rows.text(&"default_hero_name", 1, DEFAULT_NAME_MAX) \
			.means("The name a hero loaded with an empty name takes, cut to hero_name_max when used (Edge Cases; story 020).").owned_by(_OWNER)
	rows.text_keys_from_id(PackedStringArray([CallingDef.NAME_KEY_PATTERN]))
	rows.check_row(refuse_mana_without_casting)
	rows.check_row(_check_spread)
	return rows


func _hero_rows() -> RowSpec:
	var rows: RowSpec = RowSpec.new()
	rows.whole(&"slot", 1, HEROES).means("The hero's slot, 1 to 4 (rule 1).").owned_by(_OWNER)
	rows.text(&"name_text", 1, WHOLE_LIMIT).hi_from_knob(KNOBS_FILE_ID, &"hero_name_max") \
			.means("The hero's name, the player's words, 1 to hero_name_max characters (rules 2 and 22).").owned_by(_OWNER)
	rows.ref(&"calling", CALLINGS_FILE_ID).means("The hero's calling (rule 22).").owned_by(_OWNER)
	rows.ident(&"portrait_set").means("The hero's portrait set (rule 2).").owned_by(_OWNER)
	rows.ident(&"voice_set").means("The hero's voice set (rule 2).").owned_by(_OWNER)
	rows.keyed_by([&"slot"] as Array[StringName])
	return rows



func _knob(k: RowSpec, key: StringName, lo: int, hi: int, meaning: String) -> void:
	k.whole(key, lo, hi).means(meaning).owned_by(_OWNER)
