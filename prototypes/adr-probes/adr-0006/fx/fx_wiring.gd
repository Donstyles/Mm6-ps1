# PROTOTYPE - NOT FOR PRODUCTION
## Fixture wiring: what App's wiring.gd would do, with deliberate faults.
class_name FxWiring extends RefCounted
func wire_listener(listener: FxListener, owner: FxOwnerBase) -> void:
	owner.got.connect(listener._on_got)              # good (handler takes a base)
	owner.got.connect(listener._on_got_wrong)        # wrong type
	owner.went.connect(listener._on_went)            # wrong count
	owner.held.connect(listener._on_held)            # inner-class trap
	owner.listed.connect(listener._on_listed)        # good typed array
	owner.listed.connect(listener._on_listed_wrong)  # wrong typed array
	(owner as FxOwner).only_on_concrete.connect(listener._on_only)  # signal not on the narrow base
