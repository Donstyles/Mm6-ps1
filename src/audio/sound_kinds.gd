## The enums that travel in `sound_requested` (ADR-0012 Key Interfaces; ADR-0006 Decision 2), and
## the words the data files use for them (GDD rules 3, 5, 6, 10).
class_name SoundKinds
extends RefCounted

## The five groups (GDD rule 3).
enum Group { AMBIENCE, EFFECTS, VOICES, INTERFACE, MUSIC }
## The four placements (GDD rule 10).
enum Placement { FLAT, PARTY, SLOT, PLACED }
## The three clocks (GDD rule 6).
enum Clock { WORLD, STAGE, INTERFACE }
## The five levels of importance (GDD rule 5).
enum Importance { DETAIL = 1, ACTION = 2, TELL = 3, SIGNATURE = 4, CRITICAL = 5 }

## The data words of `Group`, in enum order.
const GROUP_WORDS: Array[StringName] = [&"ambience", &"effects", &"voices", &"interface", &"music"]
## The data words of `Placement`, in enum order.
const PLACEMENT_WORDS: Array[StringName] = [&"flat", &"party", &"slot", &"placed"]
## The data words of `Clock`, in enum order.
const CLOCK_WORDS: Array[StringName] = [&"world", &"stage", &"interface"]
## The data words of `Importance`, from DETAIL (1) to CRITICAL (5).
const IMPORTANCE_WORDS: Array[StringName] = [&"detail", &"action", &"tell", &"signature", &"critical"]


## Returns the group a checked data word names, for example `SoundKinds.group_of(&"music")`.
static func group_of(word: StringName) -> Group:
	return GROUP_WORDS.find(word) as Group


## Returns the placement a checked data word names, for example `placement_of(&"slot")`.
static func placement_of(word: StringName) -> Placement:
	return PLACEMENT_WORDS.find(word) as Placement


## Returns the clock a checked data word names, for example `clock_of(&"stage")`.
static func clock_of(word: StringName) -> Clock:
	return CLOCK_WORDS.find(word) as Clock


## Returns the importance a checked data word names, for example `importance_of(&"tell")` is 3.
static func importance_of(word: StringName) -> Importance:
	return (IMPORTANCE_WORDS.find(word) + 1) as Importance


## Returns the clock a group uses unless its definition states another (GDD rule 3's table).
static func group_clock(group: Group) -> Clock:
	match group:
		Group.AMBIENCE, Group.EFFECTS, Group.VOICES:
			return Clock.WORLD
		_:
			return Clock.INTERFACE
