## The kit's look, built at stage 10 from the catalogue's sealed rows (ADR-0011 Decision 3): each
## piece kind's entry per state, the voices' faces, rule 7's inks, the ground tones and
## `pointer_size`. `check_faces` is rule 38's Boot check (Decision 9).
class_name KitLook
extends RefCounted

## Rule 38's letters (lead ruling 2026-12-13): U+0020 to U+017F, less the control characters.
const LETTER_FIRST: int = 0x20
const LETTER_LAST: int = 0x17F
const CONTROL_FIRST: int = 0x7F
const CONTROL_LAST: int = 0x9F
const _TAG: StringName = &"ui"

var _entries: Dictionary = {}  # "kind|look" -> KitLookEntry
var _faces: Dictionary = {}  # voice -> Font
var _inks: Dictionary = {}  # ink -> Color
var _grounds: Dictionary = {}  # ground -> Color
var _pointer_size: float
var _logger: Log


## Builds the look from the catalogue's records. `font_for(face_id, voice) -> Font` finds a face;
## unset, `fallback` is the engine's fallback face and any other ident loads `KitFace.face_path`.
func _init(entries: Array[KitLookEntry], faces: Array[KitFace], inks: Array[KitTone], grounds: Array[KitTone],
		pointer_size_u: float, logger: Log, font_for: Callable = Callable()) -> void:
	_logger = logger
	_pointer_size = pointer_size_u
	for row: KitLookEntry in entries:
		_entries["%s|%d" % [row.kind, row.look]] = row
	for row: KitFace in faces:
		var font: Font = font_for.call(row.face_id, row.voice) if font_for.is_valid() else _load_face(row.face_id)
		if font == null:
			_logger.fault(_TAG, "the %s voice's face %s could not be loaded" % [row.voice, row.face_id])
			font = ThemeDB.fallback_font
		_faces[row.voice] = font
	for row: KitTone in inks:
		_inks[row.id] = row.color
	for row: KitTone in grounds:
		_grounds[row.id] = row.color


## The entry of `kind` in `look` (a `KitPiece.Look` value), or null when the data has none.
func entry(kind: StringName, look: int) -> KitLookEntry:
	return _entries.get("%s|%d" % [kind, look])


## The face of `voice`; the engine's fallback face when the data names none.
func face(voice: StringName) -> Font:
	return _faces.get(voice, ThemeDB.fallback_font)


## The colour of rule 7's `ink_id`.
func ink(ink_id: StringName) -> Color:
	return _inks.get(ink_id, Color.MAGENTA)


## The flat tone of `ground_id`.
func ground(ground_id: StringName) -> Color:
	return _grounds.get(ground_id, Color.MAGENTA)


## The pointer's height in units (`pointer_size`).
func pointer_size() -> float:
	return _pointer_size


## Rule 38's Boot check: every voice's face must have every letter. Each face lacking any is
## reported as a fault; returns how many faces failed.
func check_faces() -> int:
	var failed: int = 0
	for voice: StringName in _faces:
		var missing: PackedStringArray = missing_letters(_faces[voice])
		if not missing.is_empty():
			failed += 1
			_logger.fault(_TAG, "the %s voice's face lacks %d of rule 38's letters, first %s" % [voice, missing.size(), missing[0]])
	return failed


## Rule 38's letters as code points.
static func letters() -> PackedInt32Array:
	var found: PackedInt32Array = PackedInt32Array()
	for code: int in range(LETTER_FIRST, LETTER_LAST + 1):
		if code < CONTROL_FIRST or code > CONTROL_LAST:
			found.append(code)
	return found


## The letters of rule 38 that `font` lacks, each as `U+XXXX`.
static func missing_letters(font: Font) -> PackedStringArray:
	var missing: PackedStringArray = PackedStringArray()
	for code: int in letters():
		if not font.has_char(code):
			missing.append("U+%04X" % code)
	return missing


static func _load_face(face_id: StringName) -> Font:
	if face_id == KitFace.FALLBACK:
		return ThemeDB.fallback_font
	var path: String = KitFace.face_path(face_id)
	return load(path) as Font if ResourceLoader.exists(path) else null
