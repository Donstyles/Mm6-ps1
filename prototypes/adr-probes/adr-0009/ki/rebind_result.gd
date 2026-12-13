# PROTOTYPE - NOT FOR PRODUCTION
class_name RebindResult extends RefCounted
enum Outcome { APPLIED = 0, SWAPPED = 1, TAKEN = 2, REFUSED = 3 }
enum Why { NONE = 0, RESERVED = 1, ESSENTIAL = 2, NEW_CLASH = 3, TYPING_KEY = 4, NOT_FOR_ACTION = 5, OTHER_SLOT = 6, REPEATED_DIRECTION = 7 }
var outcome: RebindResult.Outcome
var why: RebindResult.Why
## The action that moved, lost its input, or blocked the change; &"" when none.
var other_action: StringName
