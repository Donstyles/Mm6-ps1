## Fixture narrow base: the signals a listener may connect to.
@abstract
class_name WireFixOwnerBase
extends RefCounted

signal got(rec: WireFixRecChild, n: int)
signal went(slot: int)
signal held(inner: WireFixOwnerBase.Inner)
signal listed(recs: Array[WireFixRec])
signal kinded(kind: WireFixEnumA.Kind)


## An inner class: it reflects as its native base, so it cannot be a signal argument.
class Inner:
	extends RefCounted
	var x: int = 0
