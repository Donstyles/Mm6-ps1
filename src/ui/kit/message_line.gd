## Rule 25's message line as a model (ADR-0011 Decision 6): `post(key, args)` from a step or an
## answer; the kit times it by formula 6 in `Kit.present` (`present(now)`, interface seconds), and
## the HUD draws what `showing` lists (its rule 29). At most `message_lines_max` show at once,
## counted in messages; later ones wait in the order asked; a message (the same key and values)
## posted while it shows shows once and its time starts again. A message's time is measured from
## the `present` that shows it, by the length of its words as shown, in the player's language. A
## message posted while the same one waits folds into it (story 025 lead ruling 1). Held (a sheet on
## top, `set_held`), nothing is drawn and no waiting one shows, while times run on; the first
## `present` after the hold shows the waiting ones on the free lines. `drop_all` (a base mode change,
## ruling R88) drops every message, showing or waiting, for good. Emits no signal.
##
## Example:
## [codeblock]
## var line: MessageLine = MessageLine.new(knobs, text)
## line.post(&"ui.door_barred")   # from a step
## line.present(clocks.interface_time())   # Kit.present
## [/codeblock]
class_name MessageLine
extends RefCounted

# One message, waiting or showing.
class _Message:
	extends RefCounted

	var key: StringName = &""
	var args: Dictionary = {}
	var words: String = ""
	var time_s: float = 0.0
	var shown_at: float = 0.0
	var restart: bool = false

	func same(other_key: StringName, other_args: Dictionary) -> bool:
		return key == other_key and args == other_args


var _knobs: KitKnobs = null
var _text: Text = null
var _showing: Array[_Message] = []
var _waiting: Array[_Message] = []
var _held: bool = false


## Builds a line timed by `knobs` (formula 6's four times, `message_lines_max`) whose words come
## from `text`; with no `text` a message's words are empty and it shows for `message_min`.
func _init(knobs: KitKnobs, text: Text) -> void:
	_knobs = knobs
	_text = text


## Asks for a message: the words of `key` with `args`. One now showing with the same key and values
## has its time start again at the next `present`; one waiting with them takes the post (it shows
## once); any other waits for a free line.
func post(key: StringName, args: Dictionary = {}) -> void:
	for message: _Message in _showing:
		if message.same(key, args):
			message.restart = true
			return
	for message: _Message in _waiting:
		if message.same(key, args):
			return
	var made: _Message = _Message.new()
	made.key = key
	made.args = args.duplicate()
	_waiting.append(made)


## The kit's `present` (ADR-0011 Decision 6): restarts the times of repeated messages, removes those
## whose formula 6 time has passed by `now` (interface seconds), then shows waiting ones, in order,
## on the free lines, unless held. Returns how many it showed now (rule 41's message cue counts them).
func present(now: float) -> int:
	for message: _Message in _showing:
		if message.restart:
			message.restart = false
			message.shown_at = now
	var index: int = _showing.size() - 1
	while index >= 0:
		var message: _Message = _showing[index]
		if now - message.shown_at + UiFormulas.TIME_EPS >= message.time_s:
			_showing.remove_at(index)
		index -= 1
	var lines_max: int = _knobs.message_lines_max if _knobs != null and not _held else 0
	var shown: int = 0
	while _showing.size() < lines_max and not _waiting.is_empty():
		var next: _Message = _waiting.pop_front()
		next.words = _text.line(next.key, next.args) if _text != null else ""
		next.time_s = _time_for(next.words.length())
		next.shown_at = now
		_showing.append(next)
		shown += 1
	return shown


## Rule 25 (ADR-0011 Decision 6): `held` true while a sheet is on top, set by the kit's step from
## its recorded mode changes. Held, `showing` and `showing_words` list nothing and `present` shows no
## waiting message; the times of those showing still run on the interface clock.
func set_held(held: bool) -> void:
	_held = held


## True while a sheet holds the line.
func is_held() -> bool:
	return _held


## Ruling R88: a base mode change drops every message, showing or waiting; none is ever drawn.
func drop_all() -> void:
	_showing.clear()
	_waiting.clear()


## Fills `out` with the keys of the messages drawn now, oldest first (cleared first); none while held.
func showing(out: Array[StringName]) -> void:
	out.clear()
	if _held:
		return
	for message: _Message in _showing:
		out.append(message.key)


## Fills `out` with the words of the messages drawn now, as shown, oldest first (cleared first);
## none while held.
func showing_words(out: Array[String]) -> void:
	out.clear()
	if _held:
		return
	for message: _Message in _showing:
		out.append(message.words)


## How many messages wait for a line.
func waiting_count() -> int:
	return _waiting.size()


func _time_for(chars: int) -> float:
	if _knobs == null:
		return 0.0
	return UiFormulas.message_time(chars, _knobs.message_base, _knobs.message_per_char,
			_knobs.message_min, _knobs.message_max)
