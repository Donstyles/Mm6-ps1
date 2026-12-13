## Game flow's data: the knobs file `flow_tuning` and the mode table `flow_modes` (GDD Tuning
## Knobs and rule 11; ADR-0007 Decision 2) and `flow_options`, the player option `pause_on_focus_loss`
## (rows into `settings_options`). All three are required.
class_name FlowSchema
extends Schema

const _KINDS: Array[StringName] = [&"base", &"overlay"]
const _LEVELS: Array[StringName] = [&"running", &"staged", &"stopped"]
## The input context no action uses, so Input's action rows never list it; Blocked answers nothing.
const _NO_ACTION_CONTEXT: StringName = &"blocked"


## Declares `assets/data/flow/flow_tuning.json`, `flow_modes.json` and `flow_options.json`.
func _init() -> void:
	super(&"flow")
	# A knob outside its safe range is held to the nearest limit and reported (CLAMP); a wrong
	# kind (a fraction in a whole knob, a word) refuses the file, as Decision 5 case b says.
	var knobs: RowSpec = RowSpec.new()
	knobs.number(&"max_world_step", 0.05, 0.20, &"s").on_bad(Schema.Bad.CLAMP) \
		.means("Most world seconds one frame may advance, after a hitch (formula 2).") \
		.owned_by(&"game-flow")
	knobs.number(&"slow_max_duration", 0.1, 3.0, &"s").on_bad(Schema.Bad.CLAMP) \
		.means("Longest a slow request may hold the world slow (rule 7).") \
		.owned_by(&"game-flow")
	knobs.number(&"resume_delay", 0.0, 1.0, &"s").on_bad(Schema.Bad.CLAMP) \
		.means("Seconds the world waits after the level returns to Running (rule 15).") \
		.owned_by(&"game-flow")
	knobs.whole(&"max_stack_depth", 4, 10, &"modes").on_bad(Schema.Bad.CLAMP) \
		.means("Most modes the stack may hold (rule 3).") \
		.owned_by(&"game-flow")
	knobs.number(&"loading_stall_time", 10.0, 120.0, &"s").on_bad(Schema.Bad.CLAMP) \
		.means("Seconds a load may run before the player is offered a way out (rule 18).") \
		.owned_by(&"game-flow")
	knobs.number(&"party_down_hold", 0.5, 4.0, &"s").on_bad(Schema.Bad.CLAMP) \
		.means("Seconds the stand-in Defeat watches the fallen party (rule 11b).") \
		.owned_by(&"game-flow")
	knobs_file(&"flow_tuning", 1, true, knobs, FlowTuning.from_row)

	var rows: RowSpec = RowSpec.new().keyed_by([&"mode_id"] as Array[StringName])
	rows.ident(&"mode_id").means("The mode's name (rule 2).")
	rows.word(&"kind", _KINDS).means("Base or overlay (rule 3).")
	rows.word(&"level", _LEVELS).means("The pause level the mode holds (rule 4).")
	rows.ident(&"context").optional(&"") \
		.means("The input context; needed when the mode has no phases (rule 2).")
	rows.list_of(&"phases", RowSpec.new().ident(&"phase"), 0, 8).optional([]) \
		.means("The named phases, in order (rule 2a).")
	rows.list_of(&"phase_contexts", RowSpec.new().ident(&"context"), 0, 8).optional([]) \
		.means("The input context of each phase, one for each phase.")
	rows.list_of(&"phase_plates", RowSpec.new().flag(&"plates"), 0, 8).optional([]) \
		.means("Whether the HUD shows its plates in each phase; none given means false for all.")
	rows.list_of(&"entered_from", RowSpec.new().ident(&"mode"), 1, 32) \
		.means("Modes this one may be entered from, or launch, any_with_pause_menu, any_but_boot.")
	rows.flag(&"pause_menu").means("Whether the pause menu may open over the mode.")
	rows.whole(&"priority", 0, 1000, &"rank") \
		.means("Used only when two modes are asked for in one frame (rule 9).")
	rows.list_of(&"choices", RowSpec.new().ident(&"choice"), 0, 8).optional([]) \
		.means("The choices ModeChoices accepts, for modes Game flow owns.")
	rows.check_row(_check_row)
	table_file(&"flow_modes", 1, true, rows, ModeRow.from_row)
	extra_rows_file(&"flow_options", 1, true, &"settings_options")
	check_across(_check_contexts)


# One entry at most: the first fault of the row refuses it.
func _check_row(row: Dictionary, out: CheckSink) -> void:
	var id: String = String(row["mode_id"])
	var phases: Array = row["phases"]
	if phases.is_empty():
		if row["context"] == &"":
			out.refuse_row(id, "a context for a mode without phases", "none")
		return
	if (row["phase_contexts"] as Array).size() != phases.size():
		out.refuse_row(id, "one phase context for each phase", "%d for %d phases" % [(row["phase_contexts"] as Array).size(), phases.size()])
		return
	var plates: int = (row["phase_plates"] as Array).size()
	if plates != 0 and plates != phases.size():
		out.refuse_row(id, "no plates, or one for each phase", "%d for %d phases" % [plates, phases.size()])


# Step 5 (rule 2): every mode's input context, and each phase's, is one Input has. Input's
# contexts are read from its action rows through the view, never from Input's code. Skipped when
# Input has no rows (its schema is not loaded). A fault is named here with the mode's id.
func _check_contexts(view: DataView, out: CheckSink) -> void:
	var known: Array[StringName] = [_NO_ACTION_CONTEXT]
	var input_rows: Array[Dictionary] = view.rows_of_table(&"input_actions")
	if input_rows.is_empty():
		return
	for input_row: Dictionary in input_rows:
		for context: Variant in input_row["contexts"]:
			if not known.has(StringName(context)):
				known.append(StringName(context))
	for row: Dictionary in view.rows_of_table(&"flow_modes"):
		var used: Array = [row["context"]]
		used.append_array(row["phase_contexts"])
		for context: Variant in used:
			if StringName(context) != &"" and not known.has(StringName(context)):
				out.refuse_row("flow_modes.%s.context" % row["mode_id"], "an input context of Input's", context)
