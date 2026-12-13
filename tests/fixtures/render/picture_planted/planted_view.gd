## The picture runner selfcheck's planted change (period rendering story 013's criterion 1): the
## stand-in corridor with its patch quad's colour moved by 20 in 255, over just over 1% of the
## picture. Compared with the corridor's kept picture, it must fail, naming the view `planted`.
## Not under `tests/picture/views/`, so the normal run never draws it.
extends "res://tests/fixtures/render/stand_in_corridor.gd"

## The planted move, in 8-bit steps.
const PLANTED_STEPS: int = 20


func _init() -> void:
	patch_shift = PLANTED_STEPS
