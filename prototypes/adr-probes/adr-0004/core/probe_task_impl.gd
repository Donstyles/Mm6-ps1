# PROTOTYPE - NOT FOR PRODUCTION
class_name ProbeTaskImpl extends ProbeTask
signal level_seen(level: ClockView.Level)
var kind: ClockView.Level = ClockView.Level.STOPPED
func run_slice(_clocks: ClockView) -> ProbeTask.Status:
	level_seen.emit(kind)
	return ProbeTask.Status.DONE
