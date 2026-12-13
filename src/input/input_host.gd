## The engine edge of Input (principle 9): everything `InputSystem` asks of `Input`,
## `DisplayServer` and `OS`. `EngineInputHost` is the real one; `FakeInputHost` is the test's.
@abstract
class_name InputHost
extends RefCounted

## Fills `out` with the indices of the connected pads.
@abstract func connected_pads(out: Array[int]) -> void
## True when `button` of `pad` is down.
@abstract func pad_button_down(pad: int, button: JoyButton) -> bool
## True when `pad` can vibrate.
@abstract func pad_can_vibrate(pad: int) -> bool
## The pad's name.
@abstract func pad_name(pad: int) -> String
## Starts the motors of `pad`.
@abstract func start_vibration(pad: int, weak: float, strong: float) -> void
## Stops the motors of `pad`.
@abstract func stop_vibration(pad: int) -> void
## Sets the engine's mouse mode.
@abstract func set_pointer_mode(mode: Input.MouseMode) -> void
## Moves the pointer.
@abstract func warp_pointer(position: Vector2) -> void
## The window's centre in pixels.
@abstract func window_centre() -> Vector2
## True when the window is fullscreen or borderless.
@abstract func window_fills_screen() -> bool
## The key `physical` prints; the argument where unknown.
@abstract func printed_key(physical: Key) -> Key
## True when `physical` types a character.
@abstract func types_character(physical: Key) -> bool
