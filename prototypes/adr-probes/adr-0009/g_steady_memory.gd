# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# G: headless. Do Performance.MEMORY_STATIC and OBJECT_COUNT hold still over idle frames, and
# what does each catch? Four modes of 300 frames: 0 idle; 1 a temporary array made and freed in
# the frame; 2 a string built from a changing number; 3 an array that grows. The readings go into
# arrays sized beforehand, so the probe itself keeps nothing new.
var _n: int = 0
var _mem: PackedInt64Array = PackedInt64Array()
var _obj: PackedInt64Array = PackedInt64Array()
var _keep: Array[int] = []
var _mode: int = 0
func _initialize() -> void:
	_keep.resize(64)
	_mem.resize(300)
	_obj.resize(300)
func _process(_dt: float) -> bool:
	if _mode == 1:
		var tmp: Array[int] = [1, 2, 3, _n]   # transient
		_keep[0] = tmp[3]
	elif _mode == 2:
		var s: String = "a%d" % _n           # transient string
		_keep[1] = s.length()
	elif _mode == 3:
		_keep.append(_n)                     # retained growth
	_mem[_n] = int(Performance.get_monitor(Performance.MEMORY_STATIC))
	_obj[_n] = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	_n += 1
	if _n == 300:
		var dm: int = 0
		var d_o: int = 0
		for i: int in range(6, 300):
			if _mem[i] != _mem[5]: dm += 1
			if _obj[i] != _obj[5]: d_o += 1
		print("mode ", _mode, " frames with mem != frame5: ", dm, " obj != frame5: ", d_o, " last-first ", _mem[299] - _mem[5])
		_n = 0
		_mode += 1
		if _mode > 3:
			return true
	return false
