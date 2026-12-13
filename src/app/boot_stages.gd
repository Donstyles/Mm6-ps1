## One method per Boot stage (ADR-0005 Decision 9). Each line builds a field only if it is still
## null, so a test that pre-filled a field keeps it.
class_name BootStages
extends RefCounted


## Stage 1: log sink (a `ConsoleLogSink` if null), logger, `app_exit` (from `make_app_exit`),
## the engine's own quit turned off, `clock_view`, `clock_writer`, `chance`. The physics
## behaviour check is story 017; the Deferrer is built at the end of stage 2.
func stage_1(services: Services, tree: SceneTree, make_app_exit: Callable) -> void:
	if services.log_sink == null:
		services.log_sink = ConsoleLogSink.new()
	if services.logger == null:
		services.logger = Log.new(services.log_sink)
	if services.app_exit == null:
		services.app_exit = make_app_exit.call(services.logger)
	tree.auto_accept_quit = false
	if services.clock_view == null:
		services.clock_view = ClockView.new()
	if services.clock_writer == null:
		services.clock_writer = ClockWriter.new(services.clock_view)
	if services.chance == null:
		services.chance = ChanceStreams.new(services.logger)
	for module: Object in [services.log_sink, services.logger, services.app_exit,
			services.clock_view, services.clock_writer, services.chance]:
		if module.has_method("teardown") and not services.built.has(module):
			services.built.append(module)
