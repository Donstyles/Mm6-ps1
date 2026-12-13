## Advances the clocks by one frame; called by FrameLoop after `f0_modes` (ADR-0004 Key
## Interfaces). A narrow base: no state, no `_init` parameters.
@abstract
class_name ClockSource
extends RefCounted


## Writes this frame's clocks. `frame_time` is the engine's delta, already capped.
@abstract func advance(frame_time: float) -> void
