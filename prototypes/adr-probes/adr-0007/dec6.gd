# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var off := 0
	for k in range(1, 2000001):
		var s := "%d.%06d" % [k / 1000000, k % 1000000]
		if JSON.parse_string(s) != float(k) / 1000000.0: off += 1
	print("6 places, 0.000001 to 2.000000: 2000000 values, JSON differs from correctly rounded: %d" % off)
	quit()
