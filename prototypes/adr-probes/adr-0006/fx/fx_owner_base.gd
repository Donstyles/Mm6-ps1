# PROTOTYPE - NOT FOR PRODUCTION
## The narrow base: declares the signals listeners may connect to.
@abstract class_name FxOwnerBase extends RefCounted
signal got(rec: FxRecChild, n: int)
signal went(slot: int)
signal held(r: FxOwnerBase.Inner)
signal listed(recs: Array[FxRec])
class Inner extends RefCounted:
	var x: int = 0
@abstract func is_announcing() -> bool
