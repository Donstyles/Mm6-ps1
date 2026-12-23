## One shared purse, stacking trade goods and a single accessory per formation slot.
class_name LanternGoods
extends RefCounted

const CAPACITY: int = 16
const HERBS: Array[String] = ["Glassreed","Sunlace","Starbells"]
const FIRES: Array[String] = ["cross","stairs","graves"]
const KEEPERS: Array[String] = ["west","east"]
const CHESTS: Array[String] = ["loom","font"]
var patterns: Dictionary
var forged: Array[String] = []
var items: Dictionary
var rewards: Dictionary
var order: Array[String] = []
var coins: int = 0
var counts: Dictionary = {}
var worn: Array[String] = ["","","",""]
var claimed: Array[String] = []

func _init() -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://src/market/goods.json"))
	items = table.items
	patterns = table.patterns
	rewards = table.rewards
	order.assign(items.keys())
	for id: String in order:
		counts[id] = 0

func carried() -> int:
	var total: int = 0
	for id: String in order:
		total += counts[id]
	return total

## Only purchases use the carrying limit. Unique rewards are never discarded.
func grant(source: String) -> bool:
	if not rewards.has(source) or source in claimed:
		return false
	if source=="kettle" and ("fieldbook" not in claimed or remedies().size()!=HERBS.size()):
		return false
	var reward: Dictionary = rewards[source]
	claimed.append(source)
	coins += int(reward.coins)
	if reward.has("item"):
		counts[reward.item] += 1
	return true

func free_count(id: String) -> int:
	return int(counts.get(id,0))-worn.count(id)

func buy(id: String) -> bool:
	if not items.has(id) or carried()>=CAPACITY:
		return false
	var price: int = int(items[id].buy)
	if price<=0 or price>coins:
		return false
	coins -= price
	counts[id] += 1
	return true

func sell(id: String) -> bool:
	if free_count(id)<=0:
		return false
	coins += int(items[id].sell)
	counts[id] -= 1
	return true

func gear(id: String) -> bool:
	return items.has(id) and items[id].type in ["armor","attack","focus"]

func wear(id: String, slot: int) -> bool:
	if slot<0 or slot>=worn.size() or not gear(id):
		return false
	if worn[slot]==id:
		worn[slot] = ""
	elif free_count(id)>0:
		worn[slot] = id
	else:
		return false
	return true

func bonus(slot: int, kind: String) -> int:
	var id: String = worn[slot]
	if id!="" and items[id].type==kind:
		return power(id)
	return 0

func power(id: String) -> int:
	if id=="tea" and "kettle" in claimed: return 60
	return int(patterns[id].power) if id in forged else int(items[id].power)

func hint(id: String) -> String:
	if id=="tea" and "kettle" in claimed: return "Iven’s brew restores up to %d health." % power(id)
	return patterns[id].effect if id in forged else items[id].hint

func title(id: String) -> String:
	return items[id].title+("  +" if id in forged else "")

func discovered(id: String, chorus: bool) -> bool:
	if not patterns.has(id): return false
	var source: String = patterns[id].source
	return chorus if source=="chorus" else source in claimed

func forge(id: String, chorus: bool, pay_coins: bool) -> bool:
	if not discovered(id,chorus) or id in forged or counts[id]<1: return false
	if pay_coins:
		var price: int = int(items.amber.sell)
		if coins<price: return false
		coins -= price
	else:
		if counts.amber<1: return false
		counts.amber -= 1
	forged.append(id)
	return true

func remedies(patient: LanternConditions = null) -> PackedStringArray:
	var result := PackedStringArray()
	for herb: String in HERBS:
		if herb in claimed and (patient==null or rewards[herb].cure in patient.active):
			result.append(rewards[herb].label)
	return result

func drink(id: String, party: RefCounted, slot: int) -> bool:
	if slot<0 or slot>=worn.size() or free_count(id)<=0 or party.health[slot]<=0:
		return false
	var amount: int = power(id)
	if items[id].type=="health":
		var useful: bool = party.health[slot]<party.maximum[slot]
		if id=="tea":
			for herb: String in HERBS:
				if herb in claimed and party.ailments[slot].cure(rewards[herb].cure):
					useful = true
		if not useful: return false
		party.health[slot] = mini(party.maximum[slot],party.health[slot]+amount)
	elif items[id].type=="mana" and party.mana[slot]<party.max_mana[slot]:
		party.mana[slot] = mini(party.max_mana[slot],party.mana[slot]+amount)
	else:
		return false
	counts[id] -= 1
	return true

func write(file: ConfigFile) -> void:
	file.set_value("goods","coins",coins)
	file.set_value("goods","counts",counts)
	file.set_value("goods","worn",worn)
	file.set_value("goods","claimed",claimed)
	file.set_value("goods","forged",forged)

func read(file: ConfigFile) -> bool:
	var balance: Variant = file.get_value("goods","coins",-1)
	var stock: Variant = file.get_value("goods","counts",{})
	var gear_ids: Variant = file.get_value("goods","worn",[])
	var flags: Variant = file.get_value("goods","claimed",[])
	var work: Variant = file.get_value("goods","forged",[])
	if not work is Array or work.size()>patterns.size(): return false
	for id: Variant in work:
		if not id is String or not patterns.has(id) or work.count(id)!=1: return false
	if not (balance is int and stock is Dictionary and gear_ids is Array and flags is Array):
		return false
	if balance<0 or balance>1000000 or gear_ids.size()!=4 or flags.size()>rewards.size():
		return false
	for id: Variant in flags:
		if not (id is String and rewards.has(id)) or flags.count(id)!=1:
			return false
	if "kettle" in flags:
		if "fieldbook" not in flags: return false
		for herb: String in HERBS:
			if herb not in flags: return false
	for id: Variant in gear_ids:
		if not id is String or (id!="" and not gear(id)):
			return false
	for id: Variant in stock:
		if not items.has(id) or not stock[id] is int:
			return false
		if stock[id]<0 or stock[id]>CAPACITY+rewards.size():
			return false
	for id: String in order:
		if gear_ids.count(id)>stock.get(id,0):
			return false
	coins = balance
	for id: String in order:
		counts[id] = stock.get(id,0)
	worn.assign(gear_ids)
	claimed.assign(flags)
	forged.assign(work)
	return true
