## The sink Boot stage 1 builds: writes each entry to the console. The only place in `src/`
## where the `print` family is allowed (ADR-0005 Decision 8).
class_name ConsoleLogSink
extends LogSink


## Prints the entry; a fault goes to the error stream.
func write(level: int, tag: StringName, text: String) -> void:
	var line: String = "[%s] %s: %s" % [Log.Level.keys()[level], tag, text]
	if level == Log.Level.FAULT:
		push_error(line)
	else:
		print(line)
