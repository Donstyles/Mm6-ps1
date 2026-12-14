## The one row shape of every module's `<slug>_stats.json` (GDD rule 12; ADR-0007's TR-party-008
## row; ADR-0018 Decision 3), so each stats file is checked the same way. Static and pure: a
## module's `Schema` declares its stats table with `spec` and seals the rows with
## `StatDef.from_row`.
##
## The row: `name`, `bearer` (`hero`, `party`, `creature`), `base` (one of the five kinds, or the
## subset the module may use), `base_value`, `per_edge` and `attribute` (both only for a `per_edge`
## base; absent they are 0 and none), `lowest`, `highest`, `step` (`whole`, `hundredths`), `tier`
## (whole, 0 to 3) and `owner`, keyed by `name` and `bearer`. Each row is also refused when its
## lowest lies above its highest, a `constant` base lies outside its limits, a `per_edge` base
## names no attribute, or a `whole` stat holds a fraction. The tier rule, repeats across files and
## closing are Heroes and party's at stage 9 (`HeroesAndParty.register_stats`).
##
## Example (in a module's `Schema._init`):
## [codeblock]
## table_file(STATS_FILE_ID, 1, true,
## 		StatRows.spec(STATS_FILE_ID, _OWNER, StatRows.SHARED_BASES), StatDef.from_row)
## [/codeblock]
class_name StatRows
extends RefCounted

## The three kinds of bearer (rule 12).
const BEARERS: Array[StringName] = [&"hero", &"party", &"creature"]
## The five kinds of base (ADR-0018 Decision 3).
const BASES: Array[StringName] = [&"natural", &"constant", &"per_edge", &"calling", &"creature"]
## The bases any module may use: every kind but `calling`, which is Heroes and party's own
## (formulas 3 and 4; story 001).
const SHARED_BASES: Array[StringName] = [&"natural", &"constant", &"per_edge", &"creature"]
## The two steps (rule 12).
const STEPS: Array[StringName] = [StatDef.WHOLE, StatDef.HUNDREDTHS]
## `per_edge` when the row has none.
const NO_PER_EDGE: float = 0.0
## `attribute` when the row has none.
const NO_ATTRIBUTE: StringName = &""
## The lowest tier (rule 12: the attributes).
const TIER_LOWEST: int = 0
## The highest tier (rule 12: the party's stats).
const TIER_HIGHEST: int = 3
## The widest a stat's written values may go (both limits, the base, the amount per edge).
const VALUE_LIMIT: float = 1000.0

const _PER_EDGE: StringName = &"per_edge"
const _CONSTANT: StringName = &"constant"


## The stats table's `RowSpec` for file `file_id`, its fields owned by `owner_gdd`, with `bases`
## the base words the file may use (`BASES` for Heroes and party, `SHARED_BASES` for any other).
static func spec(file_id: StringName, owner_gdd: StringName, bases: Array[StringName]) -> RowSpec:
	var rows: RowSpec = RowSpec.new()
	rows.ident(&"name").means("The stat's name (H&P rule 12).").owned_by(owner_gdd)
	rows.word(&"bearer", BEARERS).means("The kind of bearer (H&P rule 12).").owned_by(owner_gdd)
	rows.word(&"base", bases).means("How the base is found (ADR-0018 Decision 3).").owned_by(owner_gdd)
	rows.number(&"base_value", 0.0, VALUE_LIMIT).means("The base when base is constant, in lowest to highest.").owned_by(owner_gdd)
	rows.number(&"per_edge", -VALUE_LIMIT, VALUE_LIMIT).optional(NO_PER_EDGE) \
			.means("The amount per point of edge when base is per_edge (ADR-0018 Decision 3); absent, 0.").owned_by(owner_gdd)
	rows.ident(&"attribute").optional(NO_ATTRIBUTE) \
			.means("The attribute whose edge a per_edge base reads; absent, none.").owned_by(owner_gdd)
	rows.number(&"lowest", 0.0, VALUE_LIMIT).means("The lowest final value.").owned_by(owner_gdd)
	rows.number(&"highest", 0.0, VALUE_LIMIT).means("The highest final value.").owned_by(owner_gdd)
	rows.word(&"step", STEPS).means("Whole numbers or hundredths (H&P rule 12, formula 1).").owned_by(owner_gdd)
	rows.whole(&"tier", TIER_LOWEST, TIER_HIGHEST).means("The stat's tier (H&P rule 12).").owned_by(owner_gdd)
	rows.ident(&"owner").means("The owning module.").owned_by(owner_gdd)
	rows.keyed_by([&"name", &"bearer"] as Array[StringName])
	rows.check_row(refuse_limits_crossed.bind(file_id))
	rows.check_row(refuse_constant_outside_limits.bind(file_id))
	rows.check_row(refuse_per_edge_without_attribute.bind(file_id))
	rows.check_row(refuse_fraction_in_whole_stat.bind(file_id))
	return rows


## A stat's lowest must not lie above its highest. Refuses the row naming `<file>.<name>.lowest`.
static func refuse_limits_crossed(row: Dictionary, out: CheckSink, file_id: StringName) -> void:
	if float(row["lowest"]) > float(row["highest"]):
		out.refuse_row("%s.%s.lowest" % [file_id, row["name"]], "lowest at most highest (%s)" % row["highest"], row["lowest"])


## A `constant` base must lie within its limits. Refuses the row naming `<file>.<name>.base_value`.
static func refuse_constant_outside_limits(row: Dictionary, out: CheckSink, file_id: StringName) -> void:
	if StringName(row["base"]) != _CONSTANT:
		return
	var value: float = float(row["base_value"])
	if value < float(row["lowest"]) or value > float(row["highest"]):
		out.refuse_row("%s.%s.base_value" % [file_id, row["name"]],
				"lowest to highest (%s to %s)" % [row["lowest"], row["highest"]], value)


## A `per_edge` base must name the attribute it reads. Refuses the row naming
## `<file>.<name>.attribute`.
static func refuse_per_edge_without_attribute(row: Dictionary, out: CheckSink, file_id: StringName) -> void:
	if StringName(row["base"]) == _PER_EDGE and StringName(row.get("attribute", NO_ATTRIBUTE)) == NO_ATTRIBUTE:
		out.refuse_row("%s.%s.attribute" % [file_id, row["name"]], "an attribute for a per_edge base", "none")


## A `whole` stat's base, limits and amount per edge must be whole numbers (rule 12, formula 1).
## Refuses the row naming the first field that is not.
static func refuse_fraction_in_whole_stat(row: Dictionary, out: CheckSink, file_id: StringName) -> void:
	if StringName(row["step"]) != StatDef.WHOLE:
		return
	for field: String in ["base_value", "lowest", "highest", "per_edge"]:
		var value: float = float(row.get(field, NO_PER_EDGE))
		if value != floorf(value):
			out.refuse_row("%s.%s.%s" % [file_id, row["name"], field], "a whole number for a whole stat", value)
			return
