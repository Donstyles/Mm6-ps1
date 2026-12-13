## Rule 19 from a system 35 screen's "Quit"; Game flow implements it through an adapter.
@abstract
class_name GameQuit
extends RefCounted

## As GameFlow.quit_game(): never refused; does nothing once closing began.
@abstract func quit_game() -> void
