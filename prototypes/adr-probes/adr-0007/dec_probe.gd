# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var off_json := 0
	var off_tof := 0
	var worst := 0.0
	var examples: Array = []
	var total := 0
	for k in range(1, 200001):
		var s := "%d.%03d" % [k / 1000, k % 1000]
		var exact := float(k) / 1000.0
		var j: float = JSON.parse_string(s)
		var t := s.to_float()
		total += 1
		if j != exact:
			off_json += 1
			worst = maxf(worst, absf(j - exact) / exact)
			if examples.size() < 6: examples.append(s)
		if t != exact: off_tof += 1
	print("decimals with 3 places from 0.001 to 200.000: %d; JSON differs from correctly rounded: %d; to_float differs: %d; worst relative error %s" % [total, off_json, off_tof, str(worst)])
	print("examples: %s" % [examples])
	var lits := {"0.4": 0.4, "0.05": 0.05, "0.1": 0.1, "0.2": 0.2, "0.15": 0.15, "0.3": 0.3, "0.6": 0.6, "1.2": 1.2, "0.12": 0.12, "3.75": 3.75, "0.35": 0.35, "1.5": 1.5, "0.45": 0.45}
	var bad := []
	for s in lits:
		if JSON.parse_string(s) != lits[s]: bad.append(s)
	print("GDScript literals that differ from JSON's reading: %s" % [bad])
	quit()
