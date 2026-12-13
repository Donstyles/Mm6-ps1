## Every service built at Boot, null until its stage builds it (ADR-0005 Decision 9, Key
## Interfaces). A whole-game test may pre-fill only the fields typed on a narrow base. Each later
## story adds its own field, its stage line and its append to `built` (Guideline 13); a field
## whose class does not exist yet is not declared.
class_name Services
extends RefCounted

## Where log entries go. Pre-fillable.
var log_sink: LogSink
## The game's logger, over `log_sink`.
var logger: Log
## Who answers the window's close request. Pre-fillable.
var app_exit: AppExit
## Read-only clocks.
var clock_view: ClockView
## The one writer of `clock_view`, handed to Game flow.
var clock_writer: ClockWriter
## Chance streams by name.
var chance: ChanceStreams
## Every connection in the game; built at Boot stage 11 (Boot story 011). Null until then.
var wiring: Wiring
## Every module with `teardown()`, in the order built.
var built: Array[Object] = []
