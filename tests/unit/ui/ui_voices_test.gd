## Interface kit story 013 (TR-ui-012; Interface foundation rules 35 and 36, AC-47 and AC-65; ADR-0011
## Decision 2 rules 3 and 4, Decision 9; lead rulings 2026-12-13): each voice's body and lines apart
## in units at each text size, plain lettering's swap of the hand face, and `body_per_em` measured
## once per face at load. The figures are the GDD's starting values; the exact number is the point.
extends "res://tests/support/test_case.gd"

const SIZES: Array[int] = [UiFormulas.TEXT_STANDARD, UiFormulas.TEXT_LARGE, UiFormulas.TEXT_LARGEST]
const READING_BODIES: Array[float] = [10.0, 15.0, 20.0]
const READING_LINES: Array[float] = [12.0, 18.0, 24.0]


## Counts the faces a `KitLook` asks for, handing back the engine's fallback face each time.
class FaceCounter:
	extends RefCounted

	var asked: int = 0

	func font_for(_face_id: StringName, _voice: StringName) -> Font:
		asked += 1
		return ThemeDB.fallback_font


func test_voices_the_reading_face_follows_the_text_size() -> void:
	for index: int in SIZES.size():
		assert_eq(UiFormulas.voice_body(&"reading", SIZES[index]), READING_BODIES[index])
		assert_eq(UiFormulas.voice_lines(&"reading", SIZES[index]), READING_LINES[index])


func test_voices_hand_and_title_keep_their_own_size_at_every_text_size() -> void:
	for text_size: int in SIZES:
		assert_eq(UiFormulas.voice_body(&"hand", text_size), 17.0)
		assert_eq(UiFormulas.voice_lines(&"hand", text_size), 20.0)
		assert_eq(UiFormulas.voice_body(&"title", text_size), 25.0)
		assert_eq(UiFormulas.voice_lines(&"title", text_size), 28.0)


func test_voices_small_capitals_are_the_standard_reading_body_at_every_text_size() -> void:
	for text_size: int in SIZES:
		assert_eq(UiFormulas.voice_body(&"small_caps", text_size), 10.0, "lead ruling: one size (rule 36)")
		assert_eq(UiFormulas.voice_lines(&"small_caps", text_size), 12.0)


func test_voices_plain_lettering_sets_the_hand_in_the_reading_face_at_large() -> void:
	for text_size: int in SIZES:
		assert_eq(UiFormulas.lettering_voice(&"hand", true), &"reading")
		assert_eq(UiFormulas.voice_body(&"hand", text_size, true), 15.0)
		assert_eq(UiFormulas.voice_lines(&"hand", text_size, true), 18.0)
		assert_eq(UiFormulas.voice_body(&"title", text_size, true), 25.0, "the title face is unchanged")
	assert_eq(UiFormulas.lettering_voice(&"hand", false), &"hand")
	assert_eq(UiFormulas.lettering_voice(&"title", true), &"title")
	assert_eq(UiFormulas.lettering_voice(&"reading", true), &"reading")


func test_voices_body_per_em_is_ascent_plus_descent_at_100_px_measured_once_at_load() -> void:
	var counter: FaceCounter = FaceCounter.new()
	var faces: Array[KitFace] = []
	for voice: StringName in KitLookSchema.VOICES:
		faces.append(KitFace.from_row({"voice": voice, "face": KitFace.FALLBACK, "note": &"stand_in"}))
	var look: KitLook = KitLook.new([] as Array[KitLookEntry], faces, [] as Array[KitTone],
			[] as Array[KitTone], 12.0, Log.new(RecordingLogSink.new()), counter.font_for)
	var font: Font = ThemeDB.fallback_font
	var expected: float = (font.get_ascent(100) + font.get_descent(100)) / 100.0
	for voice: StringName in KitLookSchema.VOICES:
		assert_almost_eq(look.body_per_em(voice), expected, 0.0001)
	assert_eq(counter.asked, KitLookSchema.VOICES.size(), "each face found once, at load")
	look.body_per_em(&"hand")
	assert_eq(counter.asked, KitLookSchema.VOICES.size(), "asking again measures nothing")


func test_voices_title_is_a_look_kind() -> void:
	assert_true(KitLookSchema.KINDS.has(&"title"))
	assert_true(KitLookSchema.KINDS.has(&"text_block"))
