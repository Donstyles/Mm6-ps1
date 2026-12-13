# PROTOTYPE - NOT FOR PRODUCTION
class_name FixedChance extends ChanceSource
func next_float() -> float: return 0.5
func next_int(lo: int, hi: int) -> int: return lo
