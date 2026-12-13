# PROTOTYPE - NOT FOR PRODUCTION
@abstract class_name ClockSource extends RefCounted
## Advances the three clocks by one drawn frame. Called once a frame by FrameLoop, after F0.
@abstract func advance(frame_time: float) -> void
