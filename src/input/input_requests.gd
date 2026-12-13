## The kit's requests of Input (ADR-0009 Decisions 2, 6 and 9): the overlays (Text entry, Capture)
## and the letter board. Each answers at once, false and a log line when the GDD forbids it
## (States and Transitions 1), and takes effect at the next `read_input`. `InputSystem.requests()`
## gives the real one; `RecordingInputRequests` (tests/support/fakes/) is the kit's test double.
@abstract
class_name InputRequests
extends RefCounted

## Starts Text entry over Menu or Conversation; false and a log line otherwise. Switches the
## reader's key pass-through at once, before the next flush (Decision 2).
@abstract func begin_text_entry() -> bool
## Ends Text entry; the reader takes every key again at once. Nothing when it is not live.
@abstract func end_text_entry() -> void
## A letter board is open: the live context is Menu until it closes (ruling R30).
@abstract func letter_board_opened() -> void
## The letter board closed: the live context is the base again.
@abstract func letter_board_closed() -> void
## Starts Capture of slot `slot_index` (1 or 2) of `action` on `device`, over Menu only; false
## and a log line otherwise, or for a slot that is not offered (`delete`'s keyboard slots).
@abstract func begin_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool
## Gives up the Capture in progress at the next `read_input`, nothing bound.
@abstract func cancel_capture() -> void
