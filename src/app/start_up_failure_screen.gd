## The start-up failure screen (ADR-0007 Decision 8; Game flow rule 18, "Data that cannot be read
## at start"; boot story 015). App builds it in code when the data report stops Boot after stage 3:
## plain engine `Control`s in the engine's default font and theme ("accepted as off-style", since
## the kit or the fonts may be what failed), a line that the data is damaged, the first `STOP`
## entry, the log's path, and Try again and Quit with their own focus, focus starting on Quit. It is
## not a kit screen, not a Notice and not a mode, and has no `_process`. The two buttons' own
## `pressed` signals go to App's handlers through `bind_choices` (boot story 016): Try again reruns
## Boot, Quit closes the game.
##
## Example:
## [codeblock]
## var screen: StartUpFailureScreen = StartUpFailureScreen.new()
## screen.setup(services.text, first_stop_line, StartUpFailureScreen.log_path())
## screen.bind_choices(app_on_try_again, app_on_quit)
## app.add_child(screen)
## [/codeblock]
class_name StartUpFailureScreen
extends Control

## App's four English lines, the only words in the game not from a table: shown only when the
## English `sys` table has no words for the key (ADR-0007 Decision 8).
const LAST_RESORT_TITLE: String = "The game could not start"
const LAST_RESORT_BODY: String = "Some of the game's data is damaged or missing. The first problem is shown below; the log has the rest."
const LAST_RESORT_TRY_AGAIN: String = "Try again"
const LAST_RESORT_QUIT: String = "Quit"
## The `sys` keys of the four lines.
const KEY_TITLE: StringName = &"sys.boot.failed.title"
const KEY_BODY: StringName = &"sys.boot.failed.body"
const KEY_TRY_AGAIN: StringName = &"sys.boot.failed.try_again"
const KEY_QUIT: StringName = &"sys.boot.failed.quit"
## The engine's file log setting, read for the path the log is written to.
const LOG_PATH_SETTING: String = "debug/file_logging/log_path"
const _LOG_PATH_DEFAULT: String = "user://logs/godot.log"
const _GAP_PX: int = 16
const _WIDTH_PX: float = 720.0

var _title: Label = Label.new()
var _body: Label = Label.new()
var _first_stop: Label = Label.new()
var _log_path: Label = Label.new()
var _try_again: Button = Button.new()
var _quit: Button = Button.new()


## The path the engine's file log is written to, as the project names it (a `user://` path, never
## the absolute user folder). Owed: a path reported by `Log` itself (see story 015's notes).
static func log_path() -> String:
	return String(ProjectSettings.get_setting(LOG_PATH_SETTING, _LOG_PATH_DEFAULT))


## Before `add_child`: the words from `text` (App's English lines where it has none), the first
## `STOP` entry's line and the log's path; builds the controls. A second call does nothing.
func setup(text: Text, first_stop: String, log_file: String) -> void:
	if get_child_count() > 0:
		return
	name = &"StartUpFailureScreen"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var centre: CenterContainer = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var column: VBoxContainer = VBoxContainer.new()
	column.custom_minimum_size = Vector2(_WIDTH_PX, 0.0)
	column.add_theme_constant_override(&"separation", _GAP_PX)
	centre.add_child(column)
	_title.text = _words(text, KEY_TITLE, LAST_RESORT_TITLE)
	_body.text = _words(text, KEY_BODY, LAST_RESORT_BODY)
	_first_stop.text = first_stop
	_log_path.text = log_file
	for label: Label in [_title, _body, _first_stop, _log_path]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", _GAP_PX)
	column.add_child(row)
	_try_again.text = _words(text, KEY_TRY_AGAIN, LAST_RESORT_TRY_AGAIN)
	_quit.text = _words(text, KEY_QUIT, LAST_RESORT_QUIT)
	for button: Button in [_try_again, _quit]:
		button.focus_mode = Control.FOCUS_ALL
		row.add_child(button)
	_try_again.focus_neighbor_right = _try_again.get_path_to(_quit)
	_quit.focus_neighbor_left = _quit.get_path_to(_try_again)


## Connects each button's own `pressed` signal to App's handler for it (ADR-0007 Decision 8; boot
## story 016). The connections go with the buttons when the screen is freed. A second call does
## nothing.
func bind_choices(on_try_again: Callable, on_quit: Callable) -> void:
	if not _try_again.pressed.is_connected(on_try_again):
		_try_again.pressed.connect(on_try_again)
	if not _quit.pressed.is_connected(on_quit):
		_quit.pressed.connect(on_quit)


## Focus starts on Quit (ADR-0007 Decision 8).
func _ready() -> void:
	_quit.grab_focus()


## The title line.
func title_label() -> Label:
	return _title


## The damaged-data line.
func body_label() -> Label:
	return _body


## The first `STOP` entry of the report.
func first_stop_label() -> Label:
	return _first_stop


## The log's path.
func log_path_label() -> Label:
	return _log_path


## Try again: App's handler tears down and reruns Boot (story 016).
func try_again_button() -> Button:
	return _try_again


## Quit: App's handler tears down and closes the game (story 016).
func quit_button() -> Button:
	return _quit


func _words(text: Text, key: StringName, last_resort: String) -> String:
	if text == null or not text.has_words(key):
		return last_resort
	return text.line(key)
