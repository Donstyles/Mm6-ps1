# PROTOTYPE - NOT FOR PRODUCTION
class_name FlowClock extends ClockSource
## Prototype of Game flow's clock adapter: formulas 2, 3, 4 and rule 15.
const TIME_EPSILON := 0.000001
var max_world_step := 0.10
var slow_max_duration := 1.0
var resume_delay := 0.0
var max_play_step := 1.0
var level := ClockView.Level.STOPPED
var play_time := 0.0
var _view: ClockView
var _writer: ClockWriter
var _running_since := -1.0
var _slows: Array = []   # [speed, duration, made_at]
func _init(view: ClockView, writer: ClockWriter) -> void: _view = view; _writer = writer
func slow(speed: float, duration: float) -> void:
	_slows.append([clampf(speed, 0.0, 1.0), minf(duration, slow_max_duration), _view.interface_time()])
func advance(frame_time: float) -> void:
	var ft := frame_time
	if is_nan(ft) or is_inf(ft) or ft < 0.0: ft = 0.0
	var frame_start := _view.interface_time()
	var now := frame_start + ft
	var speed := 1.0
	var live: Array = []
	for s in _slows:
		if now - float(s[2]) < float(s[1]) - TIME_EPSILON:
			live.append(s); speed = minf(speed, float(s[0]))
	_slows = live
	if level == ClockView.Level.RUNNING:
		if _running_since < 0.0: _running_since = frame_start
	else:
		_running_since = -1.0
	var world_running := 1.0 if level == ClockView.Level.RUNNING and frame_start - _running_since >= resume_delay - TIME_EPSILON else 0.0
	var stage_running := 1.0 if level <= ClockView.Level.STAGED else 0.0
	var capped := minf(ft, max_world_step)
	if level < ClockView.Level.STOPPED: play_time += minf(ft, max_play_step)
	_writer.write(capped * speed * world_running, capped * stage_running, ft, speed, level)
