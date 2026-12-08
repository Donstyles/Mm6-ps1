# Party Movement and Camera

> **Status**: In Design
> **Author**: project owner + agents
> **Last Updated**: 2026-12-08
> **Last Verified**: 2026-12-08
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands; Pillar 1: One Place, Folded

## Summary

[To be designed]

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `[To be designed]`

## Overview

Party movement and camera is how the player's hands become walking and
looking. The four heroes move as one body, seen from its eyes. The player
walks and sidesteps with one hand and turns and tilts the view with the other,
at any moment, whatever the heroes are doing. The same body climbs steps,
falls off edges, wades through shallow water, presses through a crowd of
creatures and rides lifts.

The system owns six things:

- **The body**: its size, where its eyes are, and what it can stand on and fit
  through.
- **Walking**: how fast, how quickly it starts and stops, and what slows it.
- **Looking**: how the view turns and tilts for a stick and for a mouse.
- **Everything the ground does**: steps, slopes, drops, water, walls.
- **Riding**: being carried by a lift or any other moving platform.
- **The view itself**: how wide it is, how it moves with each step, and how
  another system may borrow it for a staged moment.

It does not own which buttons walk and look, or the player's sensitivity
(1 Input and bindings), what a fall or a blow does to a hero (9 Hits, damage
and defence), how creatures move (12 Creature behaviour), the lift as a
machine (14 Shortcuts and mechanisms), what the party can point at and use
(5 Interaction), or how the picture is drawn (4 Period rendering).

How the decisions in this document were made. The owner's instruction of
2026-12-08, verbatim: "Stop asking so many questions man. You have free reign.
You know what I want." No choice in this document was put to the owner as a
question. Each one is the authoring agent's, reasoned from the concept, the
pillars, the art bible and the written design documents, and each stands until
the owner overrules it. Three of them shape the whole game and are listed
first in Open Questions: the party cannot jump, walking backwards is slower,
and ordinary creatures cannot hold the party in place.

The game needs this system first among the systems of the game world because
Pillar 4 opens with it: "The party moves as one body and can always
reposition". The combat room, the concept's go or no-go test, is this system
plus Hero actions and one creature.

Alternative considered: move in steps on a grid, as many party games of the
period did. Rejected. The concept's own words for the half minute of play are
"strafe around a pack while timing each hero's committed swing", and the owner
is recorded there as asking for "a blend of deliberate, weighty combat and
fast free-flowing skirmish". A grid gives neither.

This document describes behaviour only. How the engine is made to do it is for
an architecture decision record.

## Player Fantasy

The player uses this system every second of the game. The promise, in the
concept's own words: **quick feet, heavy hands**. The feet are this system's
half. They are never taken away.

The moment: three creatures close on the party in a ruined court. The player
sidesteps left around a well without looking at it, keeping the nearest
creature in the middle of the view. A hero's swing is still winding up. A
second creature raises its arm; the player takes two steps back, the blow
falls short, and the swing lands. At no point did the game hold the feet
still: not for the swing, not for the creature's blow, not for the crowd.

Two pillars carry this:

- Pillar 4: "The party moves as one body and can always reposition; each
  hero's attack or spell is a separate, committed, timeable act with a price
  if mistimed." The hands commit. The feet do not.
- Pillar 1: "anything you can see, you can eventually stand on." The view
  tilts so that the player can look up at what they will one day stand on,
  and the body is built so that standing there is possible.

The fence around it: free feet are not safe feet. The player can always move,
but not always fast enough or in the right direction. Walking backwards is
slower than walking forwards, so backing away from a fight costs ground, and
running from one means turning your back on it. An edge has no rail unless
the world built one.

What this asks of the design:

- Nothing a hero does, and nothing an ordinary creature does, stops the
  party's feet.
- The view answers the hand in the same frame, with nothing smoothed.
- Walking starts and stops almost at once. The body has no slide.
- The same press covers the same ground at any frame rate.
- The world never traps the body: not a crowd, not a lift, not a corner.
- A place the player can see and reach on foot can be stood on.

Alternatives considered. "You are four people walking as one": true, but it
is felt through the plates and voices, which belong to other systems. "The
mountain is climbable": that is Pillar 1's promise and it is kept by the
world's roads; this system only has to make sure the body never breaks it.

`creative-director` lens applied by the authoring agent. The candidate
framings were not put to the owner; the owner may pick another.

## Detailed Design

### Core Rules

Words used here. The **body** is the one shape that stands for all four
heroes in the world. The **view** is what the player sees: a point at the
body's eyes and the way it faces. **Facing** has two parts: the **turn**
(left and right, all the way round) and the **tilt** (up and down).
**Ground** is anything the body can stand on. A **mover** is ground or a wall
that moves: a lift, a gate, a bridge that swings.

**1. One body.** The party is one upright body, `body_radius` wide
(0.4 m) and `body_height` tall (1.8 m), with rounded ends. The view sits at
`eye_height` (1.6 m) above its feet. The four heroes have no places of their
own in the world. The body does not lean, crouch or lie down.

**2. When it moves.** The party walks and looks only while Input and
bindings' Exploring context is live. All movement of the body is measured on
Game flow's world clock. When the world is held, the body is held with it,
speed and all, and goes on exactly as it was.

**3. Looking.** The `look` action turns and tilts the view.

- The turn is free all the way round. The tilt stops at `pitch_limit` (75°)
  up and down.
- From a stick, `look` arrives as a rate. The view turns at up to
  `turn_speed_yaw` and tilts at up to `turn_speed_pitch` (formula 1).
- From a mouse, `look` arrives as a distance. Each unit turns the view by
  `mouse_degrees` (formula 2).
- Nothing is smoothed, sped up or slowed down. The view never turns or
  centres itself, never rolls, and is never pulled towards a creature.
- Looking is the player's hand, not the world. It is not slowed when the
  world is slowed (Game flow, rule 7). A stick's turn is measured on the
  interface clock, with one frame counted as no longer than Game flow's
  `max_world_step`, so a stalled frame cannot spin the view.

**4. Walking.** The `move` action walks the body. Its direction is taken
against the turn only, so looking up or down does not change where "forward"
is. Forwards and sideways the body walks at the party's walking speed, scaled
by how far the stick is pushed. Backwards it walks at `back_factor` (0.75) of
that, and directions between are in between (formula 3).

Why backwards is slower. Circling a creature, the concept's "strafe around a
pack", is free. Backing away while still watching costs ground, and getting
away fast means turning round. Creature behaviour gets a plain number to
design against: a creature faster than three quarters of the party's speed
catches a party that backs away, and one slower than the party's speed can be
outrun by a party that turns.

**5. The walking speed is a stat, and nothing stops the feet.** The party's
walking speed is the stat `party_walk_speed` in Heroes and party's catalogue:
bearer the party, tier 3, base `walk_speed_base` (5.0 m/s), lowest value
`walk_speed_min` (1.5 m/s), highest `walk_speed_max` (9.0 m/s), step 0.01.
Any system slows or speeds the party by adding a modifier to it under Heroes
and party's rules, and in no other way.

- The lowest value is above nothing on purpose. No condition, load or act
  can bring the party to a stop. This is Pillar 4's "can always reposition",
  kept by arithmetic.
- This system never reads what a hero is doing. An act does not slow the
  feet unless Hero actions adds a modifier, and then only down to the lowest
  value.
- The heroes' own attributes do not enter the base. A slow hero does not
  slow the party.

**6. Starting and stopping.** The body reaches its full speed within
`accel_time` (0.12 s) and stands still within `stop_time` (0.08 s) of the
stick being let go (formula 4). A change of direction is made at the same
rate as a start. There is no slide.

**7. Walking slowly.** A new held action, `walk_slowly`, multiplies the
walking speed by `careful_factor` (0.4) while it is held. It exists for keys,
which cannot be pushed halfway: an edge, a narrow bridge or a lift needs
small steps. It works with a stick as well. It is added to Input and
bindings' table of actions with this document.

**8. No jump.** The party cannot jump, crouch, swim or climb. It gets higher
by slopes, stairs and movers, and lower by those and by dropping off an edge.

Why. The world is "one interconnected handcrafted place" whose gates are
"barred from the far side". Every jump height would have to be defended at
every wall, gate and ledge of that world, and one missed spot would open a
road that the world meant to be earned. Fights stay on the ground, where a
creature's tell and reach can be read. What it costs: the small joy of
hopping about, and some places a player will feel they ought to reach. This
is the first open question for the owner.

**9. Steps.** A rise of `step_height` (0.4 m) or less is walked up without
losing speed, if there is room for the body on top. A higher one is a wall.
A drop of `step_height` or less is walked down the same way: the body stays
on the ground and no landing is announced. The view's height follows a step
over `step_smooth_time` (0.08 s), so stairs do not jolt the picture.

**10. Slopes.** Ground no steeper than `max_slope` (40°) is walked on like
flat ground. Steeper ground cannot be walked up, and a body that finds itself
on it slides down at up to `slide_speed` (4 m/s) until it reaches ground it
can stand on. While sliding the player can still steer across the slope.

**11. Falling.** A body with no ground under it falls, faster each moment by
`fall_accel` (22 m/s each second) up to `fall_speed_max` (30 m/s)
(formula 5). In the air the player can still steer, at `air_control` (0.3)
of the usual rate. Any edge can be walked off; there is no unseen rail.

When the body lands, this system announces the landing with the height
fallen and the speed. What a fall does to the heroes is Hits, damage and
defence's rule. Until that rule exists a fall harms nobody.

**12. Walls.** A body that walks into a wall at an angle slides along it. It
never sticks to a wall, a corner or a doorframe. The body's movement in one
step is swept from where it was to where it is going, so it cannot pass
through anything however long the step.

**13. Water.** Water no deeper than `wade_depth` (0.5 m) is ground: the body
walks through it at `wade_factor` (0.6) of its speed. Deeper water is closed.
Its edge is a wall, and the world must make that edge plain to the eye.

**14. Creatures do not hold the party.** An ordinary creature is solid to the
body at first. If the player keeps walking into it for `shove_delay`
(0.25 s), the body presses through it at `shove_factor` (0.35) of its speed
for as long as they overlap. So a ring of creatures slows the party and
costs it blows, and never traps it.

A creature whose data marks it as **barring the way** is a wall and cannot be
pressed through. The art bible already describes such creatures: "Above
eye-line and wider than the road". Which creatures are marked is Creature
roster and threat reading's choice. The top of any creature is not ground: a
body that lands on one slides off.

**15. Pushes.** Another system may push the party: a speed and a direction,
no more than `push_speed_max` (8 m/s). The push is added to the party's own
walking and fades to nothing at a steady rate over `push_decay_time` (0.3 s)
(formula 6). The player keeps control throughout. A new push replaces what is
left of the last one. A push is the only way a blow, a blast or a wind moves
the party.

**16. Riding.** A body standing on a mover is carried by it exactly: across,
up, down, and round with it if it turns, the view turning by the same angle.
The party can walk about on a mover as on still ground.

- A body that walks or is carried off a mover keeps the mover's speed until
  it lands or stops.
- A mover never crushes the body. A mover that would press the body into
  something solid pushes it aside where there is room. Where there is none,
  this system tells the mover's owner that it is **blocked by the party**,
  and that owner must stop or turn the mover back. Shortcuts and mechanisms
  owns that duty.
- A mover is expected to move no faster than `platform_speed_max` (6 m/s).
  The body stays on a faster one, and it is reported as a fault in the
  mover's data.

**17. Safe ground.** While the body has stood on still ground it can walk on
for `safe_ground_time` (1.0 s), that spot is remembered as **safe ground**.
The party is returned there, facing as it faced, if:

- it falls below the lowest point the area allows;
- it comes to rest in deep water or anywhere else it cannot stand;
- it is held inside something solid for `stuck_time` (2.0 s).

The return is announced with its cause. What it costs, if anything, belongs
to the system that owns that harm. This rule is a net under the world's
mistakes, not a way to travel.

**18. Placing the party.** Another system may place the party at a point
with a facing: on arriving in an area, on loading, after defeat. The body
then stands still, any push is gone, and the point becomes safe ground. If
the point is not free, the nearest free ground within `place_search` (2 m) is
used. If there is none the request is refused and reported.

**19. The view.** The picture's height spans `view_fov` (60°). Three things
move the view apart from the player's hand, and all three are small:

- **Step bob**: the view dips by `bob_height` (0.03 m) with each footfall
  (formula 7).
- **Landing dip**: on landing from a real fall the view dips by up to
  `land_dip_max` (0.12 m) and returns over `land_dip_time` (0.2 s)
  (formula 8).
- **Step smoothing** (rule 9).

Two options belong to the player: `view_fov` between 50° and 75°, and
`view_bob` on or off, which also governs the landing dip. This system never
shakes the view. A shake to mark a blow would be Combat presentation and
feedback's, with its own option.

**20. Borrowing the view.** During a staged mode another system may take the
view: move it and turn it away from the body's eyes. It must give it back.
When the staged mode ends the view returns to the eyes, facing as it faced
before, over `view_return_time` (0.3 s). If the borrower forgets, the return
happens anyway. The body does not move while the view is away.

**21. The view line.** This system offers every other system one line: from
the view, straight ahead through the middle of the picture. Interaction uses
it to find what the party points at; Hero actions uses it to aim. How far
either reaches is theirs.

**22. What others can read.** Any system may read, each frame: where the body
is, how fast it is moving and which way, its facing, whether it is on ground,
in the air, sliding or on a mover, and the view line. This system announces:
a footfall (with the kind of ground), leaving the ground, a landing (height
and speed), a return to safe ground (with its cause), being placed, and
pressing through a creature (which one).

**23. What is saved.** Where the body is, its facing, the area it is in and
its safe ground. In World state and object identity's terms these are
permanent. Speed, pushes and the step bob are not saved: a loaded party
stands still.

**24. The same at any frame rate.** The same input held for the same time on
the world clock covers the same ground and turns the same angle at 30, 60
and 144 drawn frames a second. The picture moves smoothly between steps of
the world clock at any of them.

**25. What the body asks of the world.** These follow from rule 1 and bind
everyone who builds a place:

| The world must | Number |
|---|---|
| Make every passage the party is meant to use at least this wide and high | 1.0 m and 2.0 m |
| Keep every stair riser and kerb the party is meant to climb at or under | `step_height`, 0.4 m |
| Keep every walked slope at or under | `max_slope`, 40° |
| Make every platform the party rides at least this wide | 1.6 m |
| Mark deep water and the lowest point of each area | In the area's data |
| Name the kind of ground underfoot (stone, earth, wood, water and so on) | In the area's data, for footfalls |

`game-designer`, `ux-designer` and `gameplay-programmer` lenses applied by
the authoring agent; no separate specialist was consulted. What each added:
*game-designer*, rules 4, 5, 8 and 14, the choices that decide what moving
costs and what it can never cost. *ux-designer*, rules 3, 7 and 19: nothing
between the hand and the view, a way to take small steps on keys, and
comfort options. *gameplay-programmer*, rules 12, 16, 17 and 24: the cases
that break a first-person body in practice, and a net under them.

### States and Transitions

**The body.** It is in exactly one of these states.

| State | Meaning | The player can |
|---|---|---|
| On ground | Standing or walking on still ground | Walk and look |
| On a mover | Standing or walking on ground that moves | Walk and look; carried as well |
| In the air | Nothing underfoot | Look; steer at `air_control` |
| Sliding | On ground steeper than `max_slope` | Look; steer across the slope |
| Held | The world is stopped or staged | Nothing. The Exploring context is not live. |

| From | To | When |
|---|---|---|
| On ground | In the air | The ground ends, or drops away faster than the body follows |
| On ground | On a mover | The ground underfoot is a mover |
| On ground | Sliding | The ground underfoot is steeper than `max_slope` |
| On a mover | On ground | The body steps onto still ground |
| On a mover | In the air | The body leaves the mover with nothing underfoot. It keeps the mover's speed. |
| In the air | On ground, On a mover | It lands. The landing is announced. |
| In the air | Sliding | It lands on ground steeper than `max_slope`, or on a creature |
| Sliding | On ground | It reaches ground it can stand on |
| Sliding | In the air | The slope ends |
| Any | Held | The level in force is no longer Running |
| Held | The state it left | The world runs again. Speed, push and place are as they were. |
| Any | On ground | The party is placed (rule 18) or returned to safe ground (rule 17) |

Wading (rule 13) and pressing through a creature (rule 14) are not states.
They are On ground, with a factor on the speed.

**The view.**

| State | Meaning | Leaves when |
|---|---|---|
| At the eyes | The view is at `eye_height` and the player turns it | A staged mode's owner takes it |
| Borrowed | Another system moves it. The player's `look` does not fire: the context is Watching. | The staged mode ends, or the borrower gives it back |
| Returning | Moving back to the eyes over `view_return_time` | It arrives |

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns what |
|---|---|---|---|
| 1 Input and bindings | `move`: a direction with a length from 0 to 1. `look`: a rate or a distance, already shaped, scaled and inverted. `walk_slowly`: held or not. | A request, with this document, to add `walk_slowly` to its table | Input owns shaping, sensitivity and inversion. This system owns the speeds, the easing and what the view does with `look`. |
| 6 Game flow | The world clock; the interface clock for stick look; the level in force | Nothing | Game flow owns the clocks. The body moves on the world clock only (rule 2). |
| 7 Heroes and party | The final value of `party_walk_speed`, and "stat changed" | The stat itself, added to the catalogue at start-up | Heroes and party owns how modifiers combine. This system owns the stat's base, lowest and highest values. |
| 9 Hits, damage and defence | A push, when a blow should move the party | The landing announcement: height and speed | System 9 owns whether a fall or a blow harms. This system only moves the body. |
| 10 Conditions | Nothing directly | Nothing | A condition slows the party by a modifier on `party_walk_speed`, through Heroes and party. |
| 12 Creature behaviour | Where each creature's body is. Notice when a barring creature is blocked by the party. | Where the party is, how fast and which way it moves, and its facing | System 12 owns how creatures move and what they notice. The numbers of rule 4 are its yardstick. |
| 13 Creature roster and threat reading | Which creatures are marked as barring the way | Nothing | System 13 owns the mark. |
| 14 Shortcuts and mechanisms | Each mover's movement | "Blocked by the party" (rule 16) | System 14 owns the mover as a machine and must stop or turn back a blocked one. This system owns riding. |
| 5 Interaction, 8 Hero actions | Nothing | The view line (rule 21) | Each owns how far it reaches and what it does with what it finds. |
| 3 World structure and area loading | Arrival points; the lowest point of each area; deep water; the kind of ground | Requests to be placed are theirs to make | System 3 owns areas. This system owns the body inside them. |
| 15 Rest shrines, defeat and return; 27 Save and load | Requests to place the party | What is saved (rule 23) | Each owns when the party is placed. |
| 36 Sound playback and mix | Nothing | The view, as the listener. Footfalls and landings, which this system asks to be heard. | Sound owns how they are mixed. This system owns the list of its own sounds. |
| 39 Staged entrances | A borrowed view (rule 20) | Where the eyes are, to return to | System 39 owns what the view does while borrowed. |
| 28 Settings | The stored values of `view_fov` and `view_bob` | The two options and their defaults | Settings owns storage. |
| 4 Period rendering | Nothing | The view and its `view_fov` | Period rendering owns how the picture is drawn from it. |
| 31 Combat presentation and feedback | Nothing from this document | The body's state and announcements | Any shake of the view is system 31's, added on top of the view. |
| 46 Set-piece stealth | Nothing | The party's speed, which `walk_slowly` lowers | Whether slow steps are quieter is system 12's and 46's choice. |

## Formulas

The starting values are first settings. None has been tried in a running
game. Speeds are in metres a second, angles in degrees.

### 1. Turning with a stick

The stick_turn formula is defined as:

`stick_turn = look_rate × turn_speed × look_step`, where
`look_step = min(frame_time, max_world_step)`

It is worked once for the turn, with `turn_speed_yaw`, and once for the tilt,
with `turn_speed_pitch`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| look_rate | float | −3.0 to 3.0 | calculated | Input and bindings' formula 3, for this axis. −1 to 1 at the player's starting sensitivity. |
| turn_speed_yaw | float | 90–360 °/s | data file | The turn at a full push. Starting value 180. |
| turn_speed_pitch | float | 60–240 °/s | data file | The tilt at a full push. Starting value 110. |
| frame_time | float | 0 s and up | calculated | The time since the last drawn frame, on the interface clock. |
| max_world_step | float | 0.05–0.25 s | data file | Game flow's knob. Starting value 0.10. |

**Output Range:** −54° to 54° in one frame at the extremes; −3° to 3° for the
turn at 60 frames a second and starting values.
**Example:** a full push to the right at 60 frames a second:
`1 × 180 × 0.0167 = 3.0°` a frame, half a turn in a second.

Boundaries worked: a centred stick gives 0. A frame that took 2 s counts as
0.10 s, so the view turns 18° and not 360°. At the highest sensitivity (3.0)
a full push turns 540° a second.

Why 180 and 110: a half turn in one second lets a player face a creature
behind them inside one creature tell, and is slow enough to stop on a target.
The tilt is slower because the fight is on the level and a fast tilt throws
the horizon.

### 2. Turning with a mouse

The mouse_turn formula is defined as:

`mouse_turn = look_distance × mouse_degrees`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| look_distance | float | not limited | calculated | Input and bindings' formula 4, for this axis. |
| mouse_degrees | float | 0.02–0.15 ° a unit | data file | How far one unit of mouse travel turns the view. Starting value 0.06. |

**Output Range:** not limited for the turn. The tilt is then held between
−`pitch_limit` and `pitch_limit`.
**Example:** Input and bindings' own example gives 36 units sideways:
`36 × 0.06 = 2.16°`.

Boundaries worked: no movement gives 0. A flick of 6,000 units is a full
turn and is applied whole, in the frame it arrives. Time does not enter, so
the same hand movement gives the same turn at any frame rate.

After either formula: `tilt = clamp(tilt + change, −pitch_limit, pitch_limit)`
and the turn wraps round at 360°.

### 3. How fast the party means to walk

The target_speed formula is defined as:

`target_speed = party_walk_speed × move_length × direction_factor × careful × ground_factor`,
where `direction_factor = 1 − (1 − back_factor) × max(0, −forward_part)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| party_walk_speed | float | 1.5–9.0 m/s | calculated | The stat's final value, from Heroes and party's formula 1. Its base is `walk_speed_base`, 5.0. |
| move_length | float | 0–1 | calculated | The length of `move`, from Input and bindings' formula 6. |
| forward_part | float | −1 to 1 | calculated | How much of `move`'s direction points forwards: 1 straight ahead, 0 sideways, −1 straight back. |
| back_factor | float | 0.5–1 | data file | The share of full speed when walking straight back. Starting value 0.75. |
| careful | float | `careful_factor` or 1 | calculated | `careful_factor` (0.2–0.8, data file, starting value 0.4) while `walk_slowly` is held; otherwise 1. |
| ground_factor | float | 0.2–1 | calculated | 1 on plain ground. `wade_factor` (0.6) in shallow water. `shove_factor` (0.35) while pressing through a creature. The lowest that applies. |

**Output Range:** 0 to 9.0 m/s; 0 to 5.0 with no modifiers.
**Example:** stick fully back, no modifiers: `5.0 × 1 × 0.75 = 3.75 m/s`.
Back and to the side in equal parts (`forward_part` −0.707):
`direction_factor = 1 − 0.25 × 0.707 = 0.823`, so 4.12 m/s. Forwards while
wading with `walk_slowly` held: `5.0 × 0.4 × 0.6 = 1.2 m/s`.

Boundaries worked: `move_length` 0 gives 0. With the stat at its lowest (1.5)
straight back in water while pressing through a creature and walking slowly,
the lowest factors give `1.5 × 0.75 × 0.4 × 0.35 = 0.16 m/s`: very slow, and
still not nothing. With `back_factor` 1 direction no longer matters.

Why 5.0: a court 14 m across is crossed in under three seconds, which is
quick for a body with no jump and no sprint; the look-test room was walked at
this speed. It is the number most in need of the combat room.

### 4. Starting, stopping and turning about

The speed_change formula is defined as:

`velocity_next = velocity + limit(target_velocity − velocity, rate × world_step)`,
where `rate = party_walk_speed / accel_time` while `move_length > 0`, and
`rate = party_walk_speed / stop_time` otherwise. In the air `rate` is
multiplied by `air_control`.

`limit(v, n)` is `v` shortened to length `n` if it is longer.
`target_velocity` is formula 3's speed along the direction of `move`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| velocity | vector | 0–9.0 m/s long | calculated | The body's own walking movement over the ground, before any push or mover is added. |
| accel_time | float | 0.02–0.5 s | data file | Time from standing to full speed. Starting value 0.12. |
| stop_time | float | 0.02–0.5 s | data file | Time from full speed to standing. Starting value 0.08. |
| air_control | float | 0–1 | data file | The share of the rate left in the air. Starting value 0.3. |
| world_step | float | 0–0.25 s | calculated | Game flow's formula 2. |

**Output Range:** a vector no longer than 9.0 m/s.
**Example:** from standing, stick fully forwards, at 60 steps a second:
`rate = 5.0 / 0.12 = 41.7 m/s` each second, so each step adds 0.69 m/s and
full speed is reached on the eighth step, about 0.13 s after the press.

Boundaries worked: at `world_step` 0 nothing changes. After a stalled frame
`world_step` is 0.10 s and the change is cut off at the target, never past
it. From full speed forwards to full speed backwards the change is
`5.0 + 3.75 = 8.75 m/s`, which takes 0.21 s. With `air_control` 0 the body
cannot steer in the air at all; with 1 it steers as on the ground.

### 5. Falling

The fall_speed formula is defined as:

`fall_speed_next = min(fall_speed + fall_accel × world_step, fall_speed_max)`

and the height fallen, given with the landing, is
`fall_height = highest point reached since leaving the ground − landing point`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| fall_speed | float | 0–30 m/s | calculated | Downward speed. 0 on the ground. |
| fall_accel | float | 10–40 m/s each second | data file | Starting value 22. |
| fall_speed_max | float | 15–60 m/s | data file | Starting value 30. |
| world_step | float | 0–0.25 s | calculated | Game flow's formula 2. |

**Output Range:** 0 to `fall_speed_max`.
**Example:** a drop of 3 m takes `√(2 × 3 / 22) = 0.52 s` and ends at
`22 × 0.52 = 11.5 m/s`. The fastest fall is reached after 1.36 s and 20.5 m.

Boundaries worked: on the ground `fall_speed` is 0 and stays 0. A fall of any
height never passes `fall_speed_max`. A body carried upwards by a mover and
then released keeps the mover's upward speed, so the highest point, not the
point of release, is what `fall_height` is measured from.

Why 22: real falling (9.8) feels slow and floating from eye height in a game.
At 22 a step off a 1 m ledge takes 0.3 s.

### 6. A push fading

The push_fade formula is defined as:

`push_next = push − min(push, push_start / push_decay_time × world_step)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| push | float | 0–8 m/s | calculated | What is left of the push, along its direction. |
| push_start | float | 0–8 m/s | calculated | The push as it was given, after being held to `push_speed_max` (data file, 2–15 m/s, starting value 8). |
| push_decay_time | float | 0.1–1.0 s | data file | Time for any push to fade to nothing. Starting value 0.3. |
| world_step | float | 0–0.25 s | calculated | Game flow's formula 2. |

**Output Range:** 0 to `push_speed_max`.
**Example:** a push of 6 m/s fades in 0.3 s and carries a standing party
`6 × 0.3 / 2 = 0.9 m`.

Boundaries worked: a push of 0 does nothing. A push asked for at 20 m/s is
held to 8 m/s and carries the party 1.2 m. The push never goes below 0, so it
cannot pull the party back.

### 7. The step bob and footfalls

The step_bob formula is defined as:

`step_phase_next = (step_phase + ground_speed × world_step / step_length) mod 1`
`bob = −bob_height × cos(360° × step_phase) × bob_scale`,
where `bob_scale = min(1, ground_speed / walk_speed_base)`

A footfall is announced each time `step_phase` wraps past 1.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ground_speed | float | 0–9.0 m/s | calculated | How fast the body is walking over the ground it stands on. 0 in the air. |
| step_length | float | 0.8–2.5 m | data file | Ground covered between two footfalls. Starting value 1.5. |
| bob_height | float | 0–0.08 m | data file | How far the view moves up and down from its middle. Starting value 0.03. |
| walk_speed_base | float | 5.0 m/s | data file | The stat's base (rule 5). |
| world_step | float | 0–0.25 s | calculated | Game flow's formula 2. |

**Output Range:** −0.03 to 0.03 m at the starting value.
**Example:** at 5.0 m/s a footfall comes every `1.5 / 5.0 = 0.3 s`, 3.3 a
second. At the footfall the view is 0.03 m below its middle.

Boundaries worked: standing still, `ground_speed` is 0, the phase does not
move, `bob_scale` is 0 and the view is level. Walking slowly at 2 m/s the bob
is 0.4 of its full height. With `view_bob` off, `bob` is 0 and footfalls are
still announced. In the air there are no footfalls.

### 8. The landing dip

The land_dip formula is defined as:

`land_dip = land_dip_max × clamp((landing_speed − dip_start_speed) / (fall_speed_max − dip_start_speed), 0, 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| landing_speed | float | 0–30 m/s | calculated | Formula 5's value at the landing. |
| dip_start_speed | float | 2–10 m/s | data file | Below this there is no dip. Starting value 4, the speed of a 0.36 m drop. |
| land_dip_max | float | 0–0.3 m | data file | Starting value 0.12. |
| fall_speed_max | float | 15–60 m/s | data file | Formula 5's limit. |

**Output Range:** 0 to `land_dip_max`.
**Example:** the 3 m drop above lands at 11.5 m/s:
`0.12 × (11.5 − 4) / (30 − 4) = 0.035 m`.

Boundaries worked: stairs are walked down without leaving the ground (rule 9)
and give no dip. A drop of 0.36 m or less lands below 4 m/s and gives none. The
fastest fall gives the whole 0.12 m. The knobs' ranges keep `dip_start_speed`
below `fall_speed_max`, so nothing is divided by 0. With `view_bob` off the
dip is 0.

`systems-designer` lens applied by the authoring agent: each formula was
worked at its lowest and highest inputs and at 0. No input was found that
gives a value the system cannot use. One loop was looked for and not found:
no formula's result feeds `party_walk_speed`.

## Edge Cases

[To be designed]

## Dependencies

[To be designed]

## Tuning Knobs

[To be designed]

## Visual/Audio Requirements

[To be designed]

## Game Feel

[To be designed]

## UI Requirements

[To be designed]

## Cross-References

[To be designed]

## Acceptance Criteria

[To be designed]

## Open Questions

[To be designed]
