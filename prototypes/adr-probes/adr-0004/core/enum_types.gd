# PROTOTYPE - NOT FOR PRODUCTION
@abstract class_name ProbeTask extends RefCounted
enum Status { WORKING, PROGRESSED, DONE, FAILED }
@abstract func run_slice(clocks: ClockView) -> ProbeTask.Status
