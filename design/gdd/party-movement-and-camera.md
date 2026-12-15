# Party Movement and Camera

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands; Pillar 1: One Place, Folded
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS 2026-12-08. Neither accepted nor revised: the owner was not asked to choose (see Overview, "How the decisions in this document were made"), and both concerns were put in Open Questions. The check was run by the authoring agent against the pillars, as the design skill requires; no separate reviewer has read this document. Concerns: (1) Detailed Design, rule 14, and Edge Cases, "Creatures": a creature that bars the way cannot be pressed through, so one standing in the only way out of a dead end leaves the party unable to move past it. That strains Pillar 4's "can always reposition", and the answer is left to systems 12 and 13. (2) Detailed Design, rules 11 and 17: until system 9 sets a cost, a fall harms nobody and a return to safe ground is free. Player Fantasy promises that "free feet are not safe feet" and that "an edge has no rail"; with no cost, an edge is no danger, which also weakens Pillar 2. Pillar 1 is served here only by what the body is forbidden to break (rules 8, 10, 13 and 25); whether what is seen can be stood on is kept by the world's roads, as Player Fantasy says. Concern (1) was answered on 2026-12-12 by `design/gdd/creature-behaviour.md`, rule 25: a barring creature never comes within `bar_gap` of the party, does not chase, and may not be placed across the only way out of anywhere the party can reach. Concern (2) was answered on 2026-12-10 by `design/gdd/hits-damage-and-defence.md`, rule 23, which gives a fall and a return to safe ground a cost; that document has since had two independent reviews, both on 2026-12-12.

## Summary

Party movement and camera turns the player's hands into walking and looking.
The four heroes move as one body seen from its eyes. It walks, sidesteps,
turns and tilts at any moment; it climbs steps, falls, wades, presses through
a crowd and rides lifts; and nothing a hero or an ordinary creature does can
hold its feet still. It exists because Pillar 4 opens with it: the party "can
always reposition".

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Input and bindings, Game flow, Heroes and party`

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

**1. One body.** The party is one upright body: a cylinder of radius
`body_radius` (0.4 m) and height `body_height` (1.8 m), flat at both ends,
the same kind of body a creature has (Creature behaviour's rule 1; Hits,
damage and defence's rule 2). Until 2026-12-12 this rule gave it rounded
ends; ruling R96 made it a plain cylinder. The view sits at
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
on the ground and no landing is announced.

Whether the body stays on the ground does not depend on the speed or the
frame rate. The walk of one step is cut into pieces no longer than
`ground_probe_step` (0.1 m). After each piece the body is set down on
walkable ground (no steeper than `max_slope`) found within `step_height`
below its feet. The test is made on the body's middle line, not under the
whole of its flat foot: the body stands while its middle is over ground,
and a gap under the middle that is narrower than `body_radius` counts as
ground (Edge Cases, "Steps, slopes and edges" and "Gaps"; ruling R96).
If the only ground found there is steeper than
`max_slope`, the body is set down on it and is Sliding from that piece on,
with no landing announced. If there is no ground at all, the body is In the
air from that piece on, and leaving the ground is announced. So a sheer drop higher than
`step_height` is a fall at any speed and any frame rate, and a walkable
slope is walked down at any speed. A piece times the tangent of `max_slope`
must stay under `step_height`: at the starting values 0.1 m × tan 40°
(0.839) is 0.084 m, under 0.4 m, and at the top of `ground_probe_step`'s
safe range 0.2 m gives 0.168 m, also under it. So a walkable slope never
falls away by more than `step_height` within one piece. (Ruling R50.)

The view's height follows a step
over `step_smooth_time` (0.08 s), so stairs do not jolt the picture. The
smoothing is a straight line: the gap between the view and `eye_height`
shrinks by the same amount in each equal share of `step_smooth_time`. When
a second rise or drop comes before the first has been smoothed away, what
is left of the gap is added to the new one, and the sum shrinks to nothing
as a straight line over a fresh `step_smooth_time`. The gap is never more
than `step_height` up or down; anything over that is taken at once.
(Ruling R87.)

**10. Slopes.** Ground no steeper than `max_slope` (40°) is walked on like
flat ground. Steeper ground cannot be walked up, and a body that finds itself
on it slides down at `slide_speed` (4 m/s) until it reaches ground it
can stand on. It takes that speed at once, on the first step of the slide,
whatever speed it came with; there is no ramp. While sliding the player can still steer across the slope:
the part of `move` across the slope is used at `air_control` of formula 3's
speed, and the parts up and down the slope are dropped, so a slide is never
climbed. `slide_speed` is measured along the slope.

**11. Falling.** A body with no ground under it falls, faster each moment by
`fall_accel` (22 m/s each second) up to `fall_speed_max` (30 m/s)
(formula 5). In the air the player can still steer, at `air_control` (0.3)
of the usual rate. Any edge can be walked off; there is no unseen rail.

When the body lands, this system announces the landing with the height
fallen and the speed. Touching a creature's top is not a landing (rule 14). What a fall does to the heroes is Hits, damage and
defence's rule (its rule 23, written 2026-12-10 and made exponential on
2026-12-12 by the owner's ruling): a fall past `safe_fall` (3.0 m) costs
each Standing hero a share of their health limit.

**12. Walls.** A body that walks into a wall at an angle slides along it. It
never sticks to a wall, a corner or a doorframe. The body's movement in one
step is swept from where it was to where it is going, so it cannot pass
through anything however long the step.

**13. Water.** Water no deeper than `wade_depth` (0.5 m) is ground: the body
walks through it at `wade_factor` (0.6) of its speed. Deeper water is closed.
Its edge is a wall, and the world must make that edge plain to the eye. The
edge stops the party and creatures, walking, pushed or lunging; shots and
sight pass over the water. A fall onto deep water from above is no landing
and does no fall harm: rule 17 returns the party to safe ground.

**14. Creatures do not hold the party.** An ordinary creature is solid to the
body at first. If the player keeps walking into it for `shove_delay`
(0.25 s), the body presses through it at `shove_factor` (0.35) of its speed
for as long as they overlap. So a ring of creatures slows the party and
costs it blows, and never traps it.

A creature whose data marks it as **barring the way** is a wall and cannot be
pressed through. The art bible already describes such creatures: "Above
eye-line and wider than the road" (the road's width is Creature roster and
threat reading's `bar_road_width`, its rule 20). A barring creature is
placed only where the clear way, the open width between the walls, banks
or drops at its body, is at least its body's width and less than its body's
width plus `bar_way_slack` (0.6 m), which Creature roster and threat reading sets
and which is under the party's own width of 0.8 m (twice `body_radius`)
(Creature roster and threat reading, rule 20; ruling R45). So the party
cannot pass beside it on either side. (`bar_way_slack` is not Creature
behaviour's `bar_gap`, 0.1 m, the distance a barring creature keeps from
the party, which Edge Cases, "Creatures", cites.) Which creatures are marked is Creature
roster and threat reading's choice.

The top of any creature is not ground, and touching it is not a landing. A
body that comes down on a creature slides off toward the place where it
last stood on ground, at `slide_speed`, and the fall goes on until it
reaches ground. That place is the last point at which rule 9 found ground
under the body (or the mover it last stood on, rule 16); the slide is
horizontal, from the body's middle toward that point. If the body's middle
is straight above that point, it slides away from the creature's centre.
While it slides off, the body stays In the air: its fall is not ended and
its height is still measured from where the fall began (formula 5). One
landing is announced, where it reaches ground, with the whole height from
where the fall began. So a creature never softens a fall, and a barring
creature cannot be passed by dropping onto it: the body comes down on the
side it came from. If there is no room for the body on that side (its swept
move, rule 12, is stopped while some of the creature is still under it), it
is returned to safe ground at once with the cause `stuck` (rule 17). The
creature does not move to make room and takes nothing from it. That return
costs nothing, as every `stuck` return does (Hits, damage and defence,
rule 23), and the fall is not charged. This is meant: the party is put
back where it came from and gains no ground. (Rulings R71 and R78.)

**15. Pushes.** Another system may push the party: a speed and a direction,
no more than `push_speed_max` (8 m/s). The push is added to the party's own
walking and fades to nothing at a steady rate over `push_decay_time` (0.3 s)
(formula 6). The player keeps control throughout. A new push replaces what is
left of the last one only if it is at least as fast as what is left;
otherwise it is ignored. So a steady wind never cancels a blast. A push is
the only way a blow, a blast or a wind moves the party.

**16. Riding.** A body standing on a mover is carried by it exactly: across,
up, down, and round with it if it turns, the view turning by the same angle.
The party can walk about on a mover as on still ground.

- A body that walks or is carried off a mover into the air keeps the
  mover's speed while it is In the air. The carried speed ends at the first
  touch of ground, still or moving. A body that steps from a mover straight
  onto still ground keeps only its own walking speed.
- A mover never crushes the body. A mover that would press the body into
  something solid pushes it aside where there is room. Where there is none,
  this system tells the mover's owner that it is **blocked by the party**,
  and that owner must stop or turn the mover back. Shortcuts and mechanisms
  owns that duty. A mover moving up or down onto the body is blocked, and
  its owner puts it back; a push aside is tried only along the mover's own
  flat movement. A blocked mover may stop up to one frame's travel short of
  the body.
- A mover is expected to move no faster than `platform_speed_max` (6 m/s).
  The body stays on a faster one, and it is reported as a fault in the
  mover's data.

**17. Safe ground.** **Safe ground** is one remembered point with a facing.
It is kept like this, on each step of the world clock:

- The body counts how long it has been On ground (the state, not On a
  mover, In the air or Sliding) without a break. Any other state, and a
  place the area marks as one the party cannot stand, set the count to 0.
  Such a place is ground painted with a kind that says the party cannot
  stand there, deep water being one (ADR-0010 Decision 7; ADR-0001
  Decision 14).
- While the count is at least `safe_ground_time` (1.0 s), safe ground
  becomes the point where the body's feet were `safe_ground_time` earlier,
  with the facing it had then. That point lies on the same unbroken stretch
  of ground, so it is always still ground the body stood on.
- Otherwise safe ground does not change. Being placed (rule 18) sets the
  count to 0, and sets safe ground to the placed point, except a placing
  from a load, which restores the saved safe ground (ruling R51).
- A crossing between areas, whether it places the party or lets it walk
  through (Open Questions), sets the count to 0 and sets safe ground to the
  point where the party arrives in the new area, with its facing there. This
  stands until 3 World structure and area loading says otherwise.

So safe ground trails one second's walk behind a party on still ground, and
stays where it was while the party is anywhere else.

The party is returned to safe ground, facing as it faced there, for one of
three causes. The list is closed; each return is announced with its cause's
name:

| Cause | When |
|---|---|
| `fell_out` | On the first step the body's feet are below the lowest point the area allows. That point is worked out when the place is built, not marked by hand: the place's lowest solid point less a margin, 5 m to start (ADR-0001, `fall_out_height`). |
| `cannot_stand` | On the first step the body's feet are below the surface of deep water with its middle over it, or the body stands in a place the area marks as one it cannot stand. |
| `stuck` | The body has been inside something solid for `stuck_return_time` (2.0 s) on the world clock; or, at once, a body sliding off a creature's top has no room on the side toward where it last stood on ground (rule 14; ruling R71). |

A fall that ends in a return, out of the area or into deep water, announces
no landing; the return is the event. What a
return costs, if anything, belongs to the system that owns that harm (Hits,
damage and defence, rule 23, charges by cause and charges nothing for
`stuck`). This rule is a net under the world's mistakes, not a way to
travel.

The return happens on the step the cause is met: on that step the body is
placed on safe ground and the return is announced with its cause. The
picture is dark (the region's far-haze colour) on that frame and clears
over `return_fade` (0.15 s) at the new place. The party can move while it
clears. There is no fade before the move, so there is no time in which the
body is neither here nor there. (Ruling R53.)

**18. Placing the party.** Another system may place the party at a point
with a facing: on arriving in an area, on loading, after defeat. The body
then stands still, any push is gone, and the count of rule 17 is set to 0.
A placing from a load sets safe ground to the saved safe ground (rule 23).
Every other placing sets safe ground to the placed point (ruling R51). If
the point is not free, the nearest free ground within `place_search` (2 m) is
used. If there is none the request is refused and reported.

**19. The view.** The picture's height spans `view_fov` (60°). Three things
move the view apart from the player's hand, and all three are small:

- **Step bob**: the view dips by `bob_height` (0.03 m) with each footfall
  (formula 7).
- **Landing dip**: on landing from a real fall the view dips by up to
  `land_dip_max` (0.12 m) and returns over `land_dip_time` (0.2 s)
  (formula 8). It goes down in a straight line over the first quarter of
  `land_dip_time` and back up in a straight line over the rest.
- **Step smoothing** (rule 9).

Two options belong to the player: `view_fov` between 50° and 75°, and
`view_bob` on or off, which also governs the landing dip. This system never
shakes the view. A shake to mark a blow would be Combat presentation and
feedback's, with its own option. (It is: 31's rule 32, a kick of at most
3° laid on top of the view, under `view_kick`. It turns neither the body
nor the aim.)

**20. Borrowing the view.** During a staged mode another system may take the
view: move it and turn it away from the body's eyes. It must give it back.
When the staged mode ends the view returns to the eyes, facing as it faced
before, over `view_return_time` (0.3 s), eased at both ends: the share of
the way covered at time `t` is `3s² − 2s³`, where `s = t / view_return_time`.
If the borrower forgets, the return happens anyway. The party does not walk,
fall or ride while the view is away: every mode that borrows the view is
Staged (Game flow, rules 4 and 11), the party is never one of its
performers, and so the body is Held (rule 2). One system borrows the view at
a time.

**21. The view line.** This system offers every other system one line: from
the view, straight ahead through the middle of the picture. Interaction uses
it to find what the party points at; Hero actions uses it to aim. How far
either reaches is theirs. While the view is lent or returning (rule 20), the
view line is the line from the eyes along the party's facing and tilt, not
the middle of the picture, which is then elsewhere (ruling R99).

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

**24. The same at any frame rate.** This system takes one step in each drawn
frame, of the length Game flow's formula 2 gives (`world_step`); there is no
separate fixed step and nothing is drawn between steps. The same `move` held
for the same time on the world clock covers the same ground, and the same
stick `look` held for the same time on the interface clock turns the same
angle (rule 3), at 30, 60 and 144 drawn frames a second, within AC-26's
limits.

**25. What the body asks of the world.** These follow from rule 1 and bind
everyone who builds a place:

| The world must | Number |
|---|---|
| Make every passage the party is meant to use at least this wide and high | 1.0 m and 2.0 m |
| Keep every stair riser and kerb the party is meant to climb at or under | `step_height`, 0.4 m |
| Keep every walked slope at or under | `max_slope`, 40° |
| Make every platform the party rides at least this wide (two body widths) | 1.6 m |
| Make every gap the party must not cross at least this wide, or its far side more than `step_height` higher than the near side | 3.5 m; 4.5 m where a mover's edge is the near side (Edge Cases, "Gaps") |
| Put every arrival point on still ground with room for the body | Rule 18 |
| Mark deep water and the lowest point of each area | In the area's data: deep water, and any place the party cannot stand, is ground painted with a kind that says so; the lowest point is worked out when the place is built (rule 17) |
| Name the kind of ground underfoot (stone, earth, wood, water and so on) | In the area's data, for footfalls |

*Amendment 2026-12-15 (place pipeline story 024, lead rulings 9 and 10):*
terrain rock is a wall on purpose. Built ground that the party cannot climb
(steeper than `max_slope`) is painted `rock`, and the party slides off it
(Sliding). The slope and gap lines of AC-27 do not list a `rock` face, a gap
whose two edges are both `rock`, or a gap whose first face below is `rock`
too steep to walk. Every other surface, whether built from kit pieces or
anything else, keeps every line.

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
| On ground | In the air | After a piece of the step's walk (no longer than `ground_probe_step`, rule 9), no ground at all lies within `step_height` below the body's feet. Ground found there that is steeper than `max_slope` makes the body Sliding instead (rule 9). The test does not depend on the speed or the length of the step |
| On ground | On a mover | The ground underfoot is a mover |
| On ground | Sliding | The ground underfoot is steeper than `max_slope` |
| On a mover | On ground | The body steps onto still ground |
| On a mover | In the air | The body leaves the mover with nothing underfoot. It keeps the mover's speed until it next touches ground (rule 16). |
| In the air | On ground, On a mover | It lands. The landing is announced. |
| In the air | Sliding | It lands on ground steeper than `max_slope`. Touching a creature's top is not a landing: the body stays In the air and slides off it (rule 14) |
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
| 9 Hits, damage and defence | A push, when a blow should move the party | The landing announcement: height and speed. The return to safe ground, with its cause (rule 17). | System 9 owns whether a fall or a blow harms. This system only moves the body. |
| 10 Conditions | Nothing directly | Nothing | A condition slows the party by a modifier on `party_walk_speed`, through Heroes and party. Its document (2026-12-12) gives every such modifier a stack key, so two hobbled heroes slow the party no more than one, and bars no walking, turning or looking (`design/gdd/conditions.md`, rule 13). |
| 12 Creature behaviour | Where each creature's body is. Notice when a barring creature is blocked by the party. | Where the party is, how fast and which way it moves, and its facing | System 12 owns how creatures move and what they notice. The numbers of rule 4 are its yardstick. A creature's moves are tested for ground the same way as rule 9, in pieces no longer than `ground_probe_step` (its rule 37; ruling R67). |
| 13 Creature roster and threat reading | Which creatures are marked as barring the way | Nothing | System 13 owns the mark. |
| 14 Shortcuts and mechanisms | Each mover's movement | "Blocked by the party" (rule 16) | System 14 owns the mover as a machine and must stop or turn back a blocked one. This system owns riding. |
| 5 Interaction, 8 Hero actions | Nothing | The view line (rule 21) | Each owns how far it reaches and what it does with what it finds. |
| 3 World structure and area loading | Arrival points; the lowest point of each area (worked out when the place is built); deep water and places the party cannot stand (kinds of ground); the kind of ground | Requests to be placed are theirs to make | System 3 owns areas. This system owns the body inside them. |
| 15 Rest shrines, defeat and return; 27 Save and load | Requests to place the party | What is saved (rule 23) | Each owns when the party is placed. |
| 36 Sound playback and mix | Nothing | The view, as the listener. Footfalls and landings, which this system asks to be heard. | Sound owns how they are mixed. This system owns the list of its own sounds. |
| 39 Staged entrances | A borrowed view (rule 20) | Where the eyes are, to return to | System 39 owns what the view does while borrowed. |
| 28 Settings | The stored values of `view_fov` and `view_bob` | The two options and their defaults | Settings owns storage. |
| 4 Period rendering | Nothing | The view and its `view_fov` | Period rendering owns how the picture is drawn from it. |
| 31 Combat presentation and feedback | Nothing from this document | The body's state and announcements; the view, and a source's bearing from it | Any shake of the view is system 31's, added on top of the view: its rule 32, the view kick. The party has no body and no shadow in the picture (its rule 5). |
| 46 Set-piece stealth | Nothing | The party's speed, which `walk_slowly` lowers | Whether slow steps are quieter is system 12's and 46's choice. |

## Formulas

The starting values are first settings. None has been tried in a running
game. Speeds are in metres a second, angles in degrees. Walking speeds
(formulas 3, 4 and 7) are measured along the ground underfoot, so a slope
neither speeds nor slows the party; `slide_speed` is along the slope; a fall
speed is straight down.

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
| max_world_step | float | 0.05–0.20 s | data file | Game flow's knob. Starting value 0.10. |

**Output Range:** −216° to 216° in one frame at the ends of every range
(3.0 × 360 × 0.20); −54° to 54° in one frame at the highest sensitivity with
the other starting values; −3° to 3° for the turn at 60 frames a second and
starting values. Raising `turn_speed_yaw` and `max_world_step` together
weakens the guard against a stalled frame (Tuning Knobs, "Knobs that work
on each other").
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

`target_speed = max(party_walk_speed × direction_factor × careful × ground_factor, speed_floor) × move_length`,
where `direction_factor = 1 − (1 − back_factor) × max(0, −forward_part)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| party_walk_speed | float | 1.5–9.0 m/s | calculated | The stat's final value, from Heroes and party's formula 1. Its base is `walk_speed_base`, 5.0. |
| move_length | float | 0–1 | calculated | The length of `move`, from Input and bindings' formula 6. |
| forward_part | float | −1 to 1 | calculated | How much of `move`'s direction points forwards: 1 straight ahead, 0 sideways, −1 straight back. |
| back_factor | float | 0.5–1 | data file | The share of full speed when walking straight back. Starting value 0.75. |
| careful | float | `careful_factor` or 1 | calculated | `careful_factor` (0.2–0.8, data file, starting value 0.4) while `walk_slowly` is held; otherwise 1. |
| speed_floor | float | 0.1–0.6 m/s | data file | The slowest a stick held fully over ever moves the party, whatever the factors. Starting value 0.3. Ruling R87. |
| ground_factor | float | 0.2–1 | calculated | 1 on plain ground. `wade_factor` (0.6) in shallow water. `shove_factor` (0.35) while pressing through a creature. The lowest that applies. |

**Output Range:** 0 to 9.0 m/s; 0 to 5.0 with no modifiers. With `move`
held fully over it is never below `speed_floor`; a stick held part way
still scales the floor down.
**Example:** stick fully back, no modifiers: `5.0 × 1 × 0.75 = 3.75 m/s`.
Back and to the side in equal parts (`forward_part` −0.707):
`direction_factor = 1 − 0.25 × 0.707 = 0.823`, so 4.12 m/s. Forwards while
wading with `walk_slowly` held: `5.0 × 0.4 × 0.6 = 1.2 m/s`.

Boundaries worked: `move_length` 0 gives 0. With the stat at its lowest (1.5)
straight back in water while pressing through a creature and walking slowly,
the starting factors give `1.5 × 0.75 × 0.4 × 0.35 = 0.16 m/s`, which the
floor lifts to 0.3 m/s. At the lowest ends of the ranges (stat 1.5,
`back_factor` 0.5, `careful_factor` 0.2, `ground_factor` 0.2) the product is
`1.5 × 0.5 × 0.2 × 0.2 = 0.03 m/s`, a stop in all but name; the floor lifts
it to 0.3 m/s with the stick fully over, and to 0.15 m/s with the stick half
over (`move_length` 0.5). So rule 5's "nothing stops the feet" holds for
the product too, not only for the stat. With `back_factor` 1 direction no
longer matters.

Why 5.0: a court 14 m across is crossed in under three seconds, which is
quick for a body with no jump and no sprint. The look-test room's walk mode
uses 3.5 m/s; nobody has judged either speed with their hands. It is the
number most in need of the combat room.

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
| world_step | float | 0–0.20 s | calculated | Game flow's formula 2. |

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
| world_step | float | 0–0.20 s | calculated | Game flow's formula 2. |

**Output Range:** 0 to `fall_speed_max`.
**Example:** a drop of 3 m takes `√(2 × 3 / 22) = 0.52 s` and ends at
`22 × 0.52 = 11.5 m/s`. The fastest fall is reached after 1.36 s and 20.5 m.

Boundaries worked: on the ground `fall_speed` is 0 and stays 0. A fall of any
height never passes `fall_speed_max`. A body carried upwards by a mover and
then released keeps the mover's upward speed, so the highest point, not the
point of release, is what `fall_height` is measured from. A creature's top
is not a landing point (rule 14): a body that comes down on one and slides
off is measured to the ground it reaches. 10.5 m above the floor onto a
creature 3.2 m tall gives `fall_height` = 10.5 − 0 = 10.5 m, not 7.3 m.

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
| world_step | float | 0–0.20 s | calculated | Game flow's formula 2. |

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

A footfall is announced each time `step_phase` wraps past 1. `step_phase` is
set to 0.5 when the body starts walking from standing and when it lands, so
the first footfall comes after half a `step_length`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ground_speed | float | 0–9.0 m/s | calculated | How fast the body is walking over the ground it stands on, counted in plan over a stair: a riser is not ground walked, so a flight's footfalls per metre are flat ground's (a slope is walked along its face). 0 in the air. |
| step_length | float | 0.8–2.5 m | data file | Ground covered between two footfalls. Starting value 1.5. |
| bob_height | float | 0–0.08 m | data file | How far the view moves up and down from its middle. Starting value 0.03. |
| walk_speed_base | float | 5.0 m/s | data file | The stat's base (rule 5). |
| world_step | float | 0–0.20 s | calculated | Game flow's formula 2. |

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

Each case names its condition and its exact outcome.

**Looking**

- **If the tilt is at `pitch_limit` and the player keeps pushing**: the tilt
  stays at the limit. The extra is dropped, not stored, so pulling back
  answers in the same frame.
- **If a stick rate and a mouse distance both arrive in one frame**: both are
  applied, the distance first.
- **If a drawn frame took longer than `max_world_step`**: a stick's turn is
  worked as if the frame took `max_world_step` (formula 1). A mouse's turn is
  applied whole.
- **If the world is slowed or held and `look` still fires**: it turns the view
  at its usual rate. Under a held world `look` does not fire, because the
  Exploring context is not live.

**Walking**

- **If `move` has no length**: the target speed is 0 and the body stands
  within `stop_time`.
- **If `move` arrives longer than 1**: it is treated as 1.
- **If `party_walk_speed` changes while the party walks**: the new value is
  used from the next step of the world clock. The body eases to its new speed
  at formula 4's rate. Its speed never jumps.
- **If modifiers would take `party_walk_speed` below 1.5 or above 9.0**:
  Heroes and party holds the final value at the stat's lowest or highest
  value. This system does not limit it a second time.
- **If two ground factors apply at once** (wading while pressing through a
  creature): the lower one applies. They are not multiplied.
- **If `walk_slowly` is held with a half-pushed stick**: both apply.
  `5.0 × 0.5 × 0.4 = 1.0 m/s`.
- **If the level in force leaves Running while `move` is held** (Staged or
  Stopped; Exploring is the only Running mode, so the Exploring context ends
  at the same moment): the body is Held exactly as it was, speed and all
  (rule 2). It does not walk, fall or ride. When the world runs again it goes
  on from that speed towards whatever `move` then reads, at formula 4's rate:
  if `move` was let go during the hold, it stands within `stop_time`.
- **If the context returns with `move` still held**: the body walks as soon as
  Input and bindings delivers `move` again. This system adds no delay.

**Steps, slopes and edges**

- **If a rise is `step_height` or less but the body has no room on top**: it
  is a wall.
- **If a rise of `step_height` or less leads onto ground steeper than
  `max_slope`**: it is a wall. The body does not step up only to slide back.
- **If the ground is exactly at `max_slope`, or a rise exactly `step_height`**:
  it is walked.
- **If stairs are run down at any speed**: the body stays on the ground while
  each drop under it is `step_height` or less (rule 9). No fall and no landing
  are announced.
- **If a sheer ledge higher than `step_height` is walked off at any speed or
  frame rate**: it is a fall. The walk is tested in pieces of no more than
  `ground_probe_step`, so a fast or long step cannot carry the body over the
  drop (rule 9).
- **If the body stands at an edge with part of its width over nothing**: it
  stands while its middle is over ground. Once its middle is past the edge it
  has left the ground: it is carried outward, away from where it last stood,
  at `slide_speed`, until its foot is clear of the lip (at most `body_radius`,
  so within 0.1 s), and then falls. Its height counts from where the fall
  began. A body standing still never creeps off an edge.
- **If the body slides into a place it can stand in but cannot walk out of**:
  this system cannot know. It is a fault in the world. The area's data may
  mark such a hollow as a place the party cannot stand, and then rule 17
  returns the party to safe ground.

**Gaps**

- **If a gap is narrower than `body_radius` (0.4 m)**: the body walks over it
  as ground.
- **If the body walks off an edge and touches the far side of a gap**: it
  steps onto the far side if that side is no more than `step_height` above
  the body's feet at the moment of touching, and has room. Otherwise the far
  side is a wall and the body falls into the gap. In numbers: the feet drop
  0.4 m in 0.19 s. At 5.0 m/s the body's middle travels 0.95 m in that time
  and its leading side is `body_radius` ahead of its middle, so it crosses a
  level gap of up to about 1.35 m. At the stat's highest value with a full
  push behind it, about 3.2 m. This is why rule 25 asks for 3.5 m.
- **If the near side of the gap is a mover's edge**: the body keeps the
  mover's speed in the air (rule 16), up to `platform_speed_max`, 6 m/s.
  At 9.0 m/s on a 6 m/s platform going the same way, with a full push,
  `15 × 0.19 + 1.04 + 0.4 = 4.3 m`. This is why rule 25 asks for 4.5 m
  beside a mover.

**Falling**

- **If the body walks off an edge**: it keeps the speed it had along the
  ground and steers at `air_control`.
- **If the body lands on ground too steep to stand on**: the
  landing is announced once, at first touch, with the height fallen to that
  point. It then slides. Reaching flat ground at the end of the slide is not a
  second landing.
- **If the body comes down on a creature**: that is not a landing, and
  nothing is announced there. The body slides off toward the place where it
  last stood on ground and falls on (rule 14). One landing is announced,
  where it reaches ground, with the whole height from where the fall began:
  a drop of 10.5 m onto a creature 3.2 m tall is announced as 10.5 m, not
  7.3 m. If there is no room on that side, it is returned to safe ground
  with the cause `stuck`, and no landing is announced; the return is the
  event. (Ruling R71.)
- **If the body lands on a mover**: the landing speed is measured against the
  mover, not against the world.
- **If the body falls below the area's lowest point**: it is returned to safe
  ground with the cause `fell_out`. No landing is announced; the return is
  the event.
- **If the world is held during a fall** (Staged or Stopped): the fall is
  held with it and goes on from the same place at the same speed.
- **If the game is saved while the body is not on still ground** (in the air,
  sliding, on a mover): what is saved for its place is its safe ground. A
  loaded party never resumes a fall with its height forgotten. Whether a save
  is allowed at such a moment at all is Save and load's choice.

**Safe ground**

- **If safe ground is no longer free when the party must return** (a gate has
  closed across it): the nearest free still ground within `place_search` is
  used. If there is none, the party goes to the point where it was last
  placed (rule 18).
- **If the party has stood only on movers since it was placed**: safe ground
  is still the point where it was placed, or, if that placing was a load,
  the saved safe ground (rule 18). A mover is never safe ground.
- **If the body is inside something solid while the world is held**: the
  `stuck_return_time` count runs on the world clock and waits with it.
- **If the party returns to safe ground during a fight**: creatures are not
  moved or reset by this system. The party reappears one second's walk
  behind where it left still ground, or nearer; further only if it had not
  stood a whole `safe_ground_time` on that ground (rule 17).

**Water**

- **If water is exactly `wade_depth` deep**: it is waded.
- **If the body falls or is carried into deep water**: on the first step its
  feet are below the surface with its middle over deep water, it is returned
  to safe ground with the cause `cannot_stand`. A fall into deep water
  announces no landing.
- **If water rises past `wade_depth` around a standing party**: the same. If
  safe ground is now under deep water too, the rule above for safe ground
  that is not free applies.
- **If a push would carry the body across the edge of deep water**: the edge
  is a wall for a push as it is for walking. The body slides along it.

**Creatures**

- **If the player stops walking into a creature before `shove_delay` has
  passed**: the count starts again from nothing at the next touch.
- **If the body overlaps two creatures at once**: `shove_factor` applies once.
- **If the player stands still while overlapping a creature**: the body is
  eased out of it by the shortest way that keeps it on ground it can stand
  on, at `shove_factor` of the walking speed. It is never eased over an edge.
- **If a creature appears on top of the party or lands on it**: the body may
  walk out at once, at `shove_factor`, with no `shove_delay`.
- **If a creature dies or leaves while the body presses through it**: the
  factor ends on that step.
- **If a barring creature moves so that it would press the body into
  something solid**: the creature is blocked by the party, as a mover is
  (rule 16), and Creature behaviour must stop it or turn it.
- **If a barring creature stands in the only way out of a dead end**: this
  system does nothing. The party is cornered, not stuck. Creature behaviour
  rule 25 keeps this from happening: a barring creature never comes within
  `bar_gap` of the party and may not be placed across the only way out of
  anywhere the party can reach. The check of placement will be carried by
  Creature population (47): Creature behaviour withdrew its AC-41 at
  revision and moved the check there.

**Pushes**

- **If two pushes arrive in the same step of the world clock**: they are
  taken in the order they arrive, by rule 15. The later replaces what is
  left of the earlier only if it is at least as fast, so if they are equal
  the later is kept, and if it is slower it is ignored (ruling R52).
- **If a push arrives slower than what is left of the current one**: it is
  ignored (rule 15). A steady wind does not cancel a blast.
- **If a push has an upward or downward part**: only its level part is used.
  A push never lifts the party; that would be a jump by another name.
- **If a push has no speed, or less than none**: it is ignored.
- **If a push carries the body into a wall**: the body slides along the wall,
  as when walking (rule 12).
- **If a push carries the body off an edge**: it falls. The push goes on
  fading in the air.
- **If a push arrives while the party is on a mover**: it is added to the
  party's movement on the mover.

**Movers**

- **If the body stands partly on a mover and partly on still ground**: it is
  carried if its middle is over the mover.
- **If a mover goes down under the party**: the body stays on it. No fall and
  no landing are announced, at any speed up to `platform_speed_max`.
- **If two movers close on the body from both sides**: both are blocked by the
  party.
- **If the mover under the party is taken out of the world**: the body is in
  the air and keeps the mover's last speed.
- **If another system asks to place the party on a mover**: the request is
  refused and reported as a fault in the data (rule 25).

**The view**

- **If `view_bob` is off**: the step bob and the landing dip are 0. Step
  smoothing stays: it prevents a jolt and adds no sway.
- **If `view_fov` is changed while playing**: the picture uses the new value
  from the next drawn frame.
- **If the body is pressed into a corner or under a low roof**: the view is
  never closer to a wall than `body_radius` (0.4 m), nor closer to a roof than
  0.17 m (`body_height` less `eye_height` less the bob). Period rendering must
  draw anything further than 0.1 m in front of the view, so no wall is ever
  cut open.
- **If a second system asks to borrow the view while it is borrowed**: it is
  refused and told who holds it.
- **If the player moves `look` while the view is returning**: the hand wins at
  once. The view's place finishes its way back; the rest of the turn back to
  the old facing is dropped.
- **If the view is borrowed while the body is falling or on a mover**: the
  mode that borrows it is Staged, so the body is Held where it is, speed and
  all (rule 2), and does not fall or ride while the view is away. The view
  returns to the eyes where they were held; when the world runs again the
  body goes on falling or riding from there. If a mover the party stands on
  is one of the staged mode's performers, it is not allowed to carry the
  Held body: a mover that would move it is blocked by the party (rule 16).

Degenerate play looked for. **Leaping into a pit to travel**: the return goes
back to where the party just stood, so it gains nothing. **Saving in the air
to shorten a fall**: closed by the saving rule above. **Using a blast to
cross a gap**: bounded by `push_speed_max` and covered by the 3.5 m rule.
**Backing away for ever from a slow creature**: allowed; it is the meaning of
rule 4, and Creature behaviour sets creature speeds against it. **Pressing
through every crowd without cost**: pressing through is slow (0.35 of the
speed) and happens within reach of every creature in the crowd; what that
costs is theirs to make real.

`systems-designer` lens applied by the authoring agent to rules 1 to 25 and
formulas 1 to 8. Cases checked against the dependencies' limits: the stat's
lowest and highest values (Heroes and party), `max_world_step` (Game flow),
and the length of `move` (Input and bindings). The one case that could not be
closed here, a barring creature in the only way out, was closed by Creature
behaviour, rule 25.

## Dependencies

"Hard" means the system cannot work without the other. "Soft" means it works
without, but is better with.

The index lists these (row 2): 1, 6 and 7, 3 World structure and area
loading, and 26 World state and object identity and 36 Sound playback and
mix as soft. The rows for 1 and 6 are here; 7, 3, 26 and 36 are in the third
table below, where this design first added them:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 1 Input and bindings | This depends on it | Hard. Reads `move`, `look` and the new `walk_slowly`, and needs the Exploring context. Input and bindings' document names this system as the reader of `move` and `look`. |
| 6 Game flow | This depends on it | Hard. The body moves on the world clock; a stick's turn uses the interface clock and `max_world_step`; the Held state follows the level in force. Game flow's document lists this system: "Hard. Moves on the world clock." |

The index lists six systems that depend on this one:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 5 Interaction | It depends on this | Hard. Uses the view line to find what the party points at. |
| 8 Hero actions | It depends on this | Hard. Aims along the view line. May slow the party only by a modifier on `party_walk_speed`. Its document (2026-12-12): aim is read at the release, a shot starts at the view's own point, and an act whose `feet` is below 1.0 slows the feet from its press to its release, by one modifier with the stack key `act_feet`. Of the first party's acts the two of the bow do, by a quarter: `loose` and `hamstring`, `feet` 0.75 (ruling R92) (`design/gdd/hero-actions.md`, rules 14, 19 and 31). |
| 12 Creature behaviour | It depends on this | Hard. Reads where the party is, how it moves and how it faces. Designs creature speeds against rule 4. Must stop a barring creature that is blocked by the party. Tests every move of a creature's body for ground the same way as rule 9, in pieces no longer than `ground_probe_step` (its rule 37; ruling R67). |
| 14 Shortcuts and mechanisms | It depends on this | Hard. Its lifts and gates are movers. Must stop or turn back a mover that is blocked by the party. |
| 41 Onboarding | It depends on this | Soft. Teaches walking, looking and `walk_slowly`. |
| 46 Set-piece stealth | It depends on this | Soft. Reads the party's speed. |

More relations came out of this design. The index lists these: row 2 lists
7, 36, 3 and 26, and rows 9, 10, 13, 31 and 39 list this system. The
relations of 4, 15, 27, 28 and 42, which are not yet written, are not in
their rows; they are left to the next mapping pass:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 7 Heroes and party | This depends on it | Hard. `party_walk_speed` is a stat in its catalogue and its final value comes from that document's formula 1. Heroes and party's document already expects this: "Adds the party's walking-speed stat at start-up". |
| 36 Sound playback and mix | It depends on this; this depends on it | Hard for sound: its listener is this system's view. Soft for this system: footfalls and landings are silent without it. The sound document names both halves. |
| 3 World structure and area loading | This depends on it | Hard. Supplies arrival points, each area's lowest point (worked out when the place is built), deep water and the kind of ground (a kind marks where the party cannot stand; rule 17). Must keep rule 25. |
| 9 Hits, damage and defence | It depends on this | Hard, by its own document (amended 2026-12-10; this line said "Soft"). A strike touches this system's body, the way the body faces aims the party's own blows, and its pushes go through rule 15. It hears the landing and the return to safe ground and sets what they cost (its rule 23). This system still works without it: nothing then harms the party. |
| 10 Conditions | It depends on this | Soft. Slows or speeds the party by a modifier, through Heroes and party; leans on `walk_speed_min` as the floor under every slowing condition (`design/gdd/conditions.md`, rule 13). |
| 13 Creature roster and threat reading | It depends on this | Hard for its read: it reads the view line (rule 21). It also marks which creatures bar the way, and sets the road's width a barring creature may stand across (`bar_road_width`, its rule 20). Written: `design/gdd/creature-roster-and-threat-reading.md`. |
| 4 Period rendering | It depends on this | Hard. Draws the picture from the view and `view_fov`. Must draw from 0.1 m in front of the view. |
| 15 Rest shrines, defeat and return | It depends on this | Hard. Places the party. |
| 27 Save and load | It depends on this | Hard. Saves rule 23's values and places the party on loading. |
| 26 World state and object identity | This depends on it | Soft. Rule 23's values are permanent in its terms. |
| 28 Settings | It depends on this | Soft. Stores `view_fov` and `view_bob`. |
| 31 Combat presentation and feedback | It depends on this | Soft. Reads the body's state and announcements. Owns any shake of the view. |
| 39 Staged entrances | It depends on this | Hard. Borrows the view. |
| 42 Accessibility options | It depends on this | Soft. May add comfort options on top of `view_bob` and `view_fov`. |
| 30 HUD | It depends on this | Soft. The HUD reads whether the view is at the eyes (rule 20); while it is lent or returning its aim mark does not stand (ruling R99). Otherwise the aim mark stands at the middle of the picture, where rule 21's view line passes (`design/gdd/hud.md`, rule 32 and its interactions table). |

What must be written into other documents for these to hold both ways:

- `design/gdd/input-and-bindings.md`: the `walk_slowly` action. Done with this
  document.
- `design/gdd/heroes-and-party.md`: its line for this system says "It would
  depend on this". It now does. Changed with this document.
- `design/gdd/sound-playback-and-mix.md`: its three lines for this system say
  "not yet written". Changed with this document.
- `design/gdd/systems-index.md`: row 2 gains 7 Heroes and party as a
  dependency. Done; row 2 now also lists 3, 26 and 36. The other new
  relations are listed here for the systems that are not designed yet; each
  must name this system when it is written.

## Tuning Knobs

All of these live in data. "Player" means the value is also an option the
player can change; "Design" means only the team changes it. None has been
tried in a running game.

**The body**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `body_radius` (Design) | 0.4 m | 0.3–0.5 | The party fits through less; rule 25's widths must grow with it | Squeezes through gaps the world did not mean; the view comes closer to walls |
| `body_height` (Design) | 1.8 m | 1.8–2.0 | Low roofs close | The view comes closer to roofs |
| `eye_height` (Design) | 1.6 m | 1.4–1.65 | Creatures look smaller; must stay at least 0.15 under `body_height` | The world looms; a low wall hides more |
| `step_height` (Design) | 0.4 m | 0.25–0.5 | Rubble and kerbs stop being obstacles; more gaps are crossed (Edge Cases, "Gaps") | Ordinary stairs become walls. Changing it re-opens rule 25 for every built place. |
| `max_slope` (Design) | 40° | 30–50 | Hillsides become roads; the world's fences leak | Ramps that look walkable are not |
| `slide_speed` (Design) | 4 m/s | 2–8 | A slide is a fall | The body creeps down slopes, and off a creature's top (rule 14) |
| `ground_probe_step` (Design) | 0.1 m | 0.05–0.2 | Fewer ground tests in a step; at the top a piece times the tangent of `max_slope` comes nearer `step_height` (0.168 m at 0.2 m and 40°). It must stay under `step_height` (rule 9) | More ground tests in a fast step, at a small cost in work; the result does not change |

**Looking**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `turn_speed_yaw` (Design) | 180 °/s | 90–360 | Easier to face a threat, harder to stop on it | Creatures get behind the party |
| `turn_speed_pitch` (Design) | 110 °/s | 60–240 | The horizon swings | Looking up at the mountain is a chore |
| `mouse_degrees` (Design) | 0.06 ° a unit | 0.02–0.15 | Twitchy at the player's middle sensitivity | The mouse needs lifting to turn round |
| `pitch_limit` (Design) | 75° | 60–89 | The player can look at their own feet; at 90 the turn loses its meaning | Overlooks and towers cannot be taken in |
| `view_fov` (Player) | 60° | 50–75 | Wider view, smaller creatures, more stretch at the edges | Closer, heavier; too narrow sickens some players |
| `view_return_time` (Design) | 0.3 s | 0.1–0.8 | A slow glide home after a staged moment | A cut |

The player's sensitivity and inversion are Input and bindings' knobs
(`look_sens_stick`, `look_sens_mouse` and the invert options). They multiply
the speeds above and are not repeated here.

**Walking**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `walk_speed_base` (Design) | 5.0 m/s | 3.5–6.5 | Places shrink; creatures must speed up to matter | The world drags; backing away fails more often |
| `walk_speed_min` (Design) | 1.5 m/s | 0.8–2.5 | Slowing conditions lose their bite | Close to being held, which Pillar 4 forbids. Never 0. |
| `walk_speed_max` (Design) | 9.0 m/s | 6–10 | Wider gaps are crossed; rule 25's 3.5 m must be worked again | Speeding effects are capped early |
| `back_factor` (Design) | 0.75 | 0.5–1 | At 1 backing away is free and the fence in Player Fantasy is gone | Retreat is hopeless; players stop backing and always turn |
| `speed_floor` (Design) | 0.3 m/s | 0.1–0.6 | The slowest walk is less slow; near the top it overrides `walk_slowly` and pressing through a creature together | The slowest walk comes near a stop again, against rule 5 |
| `careful_factor` (Design) | 0.4 | 0.2–0.8 | Slow walking is not slow enough for an edge | Tedious |
| `accel_time` (Design) | 0.12 s | 0.02–0.5 | The body feels heavy, then sluggish | Instant, a little hard on the eye |
| `stop_time` (Design) | 0.08 s | 0.02–0.5 | The body slides, and slides off edges | Instant |
| `air_control` (Design) | 0.3 | 0–1 | Falls can be steered far; gaps widen | A fall cannot be corrected |
| `wade_depth` (Design) | 0.5 m | 0.3–0.8 | More water is walkable | Fords close |
| `wade_factor` (Design) | 0.6 | 0.3–1 | Water costs nothing | Water is a trap in a fight |
| `shove_delay` (Design) | 0.25 s | 0.1–0.6 | Creatures feel solid; a ring holds for longer | Creatures feel like fog |
| `shove_factor` (Design) | 0.35 | 0.2–0.6 | A crowd is no obstacle | Close to trapped |

**Falling, pushes and movers**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `fall_accel` (Design) | 22 m/s each second | 10–40 | Falls are abrupt; fewer gaps are crossed | Floaty; more gaps are crossed |
| `fall_speed_max` (Design) | 30 m/s | 15–60 | Long falls end faster. Must stay above `dip_start_speed`. | Long falls drift |
| `push_speed_max` (Design) | 8 m/s | 2–15 | Blasts throw the party off ledges | Pushes are not felt |
| `push_decay_time` (Design) | 0.3 s | 0.1–1.0 | A push carries further and takes control for longer | A jolt with no travel |
| `platform_speed_max` (Design) | 6 m/s | 3–10 | Faster lifts are allowed | Lifts are slow |
| `safe_ground_time` (Design) | 1.0 s | 0.3–3 | Safe ground lags behind the party; a return costs more ground | A ledge the party barely touched becomes the place it returns to |
| `stuck_return_time` (Design) | 2.0 s | 0.5–5 | A stuck player waits longer | A hard squeeze by a mover is taken for being stuck |
| `place_search` (Design) | 2 m | 1–5 | The party may appear far from where it was sent | More refused placings |
| `return_fade` (Design) | 0.15 s | 0.0–0.5 | The picture stays dim longer after a return while the party can already move | At 0 the picture is dark for one frame only and the return is a cut |

**The view's own movement**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `view_bob` (Player) | On | On or off | — | Off: no bob and no landing dip |
| `bob_height` (Design) | 0.03 m | 0–0.08 | Seasick | Gliding |
| `step_length` (Design) | 1.5 m | 0.8–2.5 | Fewer, longer strides and fewer footfalls | Pattering |
| `step_smooth_time` (Design) | 0.08 s | 0–0.2 | The view lags on stairs | Stairs jolt |
| `land_dip_max` (Design) | 0.12 m | 0–0.3 | A landing lurches | Landings have no weight |
| `land_dip_time` (Design) | 0.2 s | 0.1–0.5 | A slow sink and rise | A twitch |
| `dip_start_speed` (Design) | 4 m/s | 2–10 | Only real falls dip | Kerbs dip |

Knobs that work on each other:

- `back_factor` and creature speeds (system 12). A creature faster than
  `back_factor × party_walk_speed` catches a party that backs away. Changing
  either moves that line.
- `walk_speed_max`, `push_speed_max`, `fall_accel`, `step_height`,
  `air_control` and `platform_speed_max` together set the widest gap the
  party can cross. Changing any of them means working the 3.5 m and 4.5 m in
  rule 25 again.
- `body_height`, `eye_height` and `bob_height`: `eye_height` must stay at
  least 0.15 m under `body_height` (the ranges keep this), and `body_height`
  less `eye_height` less `bob_height` must stay at least 0.1 m, the nearest
  distance in front of the view that Period rendering draws, or a low roof
  is cut open. At the
  starting values it is 0.17 m.
- `turn_speed_yaw` and `max_world_step`: at the top of both ranges a stalled
  frame can still turn the view 216° at the highest sensitivity (formula 1).
  Raise one only with the other low.
- `accel_time` and Input and bindings' budget of 50 ms from a press to the
  first movement. At 0.12 s the first step of the world clock already moves
  the body; above about 0.3 s the first movement is too small to see in time.
- `stop_time` and edges. A longer stop carries the body further after the
  stick is let go: at 0.08 s and 5.0 m/s it is 0.2 m.
- `speed_floor` and the factors of formula 3: the floor matters only where
  the stat times the factors falls under it. Its top, 0.6 m/s, stays under
  `walk_speed_min`'s lowest, 0.8 m/s, so a plain walk forwards is never
  lifted by it.
- `ground_probe_step`, `step_height` and `max_slope`: a piece times the
  tangent of `max_slope` must stay under `step_height`, or a walkable slope
  could fall away by more than `step_height` within one piece and be taken
  for a drop. At the ends of the ranges it holds: 0.2 m at 50° is 0.238 m,
  under the lowest `step_height`, 0.25 m.
- `body_radius`, `body_height`, `step_height` and `max_slope` are the numbers
  in rule 25. Once places are built to them, changing one is a change to
  every place.
- `dip_start_speed` must stay below `fall_speed_max`, or formula 8 divides by
  nothing. The ranges keep them apart.
- `max_world_step` is Game flow's knob (0.05–0.20 s). Raising it lets a
  stalled frame turn a stick's view further.

`systems-designer` lens applied by the authoring agent: every value the
formulas read from a data file is a row here, and so is every number in rules
1 to 25.

## Visual/Audio Requirements

The party's body is never drawn. The player does not see four heroes walking;
they see the world from the party's eyes. So this system asks for very little
picture and a short list of sounds.

**What each event looks and sounds like**

| Event | Seen | Heard |
|---|---|---|
| A footfall | The step bob, if `view_bob` is on | One step, chosen by the kind of ground: stone, earth, grass, wood, shallow water, and more as places need them. Importance Detail, Effects group, placed at the party. |
| Walking slowly | A smaller bob (formula 7) | The same steps, further apart. Whether they are quieter is an open question. |
| Wading | A ring spreading on the water at each footfall, drawn at the water's own texel size | The water step, and a low wash while the body moves |
| Leaving the ground | Nothing | The steps stop |
| A landing | The landing dip, if `view_bob` is on | A landing by the kind of ground, louder with `landing_speed`. No landing from a drop of `step_height` or less. |
| Sliding | Nothing added | A scrape that lasts as long as the slide, by the kind of ground |
| Pressing through a creature | Nothing from this system. The creature's own reaction is system 31's. | A short scuffle, once for each creature, not repeated while they overlap |
| A push | The world moves; no shake | Nothing from this system. The blow that pushed has its own sound. |
| Riding a mover | The view is carried and turned with it | Nothing from this system. The mover's sound is system 14's. |
| A return to safe ground | The party is moved on the step the cause is met (rule 17). The picture is the region's far-haze colour on that frame and clears over `return_fade` (0.15 s) at the new place, while the party can already move. There is no fade before the move | One soft cue, importance Action. No step or landing sounds for the move itself. |
| The view returning after a staged moment | A glide of `view_return_time`, eased at both ends | Nothing |

**Constraints**

- No part of a hero is drawn in the world by this system: no hands, no
  weapon, no shadow of the party. If the party is ever given a shadow, it is
  Combat presentation and feedback's choice under the art bible's "Only
  movers move the shadows", which reserves moving shadows for heroes,
  creatures and machines.
- The view never rolls and never shakes (rule 19). The horizon is level in
  every frame this system draws.
- The view's movement must not make the picture crawl. Period rendering draws
  a low picture scaled up; a bob smaller than one of its lines would shimmer.
  `bob_height` of 0.03 m is about seven lines of a 540-line picture for a
  wall 2 m away (about 4.3 mm a line at 60°), fourteen from the top of the
  bob to its bottom, which is enough to read as a step. If the picture's size changes,
  check this again.
- A step's sound is one recording within the sound document's rule 25
  (22,050 samples a second, one channel).
- At least four takes for each kind of ground, so that walking never plays
  the same step twice running (the sound document's rule 15).

**Art bible principles that apply**

- *Principle 3: One fictional 1999 machine, fenced.* "Stable geometry" is this
  system's part of it: the view must be steady enough that the world's edges
  do not swim. This is why nothing is smoothed and nothing shakes.
- *Enclosure is paid out at an overlook.* The view tilts to `pitch_limit` so
  that an overlook can be taken in, and `view_fov` is narrow enough (60°)
  that a wood feels close and wide enough that an overlook opens.
- *Only movers move the shadows.* Above.

Note. The owner's look-test verdicts of 2026-12-08 overrule parts of
Principle 3 (hard texels, the picture's size). The art bible records this in
its amendment of 2026-12-10: the world picture is 960 by 540 and smoothed.
Nothing in this section depends on it except the line about `bob_height`.

`art-director` and `audio-director` lenses applied by the authoring agent,
from the art bible's sections 1 and 2 and the sound document. Section 3 and 4
of the art bible (shape and colour) add nothing here, because this system
draws no object.

## Game Feel

### Feel Reference

No particular game is named. The target: the feet of a modern first-person
game under the body of a late-1990s party game. The hand moves and the view
has already moved; the stick is pushed and the party is already walking; it
is let go and the party is standing. What it must not feel like: skating (a
body that slides on after the stick is let go), swimming (a view that eases
after the hand), or a tank (a body that must turn before it can step
sideways).

### Input Responsiveness

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| `look` with the mouse: hand to view | 33 | 2 frames | Input and bindings' budget for the same chain. This system adds nothing: the turn is applied in the frame it arrives. Provisional: not measured on the engine. |
| `look` with a stick: push to first turn | 33 | 2 frames | The same. The first frame already turns at the full rate for that push. |
| `move`: press to first movement | 50 | 3 frames | Input and bindings' budget. The first step of the world clock after the press moves the body by 0.69 m/s (formula 4). |
| `move`: release to standing | 80, plus one step | 6 frames | `stop_time` |
| Full speed forwards to full speed backwards | 210 | 13 frames | Formula 4's worked boundary |
| `walk_slowly`: press to slower | `accel_time` at most | 8 frames | Eases, does not snap |

### Animation Feel Targets

None in the usual sense: the body has no animation. The view's own movements
take its place.

| Movement | Size | Time | Notes |
|---|---|---|---|
| Step bob | `bob_height`, 0.03 m each way | One cycle for each `step_length` | Lowest at the footfall. Scales with speed; level when standing. |
| Step smoothing | Up to `step_height`, a second step added to what is left | `step_smooth_time`, 0.08 s, fresh from each step | A straight line (rule 9); stairs read as a ramp with a pulse |
| Landing dip | Up to `land_dip_max`, 0.12 m | Down in a quarter of `land_dip_time`, back in the rest | Fast down, slower up; straight lines (rule 19) |
| Return of a borrowed view | Any | `view_return_time`, 0.3 s | Eased at both ends: `3s² − 2s³` (rule 20) |

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| A landing | 200 | The view dips and comes back; a landing sound. No shake. | Yes: `view_bob`, `land_dip_max`, `land_dip_time` |
| A push | 300 | The party is carried up to 1.2 m and keeps its feet under it. The player steers throughout. | Yes: `push_speed_max`, `push_decay_time` |
| Pressing through a creature | While they overlap | The party slows to 0.35 of its speed after a quarter second of resistance | Yes: `shove_delay`, `shove_factor` |
| A return to safe ground | 150 | The party stands on safe ground at once; the picture is haze-coloured and clears at the new place | Yes: `return_fade` |

### Weight and Responsiveness Profile

- **Weight**: light on its feet, heavy in its landings. The body starts and
  stops like one person; it lands like four.
- **Player control**: always. In the air and during a push the hand still
  steers. Only a held world or a staged moment takes the feet, and those take
  everything else as well.
- **Snap quality**: crisp. Nothing between the hand and the view; a tenth of
  a second between the stick and full speed.
- **Acceleration model**: a short straight ramp up (`accel_time`), a shorter
  one down (`stop_time`). No curve, no slide.
- **Failure texture**: when the player gets it wrong, they have walked off
  something or backed into something, and they can see which. When the world
  gets it wrong, the party is quietly put back on safe ground.

### Feel Acceptance Criteria

These are questions for a playtest, not automated tests. Each is asked of
at least five testers, and the notes are kept in `production/qa/`. "No
tester" means none of them.

- [ ] Asked to circle a post while looking at it, testers do it within their
      first minute, with mouse and keys and with a controller.
- [ ] No tester describes the walking as "sliding", "floaty" or "slow to
      start".
- [ ] No tester describes the view as "laggy" or "smoothed".
- [ ] Testers can stop within a step of an edge they are walking towards,
      and can cross a 1.0 m wide bridge without falling, using `walk_slowly`
      on keys.
- [ ] After being surrounded by three creatures, no tester says they were
      "stuck" or "trapped".
- [ ] No tester reports feeling unwell after ten minutes with `view_bob` on.
      Any who do are asked again with it off.
- [ ] Testers who back away from a creature that is faster than three
      quarters of their speed notice that turning round is the way to get
      away. This is the test of rule 4.

`ux-designer` and `gameplay-programmer` lenses applied by the authoring agent.

## UI Requirements

This system puts nothing on the screen during play. It needs three things
from screens that other systems own.

| Information | Where | When it changes | Condition |
|---|---|---|---|
| `view_fov`: a slider from 50° to 75° in steps of 5°, starting at 60° | The options screen (28 Settings) | On each step, with the picture behind the screen changing as it moves | Always |
| `view_bob`: on or off, starting on. Its label says that it also stops the dip on landing. | The options screen (28 Settings) | On change | Always |
| `walk_slowly` in the list of actions that can be rebound, with "hold" or "toggle" | The bindings screen (1 Input and bindings) | With any rebinding | Always |

What it asks of the HUD (30): nothing. There is no speed read-out, no
"cannot go there" message and no mark for safe ground. A wall, deep water and
a creature that bars the way must be plain from the world itself.

What it asks of Onboarding (41): the first minutes must show walking,
looking, and that the party cannot jump. `walk_slowly` is shown at the first
narrow place.

`ux-designer` lens applied by the authoring agent.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| `move` as a direction with a length from 0 to 1 | `design/gdd/input-and-bindings.md` | Rule 4 (the actions) and formula 6 | Data dependency |
| `look` as a rate from a stick | `design/gdd/input-and-bindings.md` | Formula 3, `look_rate`; knob `look_sens_stick` | Data dependency |
| `look` as a distance from a mouse | `design/gdd/input-and-bindings.md` | Formula 4, `look_distance`; knob `look_sens_mouse` | Data dependency |
| What `move` and `look` deliver | `design/gdd/input-and-bindings.md` | Rule 15 | Data dependency |
| The Exploring and Watching contexts; held inputs when the context changes | `design/gdd/input-and-bindings.md` | Rules 3 and 17 | State trigger |
| The new action `walk_slowly`, with hold or toggle | `design/gdd/input-and-bindings.md` | Rules 4, 5, 13 and 19; added with this document | Ownership handoff |
| Budgets of 33 ms and 50 ms | `design/gdd/input-and-bindings.md` | Game Feel, Input Responsiveness | Rule dependency |
| The body moves on the world clock | `design/gdd/game-flow.md` | Rule 5 (three clocks), formula 2 (`world_step`) | Rule dependency |
| Looking is not slowed with the world | `design/gdd/game-flow.md` | Rule 7 and formula 3, `world_speed` | Rule dependency |
| A stalled frame cannot spin the view | `design/gdd/game-flow.md` | Knob `max_world_step` | Data dependency |
| The Held state | `design/gdd/game-flow.md` | Rule 4 (the level in force) | State trigger |
| `party_walk_speed` is a stat with a lowest and a highest value | `design/gdd/heroes-and-party.md` | Rule 12 (stats and bearers: the catalogue, tier 3 for the party's stats) and formula 1, `stat_final` | Data dependency |
| Slowing and speeding only by modifiers | `design/gdd/heroes-and-party.md` | Its rules for modifiers | Rule dependency |
| Footfalls and landings are sounds of importance Detail and Action | `design/gdd/sound-playback-and-mix.md` | Rule 5 (importance), rule 15 (takes), rule 25 (period limits) | Rule dependency |
| The view is the listener | `design/gdd/sound-playback-and-mix.md` | Rule 10 (placement) and its interactions table, the row for system 2 | Data dependency |
| A fall's cost, a push from a blow | `design/gdd/hits-damage-and-defence.md` | Rules 22 and 23; formulas 7 and 8 | Ownership handoff |
| Creature speeds against `back_factor`; barring creatures | `design/gdd/creature-behaviour.md`, `design/gdd/creature-roster-and-threat-reading.md` | Creature speeds; the barring mark; Creature behaviour rule 25 (a barring creature never corners the party) | Ownership handoff |
| A return's cost by cause (`fell_out`, `cannot_stand`, `stuck`) | `design/gdd/hits-damage-and-defence.md` | Rule 23, formula 8 | State trigger |
| Movers, and stopping a blocked one | 14 Shortcuts and mechanisms (not yet written) | Lifts and gates | Ownership handoff |
| Arrival points, lowest points, deep water, kinds of ground | 3 World structure and area loading (not yet written) | Area data | Data dependency |
| What is saved | 26 World state and object identity, 27 Save and load (not yet written) | Permanent state | Data dependency |
| "Only movers move the shadows"; "Principle 3" | `design/art/art-bible.md` | Sections 1 and 2 | Rule dependency |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the arithmetic with made-up inputs and no world. **Integration** is an
automated test in the engine, in a **test place** built of plain shapes: a
flat floor, steps and slopes of stated sizes, walls, a pool, a lift, and
stand-in creatures that stand still unless the criterion says otherwise.
**Data** is a check run over a built place. **Visual** needs a picture kept
in `production/qa/evidence/`. Unless a criterion says otherwise the stat is
at its base (5.0 m/s), `view_bob` is on, frames are drawn 60 times a second
so each step of the world clock is 1/60 s (rule 24), `max_world_step` is at
its default 0.10 s, distances are checked to within 0.02 m, speeds to within 0.05 m/s,
angles to within 0.1° and times to within one step of the world clock.

**Rules**

- [ ] **AC-01** (rule 1, Integration) **GIVEN** two gaps between walls, 0.85 m
  and 0.75 m wide, and two roofs, 1.85 m and 1.75 m high, **WHEN** the party
  walks at each, **THEN** it passes the 0.85 m gap and the 1.85 m roof and is
  stopped by the other two. **GIVEN** the party standing with `view_bob` off,
  **THEN** the view is 1.60 m above its feet.
- [ ] **AC-02** (rule 2, Integration, with Game flow) **GIVEN** the party
  walking at full speed, **WHEN** the level in force is Stopped for 2 s and
  then Running, **THEN** the body does not move during the 2 s, and on the
  first step after it its speed and direction are what they were.
- [ ] **AC-03** (rule 3, Logic) **GIVEN** tilt 70° up, **WHEN** a mouse
  distance worth 20° up arrives, **THEN** the tilt is 75°; **WHEN** one worth
  5° down arrives next, **THEN** it is 70°. **GIVEN** turn 350°, **WHEN** 20°
  right arrives, **THEN** the turn is 10°. **GIVEN** any list of `look`
  values, **THEN** the facing after each frame is the facing before plus
  exactly that frame's value: nothing carries into a later frame.
- [ ] **AC-04** (rule 3, Integration, with Game flow) **GIVEN** `world_speed`
  0.5, **WHEN** the stick is held fully right for 1 s of real time, **THEN**
  the view has turned 180° and the body, walking forwards for the same
  second from full speed, has covered 2.5 m.
- [ ] **AC-05** (rule 4, Logic) **GIVEN** the view tilted 60° up, **WHEN**
  `move` is fully forwards, **THEN** the body's steady speed is 5.0 m/s along
  the turn, with no upward part.
- [ ] **AC-06** (rule 4 and formula 3, Logic) **GIVEN** no modifiers, **THEN**
  the target speed is 5.0 forwards, 5.0 sideways, 3.75 straight back and 4.12
  back and to the side in equal parts. **GIVEN** `move` with no length,
  **THEN** it is 0. **GIVEN** the stat at 1.5, straight back, `walk_slowly`
  held, pressing through a creature in shallow water, **THEN** it is 0.3
  (`speed_floor`), not 0.16 and not 0.
- [ ] **AC-07** (rule 5, Integration, with Heroes and party) **GIVEN** a
  modifier that would take `party_walk_speed` to 0, **THEN** its final value
  is 1.5 and the party, with `move` fully forwards, moves at 1.5 m/s.
  **GIVEN** a stand-in hero in the middle of an act and no modifier,
  **THEN** the party's speed is 5.0. **GIVEN** a hero with every attribute at
  its lowest, **THEN** the stat's base is still 5.0.
- [ ] **AC-08** (rule 6 and formula 4, Logic) **GIVEN** the party standing,
  **WHEN** `move` goes fully forwards, **THEN** its speed after one step is
  0.69 m/s and it first reaches 5.0 on the eighth step. **WHEN** `move` is
  then let go, **THEN** it stands by the fifth step and has travelled no more
  than 0.25 m since. **GIVEN** full speed forwards, **WHEN** `move` goes fully
  back, **THEN** it reaches 3.75 backwards within 0.22 s. **GIVEN** one step
  of 0.10 s, **THEN** the speed lands on the target and does not pass it.
- [ ] **AC-09** (rule 7, Logic) **GIVEN** `walk_slowly` held, **THEN** the
  steady speed forwards is 2.0 m/s; with the stick pushed halfway, 1.0 m/s.
  **WHEN** it is released, **THEN** the speed returns to 5.0 within
  `accel_time`.
- [ ] **AC-10** (rule 8, Integration) **GIVEN** the party standing on the flat
  floor, **WHEN** every action of the Exploring context is pressed in turn,
  **THEN** the body's feet never leave the floor.
- [ ] **AC-11** (rule 9, Integration) **GIVEN** steps 0.40 m and 0.45 m high,
  **WHEN** the party walks at each at full speed, **THEN** it is on top of
  the first without its speed falling below 4.9 m/s, and is stopped by the
  second. **GIVEN** a 0.40 m step with a roof 1.0 m above its top, **THEN**
  it is stopped. **GIVEN** a flight of 0.40 m steps going down, **WHEN** the
  party walks down it, **THEN** "left the ground" and "landed" are never
  announced. **GIVEN** any of these steps, **THEN** the view's height changes
  by no more than a quarter of the step in any one drawn frame at 60 frames
  a second.
- [ ] **AC-12** (rule 10, Integration) **GIVEN** slopes of 40° and 45°,
  **WHEN** the party walks up each, **THEN** it climbs the first at 5.0 m/s
  along the slope and gains no height on the second, also with `move` held
  straight up it. **GIVEN** the party walking off a ledge onto the 45°
  slope, 3 m high, **THEN** from the first step of the slide it slides down
  at 4.0 m/s along the slope (rule 10: no ramp) and stands when it reaches the floor. **WHEN** `move` is held
  sideways during the slide, **THEN** it moves across the slope at no more
  than 1.5 m/s (`air_control` of 5.0) and ends at least 0.5 m to that side of
  where it ends with no input.
- [ ] **AC-13** (rule 11 and formula 5, Integration) **GIVEN** a ledge 3.0 m
  above the floor with no rail, **WHEN** the party walks off it, **THEN**
  "left the ground" is announced, and the landing is announced once with a
  height of 3.0 m (within 0.05) and a speed of 11.5 m/s (within 0.3).
  **GIVEN** a drop of 60 m, **THEN** the fall speed is never above 30 m/s.
  **GIVEN** the party in the air with `move` held, **THEN** its speed over
  the ground changes at 0.3 of the rate it changes at on the floor.
- [ ] **AC-14** (rule 12, Integration) **GIVEN** a long wall, **WHEN** the
  party walks into it at 45°, **THEN** it moves along it at 3.5 m/s (within
  0.2). **GIVEN** an inside corner, **WHEN** the party is walked into it for
  2 s and `move` then points straight away, **THEN** it is moving away on the
  next step. **GIVEN** a wall 0.05 m thick, the stat at 9.0, `max_world_step`
  set to 0.20 and one step of 0.20 s, **WHEN** the party walks at the wall
  from 0.5 m away, **THEN** it is on the near side after the step.
- [ ] **AC-15** (rule 13, Integration) **GIVEN** a pool 0.5 m deep, **THEN**
  the party walks through it at 3.0 m/s. **GIVEN** a pool 0.6 m deep,
  **THEN** the party is stopped at its edge and slides along it.
- [ ] **AC-16** (rule 14, Integration) **GIVEN** an ordinary stand-in creature
  1.0 m across, **WHEN** the party walks straight at it, **THEN** it is
  stopped for 0.25 s, then passes through at 1.75 m/s, "pressing through" is
  announced once with that creature, and the party is at full speed again
  within `accel_time` of leaving it. **GIVEN** six such creatures in a closed
  ring round the party, their middles 1.0 m from the party's middle,
  **THEN** the party is outside the ring within 3 s of walking at it.
  **GIVEN** a creature marked as barring the way, **WHEN** the party walks at
  it for 10 s, **THEN** it has not passed. **GIVEN** the party walking off a
  1 m ledge onto a creature, **THEN** it slides off toward the ledge it
  came from and is on the floor within 2 s.
- [ ] **AC-17** (rule 15 and formula 6, Integration) **GIVEN** the party
  standing, **WHEN** it is pushed at 6 m/s, **THEN** it has moved 0.9 m
  (within 0.05) and stands 0.3 s later. **WHEN** it is pushed at 20 m/s,
  **THEN** it moves 1.2 m. **WHEN** a second push of 6 m/s in another
  direction arrives 0.1 s after a first of 6 m/s, **THEN** the movement from
  then on is the second's alone. **WHEN** instead the second is 2 m/s,
  **THEN** it is ignored and the first fades as it would alone. **GIVEN**
  a push with an upward part, **THEN** the feet do not leave the floor.
  **WHEN** `move` is held across the push, **THEN** the party ends to that
  side of where it ends with no input.
- [ ] **AC-18** (rule 16, Integration) **GIVEN** the party standing on a lift
  that rises at 2 m/s, on a platform that travels sideways at 3 m/s, and on
  one that turns at 30° a second, each for 3 s, **THEN** it is within 0.02 m
  of its place on each, and on the third the view has turned 90°. **WHEN**
  the party walks off the sideways platform over a drop, **THEN** its speed
  over the ground as it leaves includes the platform's 3 m/s. **GIVEN** a
  platform closing on a wall with the party between and free floor beside
  it, **THEN** the party is moved aside and is never inside anything.
  **GIVEN** the same with no free floor, **THEN** "blocked by the party" is
  announced within one step of touching and the party is never inside
  anything. **GIVEN** a platform moving at 8 m/s, **THEN** the party stays on
  it and one fault names that platform.
- [ ] **AC-19** (rule 17, Integration) **GIVEN** the party has stood at point
  A for 1.5 s, walked 2 m and off a ledge over a pit marked as below the
  area's lowest point, **THEN** it is returned to A with the facing it had
  at A, the return is announced with the cause `fell_out`, and no landing is
  announced. **GIVEN** the party carried into water 1.0 m deep by a lift,
  **THEN** it is returned on the first step its feet are below the surface,
  with the cause `cannot_stand`, and no landing is announced. **GIVEN** the
  party standing in a place the area marks as one it cannot stand, **THEN**
  it is returned with the cause `cannot_stand`. **GIVEN** the party held
  inside a solid block, **THEN** it is returned 2.0 s later on the world
  clock with the cause `stuck`, and not while the world is held. **GIVEN**
  the party crossing a ledge in 0.5 s on its way to a fall, **THEN** it is
  not returned to that ledge. **GIVEN** the party walking from standing
  straight across the flat floor for 8 s, then off a ledge into the pit,
  **THEN** it is returned to the point it passed 1.0 s before it left the
  floor, 5.0 m back from where its middle crossed the edge (within 0.1 m),
  with the facing it had
  there. **GIVEN** any return, **THEN** its cause is one of `fell_out`,
  `cannot_stand` and `stuck`. **GIVEN** the `fell_out` return above, **THEN**
  on the step the feet first pass the lowest point the body is already at
  safe ground and the return is announced on that same step; the picture is
  the far-haze colour on that frame and clear 0.15 s later (`return_fade`)
  at the new place; and with `move` held the body has moved from safe ground
  before the picture is clear (ruling R53).
- [ ] **AC-20** (rule 18, Integration) **GIVEN** the party walking with a push
  on it, **WHEN** it is placed at a free point with a facing, **THEN** it is
  there, faces that way, stands still, and a fall out of the area a moment
  later returns it to that point. **GIVEN** a point inside a pillar with free
  floor 1 m away, **THEN** it is placed on that floor. **GIVEN** a point with
  no free floor within 2 m, or a point on a platform that moves, **THEN** the
  request is refused, the party does not move, and one report names the
  point.
- [ ] **AC-21** (rule 19, formulas 7 and 8, Integration and Visual) **GIVEN**
  the starting options, **THEN** a mark 30° above the view line at the
  middle of the picture sits on the picture's top edge. **GIVEN** the party
  walking at 5.0 m/s, **THEN** a footfall is announced every 0.30 s and the
  view moves between 0.03 m below and 0.03 m above 1.60 m, lowest at each
  footfall. **GIVEN** the party standing, **THEN** the view is level at
  1.60 m. **GIVEN** `view_bob` off, **THEN** the view stays at 1.60 m while
  walking and landing, and footfalls are still announced. **GIVEN** landings
  from 3.0 m and 60 m, **THEN** the dips are 0.035 m and 0.12 m, each gone
  0.2 s later. **GIVEN** formula 8 alone (Logic) with landing speeds of
  3.6, 11.5 and 30 m/s, **THEN** the dips are 0, 0.035 m and 0.12 m. (A drop
  of `step_height` or less is walked and never lands, rule 9, so a landing
  from 0.3 m cannot be set up.) **GIVEN** pictures taken while walking, landing,
  riding the turning platform and being pushed, **THEN** the horizon is level
  in every one.
- [ ] **AC-22** (rule 20, Integration) **GIVEN** a staged mode whose owner
  moves the view 5 m away and turns it 90°, **WHEN** the mode ends without
  the owner giving the view back, **THEN** the view is at the eyes with its
  old facing 0.3 s later. **WHEN** a second system asks for the view while
  it is borrowed, **THEN** it is refused. **WHEN** `move` is held throughout,
  **THEN** the body does not move while the view is away. **GIVEN** the
  return, **THEN** the share of the way covered at 0.15 s is one half, and
  0.0 and 1.0 at its start and end.
- [ ] **AC-23** (rule 21, Logic) **GIVEN** any facing and the view at the
  eyes, **THEN** the view line
  starts at the view and points where the middle of the picture points: for
  turn 0 and tilt 0, straight ahead and level; for tilt 30° up, 30° up.
  **GIVEN** the view lent or returning (rule 20), **THEN** the view line
  starts at the eyes and points along the party's facing and tilt, wherever
  the middle of the picture points.
- [ ] **AC-24** (rule 22, Integration) **GIVEN** the party starting from
  standing and walking 3.0 m over
  stone, off a 1 m ledge onto earth, into a creature and through it,
  **THEN** these are announced, in this order: two footfalls on stone, left
  the ground, landed (1.0 m), footfalls on earth, pressing through (that
  creature). **GIVEN** any frame, **THEN** another system can read the
  body's place, speed, direction, facing, state and view line.
- [ ] **AC-25** (rule 23, Integration, with Save and load) **GIVEN** the
  party standing at a point after walking there, **WHEN** the game is saved
  and loaded, **THEN** its place, facing, area and safe ground are the same
  and its speed is 0. **GIVEN** a save made 1 s into a long fall, **WHEN**
  it is loaded, **THEN** the party stands at its safe ground. **GIVEN** the
  party has stood at point P for 2 s and then walked straight for 0.5 s,
  **WHEN** the game is saved then and loaded, **THEN** the safe ground read
  back is P, the saved safe ground, and not the loaded place (rule 18;
  ruling R51).
- [ ] **AC-26** (rule 24, Integration) **GIVEN** the same recorded input of
  `move` and stick `look`, whose values change only at multiples of 1/6 s
  (a frame boundary common to 30, 60 and 144 frames a second), played for
  5 s at 30, 60 and 144 drawn frames a second, **THEN** the body's final
  places differ by no more than 0.17 m (one step's walk at 30 frames a
  second at 5.0 m/s, 5.0 / 30) and
  the final facings by no more than 1°. **GIVEN** 144 drawn frames a second
  and the party walking, **THEN** the view's place differs between every two
  drawn frames.
- [ ] **AC-27** (rule 25, Data) **GIVEN** a built place, **WHEN** the check
  runs, **THEN** it lists every passage marked for the party that is under
  1.0 m wide or 2.0 m high, every stair riser over 0.40 m, every walked slope
  over 40°, every ridden platform under 1.6 m wide, every unmarked gap under
  3.5 m (4.5 m where a mover's edge is the near side), every arrival point that is not on still ground, and every walkable
  face with no kind of ground; and the list is empty. First run: the combat
  room. Terrain `rock` is excused from the slope and gap lines (rule 25's
  amendment of 2026-12-15).

**Formulas not yet covered above**

- [ ] **AC-28** (formula 1, Logic) **GIVEN** a full push right at 60 frames a
  second, **THEN** the turn is 3.0° a frame. **GIVEN** a frame of 2 s,
  **THEN** it is 18°. **GIVEN** sensitivity 3.0, **THEN** it is 540° over one
  second. **GIVEN** a centred stick, **THEN** it is 0. **GIVEN** a full push
  up, **THEN** the tilt changes at 110° a second.
- [ ] **AC-29** (formula 2, Logic) **GIVEN** a distance of 36 units, **THEN**
  the turn is 2.16°. **GIVEN** 6,000 units in one frame, **THEN** the turn is
  360° in that frame. **GIVEN** the same 600 units delivered in one frame or
  in ten, **THEN** the turn is the same.

**Edge cases that could ship broken**

- [ ] **AC-30** (gaps, Integration) **GIVEN** gaps in a level floor 0.3 m,
  1.2 m and 1.5 m wide, **WHEN** the party walks at each at 5.0 m/s,
  **THEN** it crosses the first without leaving the ground, crosses the
  second, and falls into the third. **GIVEN** a gap 3.5 m wide, the stat at
  9.0 and a push of 8 m/s at the edge, **THEN** it falls into the gap.
- [ ] **AC-31** (two factors, Logic) **GIVEN** the party pressing through a
  creature in shallow water, **THEN** its target speed is 1.75 m/s, not 1.05.
- [ ] **AC-32** (overlap, Integration) **GIVEN** the party standing still
  inside a creature, 0.5 m from a ledge, **THEN** within 2 s it no longer
  overlaps the creature and it has not left the ground.
- [ ] **AC-33** (two pushes, Logic) **GIVEN** pushes of 3 m/s and 6 m/s in
  the same step, in either order, **THEN** the party moves 0.9 m, along the
  6 m/s push's direction. **GIVEN** two pushes of 6 m/s in different
  directions in the same step, **THEN** the party moves 0.9 m along the
  later one's direction (rule 15; ruling R52).
- [ ] **AC-34** (returning view, Integration) **GIVEN** the view returning
  after a staged mode, **WHEN** `look` arrives, **THEN** the facing changes
  by that amount in the same frame.
- [ ] **AC-35** (edges, Integration) **GIVEN** the party standing with its
  middle 0.05 m inside a ledge's edge, **WHEN** 10 s pass with no input,
  **THEN** it has not moved.
- [ ] **AC-36** (landing on a slope, Integration) **GIVEN** a fall of 3 m onto
  the 45° slope, **THEN** one landing is announced, at first touch, and none
  when the slide ends on the floor.

**With other systems**

- [ ] **AC-37** (with Input and bindings and Game flow, Integration)
  **GIVEN** the party walking at full speed, **WHEN** the level in force goes
  to Staged and back to Running, **THEN** its place and speed are unchanged
  across the hold; **WHEN** `move` was let go during the hold, **THEN** it
  stands within `stop_time` of the world running again; **WHEN** Exploring
  returns with `move` still held, **THEN** it walks again without the stick
  being let go, if Input and bindings' rule 17 delivers `move`. **GIVEN**
  the party in the air, **WHEN** the level goes to Staged for 2 s, **THEN**
  it neither falls nor moves during the 2 s.
- [ ] **AC-38** (with Sound playback and mix, Integration) **GIVEN** the
  party walking over stone and then earth, **THEN** each footfall asks for
  the step of that kind of ground, placed at the party. **GIVEN** landings
  at 5 m/s and 15 m/s, **THEN** the second is asked for louder. **GIVEN**
  the party turning on the spot, **THEN** the listener's facing is the
  view's in every frame.
- [ ] **AC-39** (budget of work, Integration) **GIVEN** the test place with
  thirty stand-in creatures within 10 m, and again with none, **THEN** one
  step of this system on open level ground makes no more than 2 world
  queries (sweeps, rest tests and ground rays counted together) plus 3 for
  each piece of the walk (the step's walk divided by `ground_probe_step`,
  rounded up: 9 pieces at 9.0 m/s and a 0.10 s step, so 29; 5 at 60 frames a
  second), in no step more than 718 plus 2 for each part pushing the party,
  the same number with thirty creatures as with none, and creates no new
  objects. The counts are the architecture's (ADR-0010, Decision 3), which
  replaced the first setting of 8 as this criterion allowed (ruling R98,
  point 18).
- [ ] **AC-39a** (budget of time, Integration, ADVISORY until the reference
  machine is named in the Milestone 1 architecture record (performance
  budget)) **GIVEN** the set-up of AC-39, **THEN** one step of this system
  takes no more than 0.5 ms on that machine.
- [ ] **AC-40** (rule 9, leaving the ground at any frame rate, Integration;
  ruling R50) **GIVEN** a sheer ledge 0.5 m high, a sheer ledge 0.4 m high
  and a 40° slope 3 m long, **WHEN** the party walks off each at 5.0 m/s and
  at 9.0 m/s, at 30, 60 and 144 drawn frames a second, and again at 9.0 m/s
  with every step at 0.20 s (the top of `max_world_step`'s range), **THEN**
  the 0.5 m ledge gives "left the ground" and "landed" every time, and the
  0.4 m ledge and the slope give neither, every time.
- [ ] **AC-41** (rule 14, landing on a barring creature, Integration;
  ruling R71) **GIVEN** a stand-in creature marked as barring the way,
  3.2 m tall, standing across a road below a bank 5 m above the road,
  **WHEN** the party walks off the bank and comes down on the far half of
  the creature's top (past its centre, seen from the bank), **THEN** it
  slides off toward the bank, ends on the road on the bank's side of the
  creature, never on the far side, and exactly one landing is announced,
  on the road, with a height of 5 m. Nothing is announced at the creature's
  top. **GIVEN** the bank's foot against the creature, so that there is no
  room for the body on that side, **THEN** the party is returned to safe
  ground on the bank with the cause `stuck`, and no landing is announced.
- [ ] **AC-42** (rule 14 and formula 5, no cushion, Integration, with
  Hits, damage and defence; ruling R71) **GIVEN** the party dropped from
  10.5 m above flat floor onto the top of a creature 3.2 m tall, **WHEN**
  it slides off and reaches the floor, **THEN** one landing is announced,
  with a height of 10.5 m (within 0.05), not 7.3 m, and Hits, damage and
  defence charges it as 10.5 m (40% of each health limit).
- [ ] **AC-43** (rule 9, a second step, Logic; ruling R87) **GIVEN**
  `step_smooth_time` 0.08 s and `step_height` 0.4 m, **WHEN** the body rises
  0.2 m and, 0.04 s later, rises 0.2 m again, **THEN** at the second rise
  the gap between the view and `eye_height` is 0.3 m (0.1 left plus 0.2),
  and it falls in a straight line to 0 at 0.08 s after the second rise.
  **WHEN** the body rises 0.3 m and, 0.04 s later, 0.3 m again, **THEN** the
  gap is 0.4 m, not 0.45: the 0.05 m over `step_height` is taken at once,
  and the gap reaches 0 at 0.08 s after the second rise. **WHEN** a rise of
  0.3 m is followed 0.04 s later by a drop of 0.3 m, **THEN** the gap is
  0.15 m the other way and reaches 0 at 0.08 s after the drop.
- [ ] **AC-44** (formula 3, the floor, Logic; ruling R87) **GIVEN**
  `speed_floor` 0.3 m/s, the stat at 1.5, `back_factor` 0.5,
  `careful_factor` 0.2, `walk_slowly` held, pressing through a creature with
  `shove_factor` 0.2, and `move` straight back, **WHEN** the stick is held
  fully over, **THEN** the target speed is 0.3 m/s, not 0.03. **WHEN** it
  is held half over (`move_length` 0.5), **THEN** it is 0.15 m/s. **GIVEN**
  the starting factors and `move` fully forwards, **THEN** the floor changes
  nothing: the target is 5.0 m/s.

`qa-lead` lens applied by the authoring agent. Every rule from 1 to 25 and
every formula has a criterion: formula 3 in AC-06 and its floor in AC-44,
rule 9's second step in AC-43, 4 in AC-08, 5 in AC-13, 6
in AC-17, 7 and 8 in AC-21. Rule 14's slide off a creature's top
(ruling R71) is AC-16's last part, AC-41 and AC-42. Gaps it found:

- Rule 5's "this system never reads what a hero is doing" is a property of
  the code. AC-07 shows its effect; only a code review shows the cause.
- Rule 8 is shown by absence (AC-10). It cannot show that no later system
  adds a way to jump.
- AC-27 cannot run until a place is built with the marks it reads.
- AC-25 and AC-37 need systems that are not built. Until then they are run
  against stand-ins.
- Whether 5.0 m/s, 0.75 backwards and 0.35 through a creature are *right* is
  not testable here. Those are the playtest questions in Game Feel.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs the
answer. The first three are the owner's: they shape the whole game and were
decided here without asking (see Overview).

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| The party cannot jump (rule 8). Right for this game? The case for it: a world of earned roads and barred gates cannot survive a jump. The cost: some of the joy of moving, and ledges that look reachable. | Owner | Before the first area is built to rule 25 | Open. Stands as written until overruled. |
| Walking backwards is slower: 0.75 of full speed (rule 4). Right, and is 0.75 the number? | Owner | In the combat room | Open |
| Ordinary creatures cannot hold the party: it presses through them slowly (rule 14). Right, or should a crowd be a wall? | Owner | In the combat room | Open |
| Can the pinned engine's own walking body do rules 9, 10, 12 and 16 (steps without losing speed, slopes, sliding along walls, riding movers that turn) at any length of step, or must the body be built by hand? `docs/engine-reference/godot/` must be read for it first. | Technical director | The architecture decision for this system | Open |
| Are 5.0 m/s, the 0.12 s start and the 0.08 s stop right in the hand? | Owner | In the combat room | Open |
| What does a fall cost, and from what height? What does a return to safe ground cost? | 9 Hits, damage and defence | When it is designed | Answered 2026-12-10 by `design/gdd/hits-damage-and-defence.md`, rule 23, as rewritten on 2026-12-12 after the owner's ruling, "Fall damage needs to be exponential"; the owner has not seen the figures. A fall of 3 m or less costs nothing. Just past that each Standing hero loses 5% of their health limit, and the cost doubles with every further 2.5 m: 20% at 8 m, 80% at 13 m, and everything from 13.8 m, which puts the whole party Down. Rule 25's widths and heights are unaffected, but a drop the party is meant to survive must now be under 13 m. A return to safe ground costs 15% and never takes a hero below 1 health; a return because the body was stuck costs nothing. |
| May a creature that bars the way stand in the only way out of a dead end? If so the party can be cornered with no way to move past, which strains Pillar 4. | 12 Creature behaviour and 13 Creature roster and threat reading | When they are designed | Answered 2026-12-12 by Creature behaviour, rule 25: no. A barring creature never comes within `bar_gap` of the party, does not chase, and may not be placed across the only way out of anywhere the party can reach; placement is to be checked by Creature population (47), to which Creature behaviour moved its AC-41 at revision. `design/gdd/creature-behaviour.md` |
| Are slow steps quieter to creatures? | 12 Creature behaviour, 46 Set-piece stealth | When they are designed | Answered 2026-12-12 by Creature behaviour, rule 7 and formula 1: yes. Noise rises with the party's speed to its loudest at 4 m/s, so `walk_slowly` is half as loud as a walk and standing still is silent. 46 may add to it |
| Is the party given a shadow or any visible body? | 31 Combat presentation and feedback | When it is designed | Answered 2026-12-12 by 31's rule 5: neither. Nothing of the party is drawn in the world. The owner has not seen that decision |
| Does crossing between areas place the party (rule 18) or let it walk through? | 3 World structure and area loading | When it is designed | Open. Either way, until 3 says otherwise, a crossing sets safe ground to the point of arrival (rule 17), so a return never crosses back between areas. |
| May the game be saved while the party is in the air or on a mover? | 27 Save and load | When it is designed | Open. This document is safe either way (Edge Cases, "Falling"). |
| Which further comfort options are needed: a mark at the middle of the picture, a slower turn, a steadier view on movers that turn? | 42 Accessibility options | When it is designed | Open |
| The 3.5 m in rule 25 is worked from five knobs and the body's width. Should the world be built to it, or should a gap the party must not cross always have a higher far side? | Level designer and owner | Before the first area is built | Open |
| Is `bob_height` of 0.03 m visible and steady at the picture size Period rendering settles on? | 4 Period rendering | When it is designed | Open |
| Where does the view line run while the view is lent or returning, and what does "0.1 m from the view" mean? | This document | Now | Decided 2026-12-13 by ruling R99 (ADR-0017): while the view is lent or returning the view line runs from the eyes along the party's facing and tilt, not through the middle of the picture (rule 21); what Period rendering may cut away is a flat plane 0.1 m in front of the view, not a ball round the eye (Edge Cases; Tuning Knobs; Dependencies, 4 Period rendering). Stands until the owner overrules it. |

Decisions made at the revision after the independent review. Each was
decided 2026-12-12 at revision after independent review, by the agent team;
the owner may overrule.

- The knob for a stuck return is `stuck_return_time` (2.0 s); `stuck_time` stays Combat presentation and feedback's.
- In Staged and Stopped the body is Held, speed and all; it never walks, falls or rides while a staged mode holds the world (Game flow rules 4, 5 and 11). The party cannot walk during an entrance.
- A mover that is a performer of a staged mode may not carry the Held party; it is blocked by the party (rule 16).
- Safe ground trails `safe_ground_time` behind the body while it is On ground without a break, and stays put otherwise (rule 17).
- The causes of a return are closed: `fell_out`, `cannot_stand` and `stuck` (rule 17).
- A deep-water return fires on the first step the feet are below the surface; a fall into deep water announces no landing.
- Walking speeds are measured along the ground underfoot; a slide is steered across the slope at `air_control` of formula 3's speed, and the uphill and downhill parts of `move` are dropped (rule 10).
- A mover's carried speed lasts only while In the air (rule 16).
- A new push replaces the old only if it is at least as fast as what is left (rule 15).
- Step smoothing and the landing dip are straight lines; the view's return is eased by `3s² − 2s³` (rules 9, 19 and 20).
- The body leaves the ground when the drop under it in one step exceeds `step_height` plus a `max_slope` slope's drop over that step (States table). Superseded 2026-12-12 after the second review by ruling R50, below: the test made the result depend on the speed and the frame rate.
- `body_height`'s safe range is 1.8–2.0 and `eye_height`'s 1.4–1.65, so the eye stays 0.15 m under the top.
- A gap whose near side is a mover's edge must be 4.5 m (rule 25).
- This system takes one step per drawn frame, of Game flow's `world_step`; there is no fixed step and no drawing between steps (rule 24).
- `step_phase` starts at 0.5 from standing and on landing (formula 7).
- AC-39 counts work; its time budget is AC-39a, advisory until the reference machine is named.
- Feel criteria are asked of at least five testers, notes in `production/qa/`.

Decisions made after the second review. Each was decided 2026-12-12 after
the second review (ruling named) and stands until the owner overrules it.

- The walk of one step is cut into pieces no longer than `ground_probe_step` (0.1 m); after each piece the body is set down on walkable ground within `step_height` below its feet, or is In the air from that piece on. A sheer drop higher than `step_height` is a fall at any speed and frame rate; a walkable slope is walked down at any speed (rule 9, States table, AC-40; ruling R50).
- A load restores the saved safe ground; every other placing sets safe ground to the placed point (rules 17 and 18, AC-25; ruling R51).
- A new push replaces what is left of the old one only if it is at least as fast; an equal push does replace it, and a slower one is ignored. Two pushes in one step are taken in order by that rule (rule 15, Edge Cases "Pushes", AC-33; ruling R52).
- A return happens on the step its cause is met: the body is placed on safe ground and the return is announced on that step. The picture is dark on that frame and clears over `return_fade` (0.15 s) at the new place, and the party can move while it clears. There is no fade before the move (rule 17, Visual/Audio, Impact Moments, AC-19; ruling R53).
- A barring creature is placed only where the clear way at its body is at least its body's width and less than its body's width plus Creature roster and threat reading's `bar_way_slack` (0.6 m), so the party cannot pass beside it (rule 14; ruling R45).

Decisions made after the second cross-document run. Each was decided
2026-12-12 after the second cross-document run (ruling named) and stands
until the owner overrules it.

- The top of a creature is not ground, and touching it is not a landing. A body that comes down on a creature slides off toward the place where it last stood on ground (the last point at which rule 9 found ground under it, the slide horizontal) and falls on; one landing is announced where it reaches ground, with the whole height from where the fall began. So a creature never softens a fall, and a barring creature cannot be passed by dropping onto it. With no room on that side, the body is returned to safe ground with the cause `stuck` (rules 11, 14 and 17, formula 5, States, Edge Cases "Falling", AC-16, AC-41, AC-42; ruling R71).
- A creature's moves are tested for ground the same way as rule 9, in pieces no longer than `ground_probe_step`, by Creature behaviour's rule 37 (Interactions and Dependencies, the rows for 12 Creature behaviour; ruling R67).

Decisions made after the closing check. Each was decided 2026-12-12 after
the closing check (ruling named) and stands until the owner overrules it.
They close the items the closing check carried over from the second
review's recommended list.

- A steeper slope found within `step_height` below makes the body Sliding, with no landing announced (rule 9). From the closing check's own finding; no ruling was needed.
- A slide takes `slide_speed` at once, with no ramp (rule 10, AC-12), and a crossing between areas sets safe ground to the point of arrival until 3 World structure and area loading says otherwise (rule 17, Open Questions).
- A second rise or drop before the first is smoothed away adds what is left of the gap to the new one, and the sum shrinks over a fresh `step_smooth_time`; the gap is never more than `step_height` (rule 9, Animation Feel Targets, AC-43; ruling R87).
- Formula 3 has a floor: a stick held fully over never moves the party slower than `speed_floor`, 0.3 m/s (safe range 0.1 to 0.6), and a stick held part way scales it (formula 3, Tuning Knobs, AC-06, AC-44; ruling R87).
- The registry gains `speed_floor` and the ten knobs it lacked (`safe_ground_time`, `accel_time`, `stop_time`, `air_control`, `slide_speed`, `push_decay_time`, `place_search`, `fall_accel`, `fall_speed_max`, `wade_factor`), from the rows of Tuning Knobs (ruling R87).
