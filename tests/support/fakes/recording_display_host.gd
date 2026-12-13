## Test double for `DisplayHost`: records each call as `[kind, value]`.
class_name RecordingDisplayHost
extends DisplayHost

## Every call, `[&"window_mode", mode]` or `[&"vsync", on]`.
var calls: Array = []


func set_window_mode(mode: StringName) -> void:
	calls.append([&"window_mode", mode])


func set_vsync(on: bool) -> void:
	calls.append([&"vsync", on])
