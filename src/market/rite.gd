## Progress belongs to this chapter only. The main campaign's saves are untouched.
class_name LanternRite
extends RefCounted

var recovered: bool = false
var unreadable: bool = false
var _source: String = ""
var _previous: PackedByteArray = PackedByteArray()

var company: LanternCompany = LanternCompany.new()
var met_rowan: bool = false
var invited: bool = false
# -1 until the hall is discovered, then the length of the correct prefix.
var song: int = -1
var heard: bool = false
var nets: int = 0
var at_weir: bool = false
var at_choir: bool = false
var bower: bool = false
var at_bower: bool = false
var visited_lift: bool = false
const SURVEY_RADIUS := 12
var chart: Dictionary = {}
# One hand-drawn cross per sheet, keyed by whether it is below ground.
var crosses: Dictionary[bool,Vector2i] = {}
var formed: bool = false
const SAVE: String = "user://lantern_ward.cfg"
const NAMES: Array[String] = ["Market Cross", "Temple Steps", "Old Burial Ground"]
const ALL: int = 7
var entrusted: bool = false
var fires: int = 0
var at_shrine: bool = false
var mill: int = 0
var seals: int = 0
var welcomed: bool = false
var unsealed: bool = false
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

## Unopposed damage shown on the company sheet, before enemy armor and Sunder.
func power(slot: int, act: Dictionary) -> int:
	return int(act.power)+company.strength(slot)+(4 if reconciled() else 0)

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
	company.bag.grant(LanternGoods.FIRES[index])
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

func checkpoint_name() -> String:
	if underground: return "the Cistern lift"
	if at_weir: return "the falls"
	if at_choir: return "the aqueduct"
	if at_bower: return "the Bower Lift"
	if at_shrine: return "the spring"
	return "the market"

func save_progress(path: String = SAVE) -> Error:
	var data: LanternRecord = LanternRecord.new()
	data.set_value("ward","version",1)
	data.set_value("ward","checkpoint",true)
	data.set_value("ward","chart",chart.keys())
	for underground: bool in crosses:
		var point := crosses[underground]
		data.set_value("ward","cellar_mark" if underground else "hill_mark",[point.x,point.y])
	data.set_value("ward","rowan",met_rowan)
	data.set_value("ward","invited",invited)
	data.set_value("ward","song",song)
	data.set_value("ward","nets",nets)
	data.set_value("ward","at_weir",at_weir)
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
	data.set_value("ward","welcomed",welcomed)
	data.set_value("ward","unsealed",unsealed)
	data.set_value("ward","completed",completed)
	data.set_value("ward","underground",underground)
	if formed:
		data.set_value("party","names",company.names)
		data.set_value("party","faces",company.faces)
		data.set_value("party","jobs",company.callings)
		data.set_value("party","lessons",company.lessons)
		data.set_value("party","masters",company.masters)
	company.bag.write(data)
	data.set_value("end","complete",true)
	# Retain a validated generation. Never rotate an unreadable primary over
	# the recovery file, including the first autosave after a recovery.
	if unreadable or not _decode(data,false): return ERR_INVALID_DATA
	var payload: PackedByteArray = data.encode_to_text().to_utf8_buffer()
	var previous: bool = _source==path and not _previous.is_empty()
	if previous and payload!=_previous:
		var backup: Error = LanternCheckpoint.replace(path+".bak",_previous)
		if backup!=OK: return backup
	var result: Error = LanternCheckpoint.replace(path,payload,not previous)
	if result!=OK: return result
	_source = path
	_previous = payload
	return OK

static func exists(path: String = SAVE) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")

## Startup may recover a damaged or missing file. Never downgrade a newer
## save by falling back to an older generation in a format we understand.
func resume(path: String = SAVE) -> bool:
	recovered = false
	unreadable = false
	if restore(path): return true
	var primary := LanternRecord.new()
	# A newer version can introduce syntax this reader doesn't understand.
	# Honor its version header even when parsing a later field fails.
	primary.load(path)
	if primary.has_section_key("ward","version") and primary.get_value("ward","version")!=1:
		unreadable = true
		return false
	if restore(path+".bak"):
		_source = path
		recovered = true
		return true
	unreadable = exists(path)
	return false

## Direct loads validate exactly the requested file, without fallback.
func restore(path: String = SAVE) -> bool:
	if not FileAccess.file_exists(path): return false
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var data := LanternRecord.new()
	if bytes.is_empty() or data.parse(bytes.get_string_from_utf8())!=OK or not _decode(data,true): return false
	_previous = bytes
	_source = path
	unreadable = false
	recovered = false
	return true

func _decode(data: LanternRecord, apply: bool) -> bool:
	if data.get_value("ward","version",0) != 1:
		return false
	# Detect a cleanly truncated file even if its first section still parses
	# as a legacy watch from before inventory and formation existed.
	if data.has_section_key("ward","checkpoint"):
		if data.get_value("end","complete",false)!=true or not data.has_section("goods"): return false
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
	var supper: Variant = data.get_value("ward","welcomed",false)
	if not supper is bool or (supper and not ending): return false
	var gate: Variant = data.get_value("ward","unsealed",ending)
	if not gate is bool or (gate and marks!=3) or (ending and not gate): return false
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
	var restored: LanternCompany = LanternCompany.new()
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
		for i: int in LanternGoods.FIRES.size():
			if mask & (1<<i):
				restored.bag.grant(LanternGoods.FIRES[i])
		for i: int in LanternGoods.KEEPERS.size():
			if marks & (1<<i):
				restored.bag.grant(LanternGoods.KEEPERS[i])
	if "fieldbook" in restored.bag.claimed and not given: return false
	for id: String in restored.bag.forged:
		if not restored.bag.discovered(id,crown): return false
	if (north==2)!=("mill" in restored.bag.claimed):
		return false
	var rowan: Variant = data.get_value("ward","rowan",false)
	var lift: Variant = data.get_value("ward","lift",false)
	if not (rowan is bool and lift is bool) or (lift and not done):
		return false
	if "shell" in restored.bag.claimed and not "ford" in restored.bag.claimed: return false
	if ("ford" in restored.bag.claimed or "stoneleaf" in restored.bag.claimed or "pit" in restored.bag.claimed) and not (lift and chosen): return false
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
	var freed: Variant = data.get_value("ward","nets",0)
	var falls: Variant = data.get_value("ward","at_weir",false)
	if not freed is int or freed<0 or freed>3 or not falls is bool: return false
	var slain: bool = "veilwing" in restored.bag.claimed
	if (freed==3)!=("silk" in restored.bag.claimed) or (freed==3 and slain): return false
	if (freed!=0 or slain or falls) and not chosen: return false
	if falls and (landing or glen or below or hall): return false
	var steps: Variant = data.get_value("ward","chart",[])
	if not steps is Array or steps.size()>12000: return false
	var seen: Dictionary = {}
	for cell: Variant in steps:
		if not cell is Vector2i or cell.x<0 or cell.x>110 or cell.y< -30 or cell.y>64:
			return false
		seen[cell] = true
	var marks_on_map: Dictionary[bool,Vector2i] = {}
	for underground: bool in [false,true]:
		var key := "cellar_mark" if underground else "hill_mark"
		if not data.has_section_key("ward",key): continue
		var coords: Variant = data.get_value("ward",key)
		if not coords is Array or coords.size()!=2 or not coords[0] is int or not coords[1] is int: return false
		if coords[0]<-16 or coords[0]>452 or coords[1]<-132 or coords[1]>268: return false
		if (coords[0]>352)!=underground or (underground and not (lift or below or marks!=0)): return false
		var point := Vector2i(coords[0],coords[1])
		if not _charted(seen,point): return false
		marks_on_map[underground] = point
	if not apply: return true
	crosses = marks_on_map
	chart = seen
	nets = freed
	at_weir = falls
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
	welcomed = supper
	unsealed = gate
	completed = ending
	underground = below
	seeking = quest
	silver = found
	entrusted = given
	fires = mask
	dawn = done
	health = 3
	return true

# Use the same survey radius as the map, even while the renderer is still
# rebuilding nearby cells after loading a watch.
static func _charted(seen: Dictionary, point: Vector2i) -> bool:
	var middle := Vector2i((Vector2(point)/4.).round())
	var reach := ceili(SURVEY_RADIUS/4.)
	for x: int in range(-reach,reach+1):
		for y: int in range(-reach,reach+1):
			var cell := middle+Vector2i(x,y)
			if seen.has(cell) and (point-cell*4).length_squared()<=SURVEY_RADIUS*SURVEY_RADIUS: return true
	return false
