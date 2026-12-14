## Heroes and party story 014, second half: Heroes and party keeps no clock (GDD rule 18; AC-20;
## ADR-0005 Decision 5: clocks are Game flow's, read through `ClockView`).
##
## A real `FrameLoop` over a `ManualClockSource` writes what Game flow writes for the level in force
## (as `hits_stopped_world_test.gd` does): Running is a world step of the frame's time; a stopping
## screen is level Stopped with a world step of 0. A `TimedModifierSource` steps in `w3_conditions`
## and times its +5 Brawn on the world clock; the module's `end_frame` runs in `f5_end_frame`.
## Frames are 1/64 s so that 10 s is a whole number of frames with no rounding.
extends "res://tests/support/test_case.gd"

## A frame of 1/64 s: exact in binary, so the source's sum of world steps reaches 10.0 exactly.
const FRAME: float = 1.0 / 64.0
const FRAMES_PER_SECOND: int = 64
## AC-20's source: +5 Brawn for 10 s of the world clock.
const BONUS: float = 5.0
const DURATION: float = 10.0
## AC-20's stopping screen, open for 60 s of drawn frames.
const STOPPED_SECONDS: int = 60
## The world runs this long before the screen opens.
const RUN_BEFORE: int = 5
## AC-20's quiet frames.
const QUIET_FRAMES: int = 1000
## Aldith's natural Brawn at the first party's spread (story 005).
const ALDITH_BRAWN: float = 14.0
const BRAWN: StringName = &"brawn"
## What a source file in `src/party/` must never read (rule 18; the story's grep).
const CLOCK_WORDS: Array[String] = ["world_step", "stage_step", "Time.", "OS.get_ticks"]
const PARTY_DIR: String = "res://src/party/"

var _rig: PartyRig
var _loop: FrameLoop
var _source: ManualClockSource
var _timed: TimedModifierSource


func before_each() -> void:
	_rig = PartyRig.new()
	_rig.build_live()
	_rig.party.end_frame(_rig.clocks)
	_rig.forget()
	_source = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, _source, _rig.clocks, Log.new(_rig.sink), false)
	_timed = TimedModifierSource.new(_rig.party, PartyRig.ALDITH, BRAWN, BONUS, DURATION)
	_loop.add_step(&"w3_conditions", _timed.step)
	_loop.add_step(&"f5_end_frame", _rig.party.end_frame)


func after_each() -> void:
	_loop.free()
	_loop = null
	_timed = null
	_rig = null


func _running(frames: int) -> void:
	_source.set_next(FRAME, FRAME)
	_loop.run_frames(frames, FRAME)


func _stopped(frames: int) -> void:
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	_loop.run_frames(frames, FRAME)


func _brawn() -> float:
	return _rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), BRAWN)


# Every value Heroes and party answers for a Live party, in one list.
func _snapshot() -> Array:
	var party: HeroesAndParty = _rig.party
	var values: Array = [party.party_state(), party.is_party_down(), party.catalogue_size()]
	for slot: int in BearerId.HERO_SLOTS:
		values.append_array([party.health_of(slot), party.mana_of(slot), party.band_of(slot), party.is_down(slot)])
		var id: BearerId = BearerId.hero(slot)
		for attribute: StringName in PartyData.ATTRIBUTES:
			values.append_array([party.natural_of(slot, attribute), party.edge_of(slot, attribute),
					party.stat_value(id, attribute), party.modifier_count(id)])
		values.append_array([party.stat_value(id, &"max_health"), party.stat_value(id, &"max_mana")])
		var record: HeroRecord = HeroRecord.new()
		party.hero_of(slot, record)
		values.append_array([record.name_text, record.calling, record.portrait_set, record.voice_set])
	values.append(party.modifier_count(BearerId.party()))
	return values


# ---- AC-20: a world-timed modifier waits out a stopped world -----------------------------------

func test_a_ten_second_modifier_outlasts_a_sixty_second_stopped_screen_and_ends_at_ten_world_seconds() -> void:
	assert_true(_timed.start(), "the source's +5 Brawn is accepted")
	assert_eq(_brawn(), ALDITH_BRAWN + BONUS)

	_running(RUN_BEFORE * FRAMES_PER_SECOND)
	_stopped(STOPPED_SECONDS * FRAMES_PER_SECOND)

	assert_true(_timed.is_on(), "still on when the screen closes")
	assert_eq(_brawn(), ALDITH_BRAWN + BONUS)
	assert_eq(_timed.elapsed(), float(RUN_BEFORE), "the stopped minute counted nothing")
	_running((10 - RUN_BEFORE) * FRAMES_PER_SECOND - 1)
	assert_true(_timed.is_on(), "one frame short of 10 world seconds")
	_running(1)
	assert_false(_timed.is_on(), "gone at 10 world seconds in all")
	assert_eq(_brawn(), ALDITH_BRAWN)
	assert_eq(_rig.faults(), [] as Array[String])


func test_the_modifier_ending_announces_only_brawns_stat_changed() -> void:
	_timed.start()
	_rig.forget()

	_running(10 * FRAMES_PER_SECOND)

	assert_eq(_rig.heard.size(), 1, str(_rig.heard))
	if _rig.heard.size() == 1:
		assert_eq(_rig.heard[0], [&"stat_changed", BearerId.hero(PartyRig.ALDITH).describe(), BRAWN,
				ALDITH_BRAWN + BONUS, ALDITH_BRAWN])


func test_pools_change_while_the_world_is_stopped() -> void:
	_stopped(1)
	var answer: PoolAnswer = PoolAnswer.new()

	_rig.party.party_pools().change_health(PartyRig.CORM, -10, &"blow", answer)

	assert_eq(_rig.clocks.world_step(), 0.0)
	assert_eq(answer.applied, -10, "a menu use while stopped (rule 18)")


# ---- AC-20: no calls, no change ----------------------------------------------------------------

func test_a_thousand_running_frames_with_no_calls_change_nothing_and_announce_nothing() -> void:
	var before: Array = _snapshot()

	_running(QUIET_FRAMES)

	assert_eq(_snapshot(), before)
	assert_eq(_rig.heard, [], "nothing announced")
	assert_eq(_rig.deferrer.pending(), 0, "nothing queued")
	assert_eq(_rig.faults(), [] as Array[String])


func test_a_thousand_stopped_frames_with_no_calls_change_nothing_either() -> void:
	var before: Array = _snapshot()

	_stopped(QUIET_FRAMES)

	assert_eq(_snapshot(), before)
	assert_eq(_rig.heard, [])


# ---- rule 18: no clock in the source -----------------------------------------------------------

func test_no_source_file_in_src_party_reads_a_clock() -> void:
	var found: Array[String] = _clock_reads(PARTY_DIR)

	assert_eq(found, [] as Array[String], "Heroes and party keeps no clock")


func test_the_clock_search_finds_a_planted_read() -> void:
	var line: String = "\tvar now: int = Time.get_ticks_msec()"

	assert_eq(_reads_in_text(line, "planted.gd"), ["planted.gd:1: Time."] as Array[String])


# Every `file:line: word` in a `.gd` file under `dir` that names a clock word.
func _clock_reads(dir: String) -> Array[String]:
	var found: Array[String] = []
	var names: PackedStringArray = DirAccess.get_files_at(dir)
	assert_true(names.size() > 0, "src/party/ has files")
	for file_name: String in names:
		if not file_name.ends_with(".gd"):
			continue
		found.append_array(_reads_in_text(FileAccess.get_file_as_string(dir + file_name), file_name))
	return found


func _reads_in_text(text: String, file_name: String) -> Array[String]:
	var found: Array[String] = []
	var lines: PackedStringArray = text.split("\n")
	for at: int in lines.size():
		for word: String in CLOCK_WORDS:
			if lines[at].contains(word):
				found.append("%s:%d: %s" % [file_name, at + 1, word])
	return found
