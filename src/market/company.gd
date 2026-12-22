## Runtime clocks for the four committed actions in the Inner Fold.
extends RefCounted

const Conditions = preload("res://src/market/conditions.gd")
var ailments: Array[Conditions] = []
const Goods = preload("res://src/market/goods.gd")
var silk_spent: bool = false
var blessed: bool = false
var chorus: bool = false
var bag: Goods = Goods.new()
const SIZE: int = 4
const MAX_NAME: int = 12
const FACES: Array[String] = ["aldith","corm","wenna","tobin"]
var faces: Array[String] = []
var hurt: Array[float] = [0.,0.,0.,0.]
var names: Array[String] = []
var callings: Array[String] = []
var maximum: Array[int] = []
var max_mana: Array[int] = []
var mana: Array[int] = []
var health: Array[int] = []
var actions: Array[Dictionary] = []
var wind: Array[float] = [0.,0.,0.,0.]
var delay: Array[float] = [0.,0.,0.,0.]
var guard: float = 0.
var next: int = 0
var catalogue: Dictionary
var order: Array[String] = []

func _init() -> void:
	var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/party/party_first_party.json"))
	var classes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/party/party_callings.json"))
	catalogue = JSON.parse_string(FileAccess.get_file_as_string("res://src/market/acts.json"))
	for job: Dictionary in classes.rows:
		order.append(job.id)
		var entry: Dictionary = catalogue[job.id]
		entry.hp = int(job.base_health+job.health_per_grit*job.spread.grit)
		entry.mp = int(job.base_mana+job.mana_per_point*job.spread.get(job.casting,0))
	for row: Dictionary in roster.rows:
		ailments.append(Conditions.new())
		faces.append(row.portrait_set)
		names.append(row.name_text)
		callings.append(row.calling)
	rebuild()

func set_faces(ids: Variant) -> bool:
	if not ids is Array or ids.size()!=SIZE: return false
	for id: Variant in ids:
		if not id is String or not id in FACES: return false
	faces.assign(ids.duplicate())
	return true

func next_face(i: int) -> void:
	faces[i] = FACES[(FACES.find(faces[i])+1)%FACES.size()]

## Validate a complete formation before changing any member.
func configure(labels: Variant, jobs: Variant) -> bool:
	if not (labels is Array and jobs is Array) or labels.size()!=SIZE or jobs.size()!=SIZE:
		return false
	for i: int in SIZE:
		if not (labels[i] is String and jobs[i] is String) or not catalogue.has(jobs[i]):
			return false
		var label: String = labels[i]
		if label.is_empty() or label.length()>MAX_NAME or label!=label.strip_edges() or label!=label.strip_escapes():
			return false
	names.assign(labels.duplicate())
	callings.assign(jobs.duplicate())
	rebuild()
	return true

## Called during formation only. Any mix of callings has a free damage action.
func rebuild() -> void:
	maximum.clear()
	max_mana.clear()
	actions.clear()
	for job: String in callings:
		maximum.append(catalogue[job].hp+(12 if chorus else 0))
		max_mana.append(catalogue[job].mp+(8 if blessed else 0))
		actions.append(catalogue[job].attack)
	rest()

## Rest at the lift restores the entire party, including fallen companions.
func rest() -> void:
	silk_spent = false
	for a: Conditions in ailments: a.clear()
	health.assign(maximum)
	hurt.fill(0.)
	mana.assign(max_mana)
	wind.fill(0.)
	delay.fill(0.)
	guard = 0.
	next = 0

## Return the first available hand in formation order.
func ready_slot() -> int:
	for i: int in SIZE:
		var who: int = (next+i)%SIZE
		if health[who]>0 and delay[who]<=0. and not dazed(who):
			return who
	return -1

## Rotate among heroes able to act without spending a turn.
func step(direction: int) -> void:
	var start: int = ready_slot()
	if start<0:
		return
	for i: int in range(1,SIZE+1):
		var who: int = posmod(start+direction*i,SIZE)
		if health[who]>0 and delay[who]<=0. and not dazed(who):
			next = who
			return

## Change places without rebuilding either hero. All personal clocks and
## equipment travel with their owners, including the per-slot mastery bit.
func swap(a: int, b: int) -> bool:
	if a==b or mini(a,b)<0 or maxi(a,b)>=SIZE: return false
	var toggle := mastered(a)!=mastered(b)
	for values: Array in [names,faces,callings,maximum,max_mana,health,mana,lessons,
			actions,hurt,wind,delay,ailments,bag.worn]:
		var keep: Variant = values[a]
		values[a] = values[b]
		values[b] = keep
	if toggle: masters ^= (1<<a)|(1<<b)
	next = 0
	return true

func cost(slot: int, act: Dictionary) -> int:
	return maxi(0,int(act.get("cost",0))-bag.bonus(slot,"focus"))

func recovery(slot: int, act: Dictionary) -> float:
	var scale := 1.-recovery_bonus(slot)*.01 if lessons[slot]==1 else 1.
	return act.recover*scale

## Commit the chosen hand and spend mana once. No other hero pays for a failed pick.
func begin(slot: int = -1, skill: bool = false) -> bool:
	var who: int = ready_slot() if slot==-1 else slot
	if who<0 or who>=SIZE or health[who]<=0 or delay[who]>0. or dazed(who):
		return false
	var job: Dictionary = catalogue[callings[who]]
	var chosen: Dictionary = job.skill if skill else job.attack
	var price := cost(who,chosen)
	if mana[who]<price:
		return false
	mana[who] -= price
	actions[who] = chosen
	wind[who] = chosen.wind
	delay[who] = wind[who]+recovery(who,chosen)
	next = (who+1)%SIZE
	return true

## Return each release exactly once, including when a long frame spans a wind-up.
func advance(delta: float) -> Array[int]:
	var released: Array[int] = []
	guard = maxf(0.,guard-delta)
	for i: int in 4:
		hurt[i] = maxf(0.,hurt[i]-delta)
		delay[i] = maxf(0.,delay[i]-delta)
		var venom := ailments[i].advance(delta)
		if venom>0: _wound(i,venom)
		if wind[i]<=0.:
			continue
		wind[i] = maxf(0.,wind[i]-delta)
		if wind[i]==0. and health[i]>0:
			released.append(i)
	return released

func dazed(slot: int) -> bool:
	return "dazed" in ailments[slot].active

func pace() -> float:
	for a: Conditions in ailments:
		if "hobbled" in a.active: return a.kinds.hobbled.pace
	return 1.

func afflicted() -> bool:
	for a: Conditions in ailments:
		if not a.active.is_empty(): return true
	return false

func _wound(slot: int, damage: int) -> bool:
	if health[slot]<=0 or damage<=0: return false
	health[slot] = maxi(0,health[slot]-damage)
	hurt[slot] = .4
	if health[slot]==0:
		if not silk_spent and "silk" in bag.claimed:
			health[slot] = 1
			silk_spent = true
			return true
		wind[slot] = 0.
		ailments[slot].clear()
	return false

## Blows hit the first living companion. Only a penetrating blow carries
## venom, injury or daze, and empty hands never spend mana a second time.
func strike(damage: int, effect: String = "", all_heroes: bool = false) -> bool:
	if guard>0.: return false
	var saved := false
	for i: int in SIZE:
		if health[i]<=0: continue
		var amount := damage-defense(i)
		if _wound(i,amount): saved = true
		if amount>0 and health[i]>0 and effect!="" and ailments[i].lay(effect):
			if effect=="dazed": wind[i] = 0.
		if not all_heroes: break
	return saved

func defense(i: int) -> int:
	return (2 if "stoneleaf" in bag.claimed else 0)+bag.bonus(i,"armor")+(armor_bonus(i) if lessons[i]==2 else 0)

func strength(i: int) -> int:
	return bag.bonus(i,"attack")+(3 if "shell" in bag.claimed else 0)

## Compare the heaviest single blow with each companion at full health.
## Current wounds, guard and the number of attackers do not change the read.
func standing(heavy: int) -> String:
	var blows := 0
	for i: int in SIZE:
		blows += ceili(float(maximum[i])/maxi(1,heavy-defense(i)))
	if blows<=SIZE*2: return "Not today"
	if blows<=SIZE*4: return "Dangerous"
	if blows<=SIZE*10: return "A fair fight"
	return "Slight"

## Raise the first fallen hero, otherwise mend the worst wound.
func mend(amount: int) -> int:
	var target: int = -1
	var lost: int = 0
	for i: int in 4:
		if health[i]==0:
			hurt[i] = 0.
			delay[i] = 1.5
			target = i
			lost = maximum[i]
			break
		if maximum[i]-health[i]>lost:
			target = i
			lost = maximum[i]-health[i]
	if target>=0:
		health[target] += mini(lost,amount)
	return target

const FEE: int = 12
const STYLES: Array[String] = ["Untrained","Fleet hand","Oak stance"]
var lessons: Array[int] = [0,0,0,0]

var masters: int = 0

func mastered(slot: int) -> bool:
	return bool(masters & (1<<slot))

func recovery_bonus(slot: int) -> int:
	return 35 if mastered(slot) else 25

func armor_bonus(slot: int) -> int:
	return 10 if mastered(slot) else 7

func learn(slot: int, style: int) -> bool:
	if slot<0 or slot>=SIZE or style<1 or style>=STYLES.size() or lessons[slot]==style:
		return false
	if lessons[slot]==0:
		if bag.coins<FEE:
			return false
		bag.coins -= FEE
	lessons[slot] = style
	return true

func restore_lessons(values: Variant) -> bool:
	if not values is Array or values.size()!=SIZE:
		return false
	for value: Variant in values:
		if not value is int or value<0 or value>=STYLES.size():
			return false
	lessons.assign(values)
	return true
