## Sound story 017 (TR-sound-016, TR-sound-013): every shipped definition and take keeps the
## period's limits and the no-warning-loop rule (GDD rules 3, 20, 25; AC-04, AC-22 data half,
## AC-27; ADR-0012 Validation 12). A fixture with one planted fault of each kind is listed once each.
extends "res://tests/support/test_case.gd"

const DEFS_FILE: String = "res://assets/data/sound/sound_defs.json"
const KIT_FILE: String = "res://assets/data/ui/ui_sounds.json"
const KNOBS_FILE: String = "res://assets/data/sound/sound_knobs.json"
const FIXTURE_FILE: String = "res://tests/fixtures/sound/planted_faults.json"
const FIXTURE_PERIOD_RATE: int = 22050
const HIGH_RATE: int = 44100


## Fixture takes held in memory: mono or stereo, at the period rate or above it.
class FixtureTakes extends TakeLoader:
	func load_take(path: String) -> AudioStream:
		if path.ends_with("absent.wav"):
			return null
		var wav: AudioStreamWAV = AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.stereo = path.contains("stereo")
		wav.mix_rate = 44100 if path.contains("high") else 22050
		wav.data = PackedByteArray([0, 0, 0, 0])
		return wav


func _rows_of(file: String) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	assert_true(parsed is Dictionary, file)
	return (parsed as Dictionary)["rows"] if parsed is Dictionary else []


func _period_rate() -> int:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(KNOBS_FILE))
	return int((parsed as Dictionary)["knobs"]["period_rate"]) if parsed is Dictionary else 0


func _count(lines: Array[String], kind: String) -> int:
	var count: int = 0
	for line: String in lines:
		if line.begins_with(kind + ":"):
			count += 1
	return count


func test_the_shipped_definitions_and_takes_list_no_fault() -> void:
	var rows: Array = _rows_of(DEFS_FILE)
	rows.append_array(_rows_of(KIT_FILE))
	assert_false(rows.is_empty())
	assert_ge(float(_period_rate()), 1.0, "period_rate read from the knobs file")
	var found: Array[String] = SoundDataCheck.check(rows, ResTakeLoader.new(), _period_rate())
	assert_eq(found, [] as Array[String], str(found))


func test_the_planted_fixture_lists_each_fault_once() -> void:
	var found: Array[String] = SoundDataCheck.check(_rows_of(FIXTURE_FILE), FixtureTakes.new(), FIXTURE_PERIOD_RATE)
	assert_eq(found.size(), 6, str(found))
	for kind: String in [SoundDataCheck.MISSING_TAKE, SoundDataCheck.NOT_MONO, SoundDataCheck.OVER_PERIOD_RATE,
			SoundDataCheck.WARNING_LOOP, SoundDataCheck.CREATURE_NOT_EFFECTS, SoundDataCheck.BAD_NAME]:
		assert_eq(_count(found, kind), 1, "%s once: %s" % [kind, str(found)])
	for line: String in found:
		assert_false(line.contains("fixture.fine"), "the clean row is not listed")
