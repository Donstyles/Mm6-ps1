## The device: what Sound pushes each frame (ADR-0012 Decision 4). Voice ids are
## 0..voice_count()-1. `EngineVoiceOutput` is the game's; `RecordingVoiceOutput` (tests) records.
@abstract
class_name VoiceOutput
extends RefCounted


## Returns how many voices the device holds.
@abstract func voice_count() -> int
## Returns true when a sound device is present (engine: the driver is not Dummy).
@abstract func has_device() -> bool
## Adds the device's players under `parent` (Sound's `_ready`).
@abstract func attach(parent: Node) -> void
## Starts `stream` on `voice` at `from` seconds with its pitch, gain, lean and send.
@abstract func start(voice: int, stream: AudioStream, from: float, pitch: float, gain: float,
		lean: float, to_room: bool) -> void
## Halts `voice` at once (the engine's short ramp).
@abstract func halt(voice: int) -> void
## Sets `voice`'s gain, linear.
@abstract func set_gain(voice: int, gain: float) -> void
## Sets `voice`'s lean, -1 left to 1 right.
@abstract func set_lean(voice: int, lean: float) -> void
## Sends `voice` to the Room bus when `to_room`, else to Dry.
@abstract func set_to_room(voice: int, to_room: bool) -> void
## Sets `voice`'s pitch; always above 0 (ADR-0012 Decision 7).
@abstract func set_pitch(voice: int, pitch: float) -> void
## Holds or releases `voice` where it is.
@abstract func set_paused(voice: int, paused: bool) -> void
## Sets the room sound's reverb values.
@abstract func set_room(wet: float, room_size: float, damping: float, predelay_ms: float) -> void
## Sets the Room bus's gain, linear (holds and focus only).
@abstract func set_room_gain(gain: float) -> void
## Drops the room sound's tail by replacing the reverb.
@abstract func drop_room_tail() -> void
## Turns the mono sum on or off.
@abstract func set_mono(on: bool) -> void
## Halts every voice and frees the players.
@abstract func teardown() -> void
