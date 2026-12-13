## The answer to a rebinding request (ADR-0009 Decision 9). Filled by a later story.
class_name RebindResult
extends RefCounted

## What happened.
enum Outcome { APPLIED = 0, SWAPPED = 1, TAKEN = 2, REFUSED = 3 }
## Why a change was refused.
enum Why { NONE = 0, RESERVED = 1, ESSENTIAL = 2, NEW_CLASH = 3, TYPING_KEY = 4, NOT_FOR_ACTION = 5, OTHER_SLOT = 6, REPEATED_DIRECTION = 7, FIXED = 8 }

## The outcome.
var outcome: RebindResult.Outcome = RebindResult.Outcome.APPLIED
## The reason, when refused.
var why: RebindResult.Why = RebindResult.Why.NONE
## The action that moved, lost its input or blocked the change; empty when none.
var other_action: StringName = &""
