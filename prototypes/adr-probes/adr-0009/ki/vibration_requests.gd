# PROTOTYPE - NOT FOR PRODUCTION
## Rule 20. Combat presentation asks; Input applies the player's choice and drops what it cannot do.
@abstract class_name VibrationRequests extends RefCounted
## strength 0 to 1; length in seconds on the interface clock.
@abstract func vibrate(strength: float, length: float) -> void
