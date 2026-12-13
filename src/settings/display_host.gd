## The window and vsync, as Settings applies them (ADR-0015 Decision 9). The real host
## (`EngineDisplayHost`) is built with the boot story; tests use `RecordingDisplayHost`.
@abstract
class_name DisplayHost
extends RefCounted


## Sets the window mode: `&"windowed"` or `&"fullscreen"`.
@abstract func set_window_mode(mode: StringName) -> void


## Turns vsync on or off.
@abstract func set_vsync(on: bool) -> void
