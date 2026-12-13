extends RefCounted
func f(chance: ChanceSource, logger: Log) -> float:
	logger.info(&"x", "y")
	return chance.next_float()
