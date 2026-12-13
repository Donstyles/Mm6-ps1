# PROTOTYPE - NOT FOR PRODUCTION
@abstract class_name ChanceSource extends RefCounted
@abstract func next_float() -> float
@abstract func next_int(lo: int, hi: int) -> int
