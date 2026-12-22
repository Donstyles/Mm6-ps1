extends SceneTree

const Company = preload("res://src/market/company.gd")

const Portraits = preload("res://src/market/portraits.gd")

func _portraits() -> void:
	var p := Company.new()
	var ui := Portraits.new()
	assert(p.faces==Company.FACES)
	assert(not p.set_faces(["aldith",1,"wenna","tobin"]))
	assert(not p.set_faces(["aldith","corm","wenna","other"]))
	assert(p.faces==Company.FACES)
	var first := Portraits.Idle.new(0)
	var again := Portraits.Idle.new(0)
	var second := Portraits.Idle.new(1)
	var blink := false
	var glance := false
	var independent := false
	for frame: int in 1500:
		for idle: Portraits.Idle in [first,again,second]: idle.tick(1./60.,Portraits.Pose.REST)
		assert(first.pose==again.pose)
		independent = independent or first.pose!=second.pose
		blink = blink or first.pose==Portraits.Pose.BLINK
		glance = glance or first.pose in Portraits.GLANCES
	assert(blink and glance and independent)
	assert(p.begin(0) and ui.state(p,0)==Portraits.Pose.ACTING)
	p.strike(81)
	assert(ui.state(p,0)==Portraits.Pose.HURT)
	p.advance(.41)
	assert(ui.state(p,0)==Portraits.Pose.BATTERED)
	p.strike(27)
	assert(ui.state(p,0)==Portraits.Pose.DOWN)
	p.mend(32)
	assert(ui.state(p,0)==Portraits.Pose.REST)
	print("PASS painted faces, seeded idle variants, damage priority and revival")

func _initialize() -> void:
	_portraits()
	var party: Company = Company.new()
	assert(party.names==["Aldith","Corm","Wenna","Tobin"])
	assert(party.health==[108,92,63,36])
	assert(party.begin() and party.begin() and party.begin() and party.begin())
	assert(not party.begin())
	assert(party.advance(.05).is_empty())
	assert(party.advance(.75).size()==4)
	assert(party.advance(3.).is_empty())
	assert(party.begin(2))
	party.strike(200)
	assert(party.health[0]==0 and not party.begin(0))
	party.rest()
	assert(party.health==party.maximum)
	assert(party.begin(1))
	party.strike(120)
	party.strike(99)
	assert(party.advance(1.).is_empty())
	assert(party.health[1]==0)
	print("PASS first party, commitment, release, recovery, death and rest")
	assert(not party.configure(["a","b","c","d"],["warden","wrong","tender","hewer"]))
	assert(party.names[0]=="Aldith")
	assert(not party.configure(["a","b","c","  "],party.callings))
	assert(not party.configure(["a","b","c","d"],["warden"]))
	assert(party.configure(["A","B","C","D"],["tender","scrivener","wayfarer","warden"]))
	assert(party.max_mana==[44,66,19,0])
	assert(party.begin(1,true) and party.mana[1]==55)
	assert(not party.begin(1,true) and party.mana[1]==55)
	assert(party.begin(3,true) and party.actions[3].effect=="guard")
	party.mana[2] = 0
	assert(not party.begin(2,true) and party.begin(2))
	party.strike(200)
	assert(party.mend(32)==0 and party.health[0]==32 and not party.begin(0))
	party.advance(2.)
	assert(party.begin(0,true))
	party.rest()
	assert(party.max_mana==party.mana)
	for job: String in party.order:
		assert(party.configure(party.names,[job,job,job,job]))
		assert(party.begin() and party.actions[0].effect=="hit")
	print("PASS formation validation, all six callings, skill commitment, mana and revival")
	assert(not party.learn(0,1) and party.lessons[0]==0)
	party.bag.coins = 12
	assert(not party.learn(4,1) and not party.learn(0,3) and party.bag.coins==12)
	assert(party.learn(0,1) and party.bag.coins==0 and party.learn(0,2))
	assert(not party.learn(1,1) and party.lessons==[2,0,0,0])
	print("PASS tuition, insufficient funds, invalid lessons and free retraining")
	quit()
