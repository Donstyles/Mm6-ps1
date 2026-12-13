# PROTOTYPE - NOT FOR PRODUCTION
class_name FrameLoop extends Node
const PHASES: Array[StringName] = [&"f0_modes", &"f2_input", &"w1_heroes", &"w2_creatures",
	&"w3_conditions", &"w4_bodies", &"w4_shots", &"w4_landings", &"f4_stage", &"f5_end_frame",
	&"f6_present", &"f7_between"]
const NO_DRAIN: Array[StringName] = [&"f6_present", &"f7_between"]
var _steps: Dictionary = {}
var _deferrer: Deferrer
var _clock_source: ClockSource
var _clocks: ClockView
var _sealed := false
var _in_frame := false
var _driven_by_engine := true
var faults: PackedStringArray = []
func setup(deferrer: Deferrer, clock_source: ClockSource, clocks: ClockView, driven_by_engine: bool = true) -> void:
	_deferrer = deferrer; _clock_source = clock_source; _clocks = clocks
	for p in PHASES: _steps[p] = [] as Array[Callable]
	process_mode = Node.PROCESS_MODE_ALWAYS
	_driven_by_engine = driven_by_engine
	set_process(driven_by_engine)
func _ready() -> void:
	set_process(_driven_by_engine)
func add_step(phase: StringName, step: Callable) -> void:
	if _sealed: faults.append("add_step after the first frame: " + phase); return
	if not _steps.has(phase): faults.append("unknown phase " + phase); return
	(_steps[phase] as Array[Callable]).append(step)
func deferrer() -> Deferrer: return _deferrer
func run_frames(n: int, frame_time: float) -> void:
	for i in n: _run_one(frame_time)
func _process(delta: float) -> void:
	if not _driven_by_engine: return
	_run_one(delta)
func _run_one(frame_time: float) -> void:
	if _in_frame: faults.append("re-entered"); return
	_in_frame = true; _sealed = true
	_run_phase(&"f0_modes")
	_clock_source.advance(frame_time)
	for i in range(1, PHASES.size()): _run_phase(PHASES[i])
	_in_frame = false
func _run_phase(phase: StringName) -> void:
	_deferrer.enter_phase(phase)
	for s: Callable in _steps[phase]: s.call(_clocks)
	if not NO_DRAIN.has(phase): _deferrer.drain()
