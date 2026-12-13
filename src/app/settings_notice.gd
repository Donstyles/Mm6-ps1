## App's `settings_notice` (ADR-0015 Decision 4): when stored options or bindings could not be
## read (`SettingsRead`'s told flags), one Notice says so over the first base mode that is not
## Boot, Loading or Exploring. A damaged main file with a good `.bak` sets no flag and is only
## logged. Built like the data report Notice, in every build. The handler only records and defers
## a named method (ADR-0006 Decision 5); the words come through `Text`.
class_name SettingsNotice
extends RefCounted

const _KEY_OPTIONS: StringName = &"ui.settings.unreadable_options"
const _KEY_BINDINGS: StringName = &"ui.settings.unreadable_bindings"
const _NOT_OVER: Array[StringName] = [&"boot", &"loading", &"exploring"]

var _read: SettingsRead
var _text: Text
var _deferrer: Deferrer
var _post: Callable
var _logger: Log
var _posted: bool = false


## `post` is `Notices.post`'s seam: a named method taking the Notice's words (`String`).
func _init(read: SettingsRead, text: Text, deferrer: Deferrer, post: Callable, logger: Log) -> void:
	_read = read
	_text = text
	_deferrer = deferrer
	_post = post
	_logger = logger


## Hears `ModeRequests.top_changed` (wired at Boot stage 11): the first time a base mode other
## than Boot, Loading or Exploring is on top and a told flag is set, defers the one post.
func _on_top_changed(top: TopState) -> void:
	if _posted or not (_read.told_options or _read.told_bindings):
		return
	if top.mode_id != top.base_mode_id or _NOT_OVER.has(top.mode_id):
		return
	_posted = true
	_deferrer.defer(_post_report)


## Posts the one Notice, from the Deferrer's drain: the options words, the bindings words, or both.
func _post_report() -> void:
	var lines: PackedStringArray = PackedStringArray()
	if _read.told_options:
		lines.append(_text.line(_KEY_OPTIONS))
	if _read.told_bindings:
		lines.append(_text.line(_KEY_BINDINGS))
	if _post.is_null():
		_logger.fault(&"app", "settings notice: no Notice to post to")
		return
	_post.call("\n".join(lines))
