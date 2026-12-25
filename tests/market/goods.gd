extends SceneTree

const Goods = preload("res://src/market/goods.gd")
const Party = preload("res://src/market/company.gd")

func _initialize() -> void:
	_legacy()
	_brew()
	_herbs()
	_forge()
	var bag: Goods = Goods.new()
	var party: Party = Party.new()
	assert(not bag.buy("mantle"))
	assert(bag.grant("west") and not bag.grant("west"))
	assert(not bag.grant("unknown"))
	var balance: int = bag.coins
	assert(bag.sell("amber") and not bag.sell("amber"))
	assert(bag.coins==balance+bag.items.amber.sell)
	assert(bag.buy("mantle"))
	assert(bag.wear("mantle",0) and bag.bonus(0,"armor")==6)
	assert(not bag.sell("mantle") and not bag.wear("mantle",1))
	assert(bag.wear("mantle",0) and bag.sell("mantle"))
	assert(bag.coins<balance+bag.items.amber.sell)
	assert(not bag.wear("tea",0))
	assert(bag.grant("east") and bag.buy("tea"))
	assert(not bag.drink("tea",party,0))
	party.strike(50)
	assert(bag.drink("tea",party,0) and party.health[0]==98)
	assert(not bag.drink("tea",party,0))
	assert(bag.grant("font") and bag.buy("ink"))
	party.mana[3] = 0
	assert(bag.drink("ink",party,3) and party.mana[3]==24)
	var file: LanternRecord = LanternRecord.new()
	bag.write(file)
	var copy: Goods = Goods.new()
	assert(copy.read(file) and copy.coins==bag.coins and not copy.grant("west"))
	file.set_value("goods","worn",["mantle","","",""])
	assert(not copy.read(file))
	file.set_value("goods","coins",-1)
	assert(not copy.read(file))
	party.bag = Goods.new()
	party.rest()
	for source: String in ["font","loom","west","east","cross"]:
		assert(party.bag.grant(source))
	assert(party.bag.buy("brooch") and party.bag.wear("brooch",3))
	assert(party.begin(3,true) and party.mana[3]==57)
	assert(party.bag.buy("glove") and party.bag.wear("glove",3))
	assert(party.bag.free_count("brooch")==1 and party.bag.bonus(3,"attack")==5)
	party.bag.coins = 1000
	while party.bag.carried()<party.bag.CAPACITY:
		assert(party.bag.buy("tea"))
	assert(not party.bag.buy("tea"))
	print("PASS mana discounts, accessory swap and carrying capacity")
	print("PASS trade, unique rewards, equipment, consumables, saves and bad data")
	print("COMPLETE goods")
	quit()

func _forge() -> void:
	var p := Party.new()
	var bag: Goods = p.bag
	assert(bag.grant("mill") and not bag.forge("glove",false,true))
	assert(not bag.forge("brooch",true,true) and not bag.forge("brooch",true,false))
	assert(bag.grant("hart") and bag.wear("glove",0))
	assert(not bag.forge("brooch",false,true) and not bag.forge("tea",true,true))
	assert(bag.forge("glove",false,true) and bag.coins==28 and p.strength(0)==9)
	assert(not bag.forge("glove",false,true) and bag.coins==28)
	assert(bag.grant("west") and bag.forge("brooch",true,false))
	assert(bag.counts.amber==0 and bag.wear("brooch",2) and p.cost(2,{"cost":6})==2)
	assert(p.cost(2,{"cost":3})==0)
	assert(bag.wear("glove",0) and bag.sell("glove"))
	var file := LanternRecord.new()
	bag.write(file)
	var copy := Goods.new()
	assert(copy.read(file) and copy.buy("glove") and copy.wear("glove",1))
	assert(copy.bonus(1,"attack")==9 and copy.bonus(2,"focus")==4)
	file.sections.goods.erase("forged")
	assert(copy.read(file) and copy.forged.is_empty() and copy.bonus(2,"focus")==2)
	print("PASS forge payment, ownership, upgrades on repurchase and legacy saves")

func _herbs() -> void:
	var p := Party.new()
	var a := p.ailments[0]
	var bag := p.bag
	assert(bag.grant("Glassreed") and not bag.grant("Glassreed"))
	assert(a.lay("dazed") and not bag.drink("tea",p,0))
	assert(a.lay("poisoned") and bag.drink("tea",p,0))
	assert(p.dazed(0) and not a.active.has("poisoned") and a.advance(3.)==0)
	assert(bag.grant("Sunlace") and bag.grant("Starbells"))
	a.clear()
	for key: String in ["poisoned","hobbled","dazed"]: assert(a.lay(key))
	p.strike(12)
	assert(bag.drink("tea",p,0) and p.health[0]==p.maximum[0] and p.pace()==1.)
	assert(not p.afflicted() and not a.lay("dazed"))
	assert(not bag.drink("tea",p,0) and bag.counts.tea==1)
	p.health[0]=0
	assert(not bag.drink("tea",p,0) and bag.counts.tea==1)
	print("PASS tea cures learned ailments, protects against daze and skips wasted doses")

func _brew() -> void:
	var p := Party.new()
	var bag := p.bag
	for herb: String in LanternGoods.HERBS: assert(bag.grant(herb))
	assert(not bag.grant("kettle") and bag.power("tea")==40)
	assert(bag.grant("fieldbook") and bag.grant("kettle"))
	assert(not bag.grant("kettle") and bag.power("tea")==60)
	p.health[0] = 1
	assert(bag.drink("tea",p,0) and p.health[0]==61)
	assert(bag.drink("tea",p,0) and p.health[0]==p.maximum[0])
	var file := LanternRecord.new()
	bag.write(file)
	var copy := Goods.new()
	assert(copy.read(file) and copy.power("tea")==60)
	for flags: Array in [["fieldbook","kettle"],["Glassreed","Sunlace","Starbells","kettle"]]:
		file.set_value("goods","claimed",flags)
		assert(not copy.read(file))
	print("PASS prior harvests count toward the book, stronger brew and invalid hand-ins")

func _legacy() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("ward","chart",[Vector2i(1,-2),Vector2i(110,64)])
	var names: Array[String] = ["A\"B","Rósa","星","Gareth"]
	var lessons: Array[int] = [0,1,2,0]
	legacy.set_value("party","names",names)
	legacy.set_value("party","lessons",lessons)
	legacy.set_value("goods","counts",{"ink":1,"tea":2})
	var current := LanternRecord.new()
	assert(current.parse(legacy.encode_to_text())==OK)
	assert(current.get_value("ward","chart")==legacy.get_value("ward","chart"))
	assert(current.get_value("party","names")==names)
	assert(current.get_value("party","lessons")==lessons)
	assert(current.get_value("goods","counts")==legacy.get_value("goods","counts"))
	var previous := ConfigFile.new()
	assert(previous.parse(current.encode_to_text())==OK)
	assert(previous.get_value("party","names")==names)
	for bad: String in ["chart=[Vector2i(1, x)]","version=1\nversion=2","thing=Object(Node)","counts={"]:
		assert(current.parse("[ward]\n"+bad)!=OK)
	print("PASS legacy watch values round trip and invalid record syntax is rejected")
