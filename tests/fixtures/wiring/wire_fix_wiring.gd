## Fixture wiring: what `Wiring` does, with one planted fault of each kind.
class_name WireFixWiring
extends Wiring


## Connects the listener to the owner: four correct wires and six faults.
func wire_listener(listener: WireFixListener, owner: WireFixOwnerBase) -> void:
	_record(&"wire_listener", [listener, owner])
	owner.got.connect(listener._on_got)
	owner.went.connect(listener._on_went)
	owner.listed.connect(listener._on_listed)
	owner.kinded.connect(listener._on_kinded)
	owner.went.connect(listener._on_went_flagged, CONNECT_ONE_SHOT)
	(owner as WireFixOwner).only_on_concrete.connect(listener._on_only)
	owner.got.connect(listener._on_got_few)
	owner.got.connect(listener._on_got_wrong)
	owner.held.connect(listener._on_held)
	owner.kinded.connect(listener._on_kinded_other)


## Connects the correct wires only.
func wire_clean(listener: WireFixListener, owner: WireFixOwnerBase) -> void:
	_record(&"wire_clean", [listener, owner])
	owner.got.connect(listener._on_got)
	owner.went.connect(listener._on_went)
	owner.listed.connect(listener._on_listed)
	owner.kinded.connect(listener._on_kinded)
