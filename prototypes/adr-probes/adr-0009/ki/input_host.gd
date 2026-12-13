# PROTOTYPE - NOT FOR PRODUCTION
## The engine edge for what is not an event (principle 9). EngineInputHost is the real one;
## FakeInputHost in tests/support/fakes/.
@abstract class_name InputHost extends RefCounted
@abstract func connected_pads(out: Array[int]) -> void
@abstract func pad_button_down(pad: int, button: JoyButton) -> bool
@abstract func pad_can_vibrate(pad: int) -> bool
@abstract func pad_name(pad: int) -> String
@abstract func start_vibration(pad: int, weak: float, strong: float) -> void
@abstract func stop_vibration(pad: int) -> void
@abstract func set_pointer_mode(mode: Input.MouseMode) -> void
@abstract func warp_pointer(position: Vector2) -> void
@abstract func window_centre() -> Vector2
@abstract func window_fills_screen() -> bool
## The key the layout prints on a physical key; the physical key itself where it cannot be known.
@abstract func printed_key(physical: Key) -> Key
## True when the physical key types a character on the player's layout (rule 7, ruling R55).
@abstract func types_character(physical: Key) -> bool
