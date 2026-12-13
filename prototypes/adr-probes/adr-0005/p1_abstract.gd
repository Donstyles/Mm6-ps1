# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	_a(); _b(); _c(); _d(); _e()
	print("P1 done")
	quit()
func _a() -> void:
	print("P1a load('base_sink.gd').new():")
	var s: Script = load("res://base_sink.gd")
	print("  can_instantiate=", s.can_instantiate(), " is_abstract=", s.is_abstract())
	var o = s.new()
	print("  result=", o, " script=", o.get_script() if o else null, " has strike=", o.has_method("strike") if o else null)
func _b() -> void:
	print("P1b fake typed as base:")
	var fake: BaseSink = FakeSink.new()
	var user := UserOfSink.new(fake)
	user.hit(3)
	print("  fake.calls=", fake.calls, " user.heard=", user.heard)
	var real: BaseSink = RealSink.new()
	var user2 := UserOfSink.new(real)
	user2.hit(5)
	print("  real.total=", (real as RealSink).total, " user2.heard=", user2.heard, " helper=", fake.describe())
	user.teardown(); user2.teardown()
func _c() -> void:
	print("P1c subclass without _init of base with _init(p), new() with no arg:")
	var a = load("res://sub_no_init.gd").new()
	print("  ->", a)
func _d() -> void:
	var a2 = SubNoInit.new("x")
	print("P1d SubNoInit.new('x') label=", a2.label, "; SubWithInit.new() label=", SubWithInit.new().label)
func _e() -> void:
	print("P1e IncompleteSink load:")
	var inc = load("res://incomplete_sink.gd")
	print("  load ->", inc)
