## Party movement story 014's recording (GDD `design/gdd/party-movement-and-camera.md` rule 24;
## AC-26; ADR-0010 Validation 17): `move` and the stick's `look` rate, held in segments of
## 1/`SEGMENTS_PER_SECOND` s (a frame boundary common to 30, 60 and 144 frames a second), for
## `SECONDS` s on the world clock. Played on `MovementTestPlace.course()` from the origin facing -Z:
## a walk turned toward the long wall and up the stair, slid along the wall, off the ledge, a turn
## and a tilt standing, then a walk pressed sideways into the wall up the slope, a step back and a
## stand. `schedule` gives each rate's frame times, with one step of `HITCH` s when asked (the QA
## edge case: `max_world_step` at the top of its range). Preloaded by the story's suites.
extends RefCounted

## Values change only at multiples of 1 / this, s.
const SEGMENTS_PER_SECOND: int = 6
## The recording's length on the world clock, s.
const SECONDS: int = 5
## A frame's start within this of a segment's start is in that segment (summed float steps).
const TIME_SLACK: float = 0.000001
## The long step the edge case puts inside the recording, s, and the segment it starts at (1.5 s,
## inside segments 9 to 14, whose values do not change).
const HITCH: float = 0.2
const HITCH_SEGMENT: int = 9

const STILL: Vector2 = Vector2.ZERO
const FORWARD: Vector2 = Vector2(0.0, -1.0)
const BACK: Vector2 = Vector2(0.0, 1.0)
const FORWARD_RIGHT: Vector2 = Vector2(0.3, -1.0)
const TURN_RIGHT_SOME: Vector2 = Vector2(0.6, 0.0)
const TURN_LEFT_SOME: Vector2 = Vector2(-0.6, 0.0)
const TURN_RIGHT: Vector2 = Vector2(1.0, 0.0)
const TURN_LEFT_TILT_UP: Vector2 = Vector2(-1.0, -0.5)

## Each segment's `move`, in order (30 segments, 5 s).
const MOVES: Array[Vector2] = [
	FORWARD, FORWARD, FORWARD, FORWARD, FORWARD, FORWARD, FORWARD, FORWARD, FORWARD,
	FORWARD, FORWARD, FORWARD, FORWARD, FORWARD, FORWARD,
	STILL, STILL, STILL, STILL,
	FORWARD_RIGHT, FORWARD_RIGHT, FORWARD_RIGHT, FORWARD_RIGHT, FORWARD_RIGHT, FORWARD_RIGHT,
	FORWARD_RIGHT, FORWARD_RIGHT,
	BACK, STILL, STILL,
]
## Each segment's stick `look` rate, in order (30 segments, 5 s).
const LOOKS: Array[Vector2] = [
	STILL, STILL, STILL, TURN_RIGHT_SOME, STILL, STILL, STILL, STILL, TURN_LEFT_SOME,
	STILL, STILL, STILL, STILL, STILL, STILL,
	TURN_RIGHT, TURN_RIGHT, TURN_LEFT_TILT_UP, TURN_LEFT_TILT_UP,
	STILL, STILL, STILL, STILL, STILL, STILL, STILL, STILL,
	STILL, STILL, STILL,
]


## The segment a frame starting at world time `time` plays (the last after the end).
static func segment_at(time: float) -> int:
	return mini(floori(time * SEGMENTS_PER_SECOND + TIME_SLACK), MOVES.size() - 1)


## Sets `input`'s `move` and stick `look` to the values of the segment holding `time`.
static func play(input: ScriptedInputActions, time: float) -> void:
	var segment: int = segment_at(time)
	input.set_move(MOVES[segment])
	input.set_look(LOOKS[segment], Vector2.ZERO)


## The frame times of a `SECONDS` s run at `rate` frames a second. With `hitch`, the frames from
## `HITCH_SEGMENT`'s start for `HITCH` s are one frame of `HITCH` s, then, when `HITCH` is not a
## whole number of frames, one short frame back onto the rate's boundaries, so every later frame
## lies inside one segment as before.
static func schedule(rate: int, hitch: bool = false) -> PackedFloat64Array:
	var times: PackedFloat64Array = PackedFloat64Array()
	var step: float = 1.0 / float(rate)
	var frames: int = SECONDS * rate
	var hitch_start: int = HITCH_SEGMENT * rate / SEGMENTS_PER_SECOND
	var hitch_frames: int = ceili(HITCH * float(rate) - TIME_SLACK)
	var index: int = 0
	while index < frames:
		if hitch and index == hitch_start:
			times.append(HITCH)
			var short: float = float(hitch_frames) * step - HITCH
			if short > TIME_SLACK:
				times.append(short)
			index += hitch_frames
			continue
		times.append(step)
		index += 1
	return times
