# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	var top: int = 4294967295
	print("float(2^32-1)/2^32.0 = %.17f  <1: %s" % [top / 4294967296.0, top / 4294967296.0 < 1.0])
	print("int division randi()/4294967296 -> ", top / 4294967296)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var mx := 0.0
	for i in 2000000:
		var f := rng.randf()
		if f > mx: mx = f
	print("randf max over 2e6 draws = %.12f" % mx)
	var s: int = 9007199254740991
	var txt := JSON.stringify({"s": s})
	var back = JSON.parse_string(txt)["s"]
	print("stringify int: ", txt, " parsed type ", typeof(back), " int(back)==s ", int(back) == s)
	var txt2 := JSON.stringify({"s": back})
	var back2 = JSON.parse_string(txt2)["s"]
	print("re-stringify parsed float: ", txt2, " int==s ", int(back2) == s)
	var txt3 := JSON.stringify({"s": back}, "", true, true)
	print("full_precision: ", txt3, " int==s ", int(JSON.parse_string(txt3)["s"]) == s)
	var s2: int = 9007199254740990
	print("2^53-2 via float re-stringify: ", JSON.stringify({"s": float(s2)}))
	quit()
