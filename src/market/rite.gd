## Progress belongs to this chapter only. The main campaign's saves are untouched.
extends RefCounted

const Goods = preload("res://src/market/goods.gd")
const Company = preload("res://src/market/company.gd")
var company: Company = Company.new()
var met_rowan: bool = false
var invited: bool = false
# -1 until the hall is discovered, then the length of the correct prefix.
var song: int = -1
var heard: bool = false
var at_choir: bool = false
var bower: bool = false
var at_bower: bool = false
var visited_lift: bool = false
var chart: Dictionary = {}
var formed: bool = false
const SAVE: String = "user://lantern_ward.cfg"
const NAMES: Array[String] = ["Market Cross", "Temple Steps", "Old Burial Ground"]
const ALL: int = 7
var entrusted: bool = false
var fires: int = 0
var at_shrine: bool = false
var mill: int = 0
var seals: int = 0
var completed: bool = false
var underground: bool = false
var dawn: bool = false
var health: int = 3
var seeking: bool = false
var silver: bool = false

## Only one ring exists. Once the grave fire burns the shade is gone.
func recover_ring() -> bool:
	if not entrusted or silver or lit(2):
		return false
	seeking = false
	silver = true
	return true

## Once offered at the grave, the ring changes the bell scene.
func reconciled() -> bool:
	return silver and lit(2)


func accept() -> bool:
	if entrusted:
		return false
	entrusted = true
	return true

func kindle(index: int) -> bool:
	if not entrusted or index < 0 or index >= NAMES.size() or lit(index):
		return false
	fires |= 1 << index
	company.bag.grant(Goods.FIRES[index])
	if index==2:
		seeking = false
	health = 3
	return true

func lit(index: int) -> bool:
	return (fires & (1 << index)) != 0

func ring() -> bool:
	if fires != ALL or dawn:
		return false
	dawn = true
	return true

func wounded() -> bool:
	if dawn or lit(2):
		return false
	health -= 1
	if health > 0:
		return false
	health = 3
	return true

func save_progress(path: String = SAVE) -> Error:
	var data: ConfigFile = ConfigFile.new()
	data.set_value("ward","version",1)
	data.set_value("ward","chart",chart.keys())
	data.set_value("ward","rowan",met_rowan)
	data.set_value("ward","invited",invited)
	data.set_value("ward","song",song)
	data.set_value("ward","heard",heard)
	data.set_value("ward","chorus",company.chorus)
	data.set_value("ward","at_choir",at_choir)
	data.set_value("ward","bower",bower)
	data.set_value("ward","at_bower",at_bower)
	data.set_value("ward","lift",visited_lift)
	data.set_value("ward","entrusted",entrusted)
	data.set_value("ward","fires",fires)
	data.set_value("ward","dawn",dawn)
	data.set_value("ward","seeking",seeking)
	data.set_value("ward","silver",silver)
	data.set_value("ward","seals",seals)
	data.set_value("ward","mill",mill)
	data.set_value("ward","blessed",company.blessed)
	data.set_value("ward","at_shrine",at_shrine)
	data.set_value("ward","completed",completed)
	data.set_value("ward","underground",underground)
	if formed:
		data.set_value("party","names",company.names)
		data.set_value("party","faces",company.faces)
		data.set_value("party","jobs",company.callings)
		data.set_value("party","lessons",company.lessons)
		data.set_value("party","masters",company.masters)
	company.bag.write(data)
	return data.save(path)

func restore(path: String = SAVE) -> bool:
	var data: ConfigFile = ConfigFile.new()
	if data.load(path) != OK or data.get_value("ward","version",0) != 1:
		return false
	for key: String in ["entrusted","fires","dawn"]:
		if not data.has_section_key("ward",key):
			return false
	var given: Variant = data.get_value("ward","entrusted")
	var mask: Variant = data.get_value("ward","fires")
	var done: Variant = data.get_value("ward","dawn")
	if not (given is bool and mask is int and done is bool):
		return false
	if mask<0 or mask>ALL or (mask!=0 and not given) or (done and mask!=ALL):
		return false
	var quest: Variant = data.get_value("ward","seeking",false)
	var found: Variant = data.get_value("ward","silver",false)
	if not (quest is bool and found is bool):
		return false
	if ((quest or found) and not given) or (quest and (found or mask & 4)):
		return false
	var marks: Variant = data.get_value("ward","seals",0)
	var ending: Variant = data.get_value("ward","completed",false)
	var below: Variant = data.get_value("ward","underground",false)
	if not (marks is int and ending is bool and below is bool):
		return false
	if marks<0 or marks>3 or (ending and marks!=3) or ((below or marks!=0) and not done):
		return false
	var north: Variant = data.get_value("ward","mill",0)
	if not north is int or north<0 or north>2:
		return false
	var blessed: Variant = data.get_value("ward","blessed",false)
	var glen: Variant = data.get_value("ward","at_shrine",false)
	if not (blessed is bool and glen is bool) or (glen and (not blessed or below)):
		return false
	var tune: Variant = data.get_value("ward","song",-1)
	var hymn: Variant = data.get_value("ward","heard",false)
	var crown: Variant = data.get_value("ward","chorus",false)
	var hall: Variant = data.get_value("ward","at_choir",false)
	if not (tune is int and hymn is bool and crown is bool and hall is bool): return false
	if tune< -1 or tune>4 or (crown and tune!=4) or ((hymn or hall) and tune<0): return false
	if hall and (below or glen): return false
	var restored: Company = Company.new()
	restored.chorus = crown
	restored.blessed = blessed
	restored.rebuild()
	var chosen: bool = data.has_section("party")
	if chosen:
		if not restored.set_faces(data.get_value("party","faces",restored.faces)):
			return false
		if not restored.restore_lessons(data.get_value("party","lessons",[0,0,0,0])):
			return false
		if not restored.configure(data.get_value("party","names",[]),data.get_value("party","jobs",[])):
			return false
	if data.has_section("goods"):
		if not restored.bag.read(data):
			return false
	else:
		# Grant pre-trade saves their existing rewards exactly once.
		for i: int in Goods.FIRES.size():
			if mask & (1<<i):
				restored.bag.grant(Goods.FIRES[i])
		for i: int in Goods.KEEPERS.size():
			if marks & (1<<i):
				restored.bag.grant(Goods.KEEPERS[i])
	if (north==2)!=("mill" in restored.bag.claimed):
		return false
	var rowan: Variant = data.get_value("ward","rowan",false)
	var lift: Variant = data.get_value("ward","lift",false)
	if not (rowan is bool and lift is bool) or (lift and not done):
		return false
	var move: Variant = data.get_value("ward","invited",false)
	if not move is bool or (move and not (rowan and chosen)): return false
	var rank: Variant = data.get_value("party","masters",0)
	if not rank is int or rank<0 or rank>15: return false
	if rank!=0 and (not move or not "hart" in restored.bag.claimed): return false
	for i: int in 4:
		if (rank & (1<<i)) and restored.lessons[i]==0: return false
	restored.masters = rank
	var passage: Variant = data.get_value("ward","bower",false)
	var landing: Variant = data.get_value("ward","at_bower",false)
	if not (passage is bool and landing is bool): return false
	if passage and not (lift and done and chosen): return false
	if landing and (not passage or glen or below or hall): return false
	var steps: Variant = data.get_value("ward","chart",[])
	if not steps is Array or steps.size()>12000: return false
	var seen: Dictionary = {}
	for cell: Variant in steps:
		if not cell is Vector2i or cell.x<0 or cell.x>110 or cell.y< -30 or cell.y>64:
			return false
		seen[cell] = true
	chart = seen
	song = tune
	heard = hymn
	at_choir = hall
	bower = passage
	at_bower = landing
	invited = move
	met_rowan = rowan or restored.lessons.max()>0
	visited_lift = lift or below or marks!=0
	at_shrine = glen
	mill = north
	company = restored
	formed = chosen or below or marks!=0
	seals = marks
	completed = ending
	underground = below
	seeking = quest
	silver = found
	entrusted = given
	fires = mask
	dawn = done
	health = 3
	return true
