# ADR-0002 amendment 2026-12-14: a light's mask follows a chain of openings

**Amends:** ADR-0002 (`docs/architecture/adr-0002-rendering-path.md`), Decision 12, "Lights stay in
their rooms by light layers": the bullets "A light's mask", "Known limits not measured" and "When
two rooms may share a layer"; Validation Criterion 15.
**Ruled by:** the lead, 2026-12-14 (the owner auto-approves). Recorded by `technical-director`.
**In effect:** from 2026-12-14. Where ADR-0002's lines differ, this amendment governs. ADR-0002's
own Status is not changed by this file; the lead links it from ADR-0002.

## Before

A light's mask went one step: the layer of the light's room plus the layer of every room joined to
that room by an opening within the light's reach. A light's pool was therefore cut hard at the far
door of the joined room. ADR-0002 measured that cut at 1.8 in 255 on llvmpipe (Decision 12, Known
limits not measured; Validation Criterion 15; real-card kit, finding 7).

## Finding

Period-rendering story 030's picture suite measured the cut at **12.7 in 255** across the far-door
threshold (B 12.7, D 0.0), with a torch at range = reach = 10 m held at (-2.5, 1, 0), 6.5 m from
the far door at x = 4 (`stamp.txt`, written 2026-12-13T20:51:30, Godot 4.7.2, gl_compatibility,
llvmpipe). That is about seven times the figure the ADR was written on. `art-director` refused to
sign twice (`production/qa/evidence/period-rendering-story-030-light-masks/evidence.md`, Round 2).
Art bible principle 3 says the world's light has no drawn edge; section 2, "The place owns the
light", makes a step of colour at a threshold a fault. The fixture is not the worst case: at the
shipped `room_light_reach_max` of 12 m the step would be larger.

## Decision (the lead's ruling)

**A light's mask is the layer of every room on a chain of openings within its reach.**

1. Start with the light's room (by `room_at` at the light's position, or the light's last room if
   that point is in no room).
2. For each room in the set, test each of its open openings: if the opening's nearest point (on
   its rectangle) is within the light's reach of **the light's own position**, add the room on the
   other side.
3. Walk breadth-first, repeating step 2 from each added room, always against the light's
   position, never against the room the walk came from. Each room is added once.
4. A room that no such chain reaches stays out of the mask. A room with no opening to the light
   within reach on any chain therefore still changes **0 pixels**.

Distances are straight-line, through walls, as in the one-step rule. The walk passes only open
openings, so a door that shuts ends every chain through it (the colouring below still counts every
door as open, so this never changes the layers). A mover still takes the layer of the room it
stands in. `LightPool` sets `omni_range` from the same reach the walk uses.

**Pass condition.** The step in brightness across any door is at most **2 in 255**, measured on the
floor at the threshold with range = reach, at reach **10 m** and at `room_light_reach_max`
**12 m**.

Why it should pass, argued and not run: a door the walk leaves out has its nearest point farther
than the reach from the light, so every floor point just past it is beyond the light's range, where
the engine's omni light gives nothing, and the floor just before it is at the very end of the
falloff. A door the walk includes has no cut at all. Only the retake shows it.

## The layer-sharing rule: it changes

**The R + S rule no longer holds.** Its clause (ii) let rooms X and Z share when, for an opening o of
X into a room P, d(P, Z) ≥ R + S. That rested on one fact of the one-step mask: a light carrying
X's layer without standing in X stands in P, the room across o. Under the chain it can stand in any
room W from which a chain of in-reach openings ends at o. What still holds is that the last link
of the chain is an opening o of X with d(light, o) ≤ R, so the light's room W has d(W, o) ≤ R. The
escape clause must therefore hold for every such W, not only for P.

**Counter-example to the old rule** (worked on paper, not run). R = 10 m, S = 0.5 m. A hall W, 12 m
across, has room Z against its west wall and a vestibule P, 1 m deep, against its east wall, joined
to W by a doorway. Room X lies beyond P, joined to it by opening o in P's east wall. d(P, Z) = 12 m
≥ 10.5, so old (ii) passes and X and Z may share a layer (with d(o, Z) = 13 m and the other clauses
holding). A torch in W, 6 m from its east wall: the W to P doorway is 6 m away and o is 7 m away,
both within 10 m, so the walk adds P and then X, and the torch carries X's layer. It is 6 m from
Z's floor, so it lights Z through the west wall as though Z were in its mask.

**Corrected rule.** Let R, S and d(A, B) be as in ADR-0002. Rooms X and Z may share a layer only if
all three hold:

- (i) d(X, Z) ≥ R + S;
- (ii) for every opening o of X: d(o, Z) ≥ 2R + S, **or every room W with d(W, o) ≤ R has
  d(W, Z) ≥ R + S**;
- (iii) the same with X and Z swapped.

Reason. A light carrying X's layer either stands in X, where (i) keeps it at least R + S from Z's
boxes, or stands in a room W with the chain's last opening o, an opening of X, within R of it. The
light is inside W's plain boxes (`room_at`), so d(W, o) ≤ R and W is one of the rooms (ii) tests.
If d(W, Z) ≥ R + S the light is at least R + S from Z's boxes. Otherwise (ii) gives
d(o, Z) ≥ 2R + S, so the light is at least d(o, Z) − R ≥ R + S from Z's boxes. Either way it is at
least R from everything on Z's layer (the premise on S is unchanged). (iii) does the same for
lights carrying Z's layer. The rule does not depend on how long the chain is, only on its last
link. A light at a point in no box keeps its last room and, as before, is not covered.

Notes on the corrected rule:

- The room P across o has d(P, o) = 0, so it is always among the W tested: the new (ii) is never
  looser than the old one. It can only make more pairs too near, so a place's layer count can rise
  and a place that passed the 18-layer limit may now fail.
- Z itself, if within R of o, fails its own escape (d(Z, Z) = 0) and then fails d(o, Z) ≥ 2R + S,
  so it is too near, as it must be. X within R of o passes its escape by (i), so including or
  excluding X changes nothing.
- **The street example is unchanged.** The open air is within R of every house's door and is 0 from
  every house, so the binding test was already d(o, Z) ≥ 2R + S = 20.5 m: houses share only three
  or more apart, 4 layers in all.
- (i), the premise on S, "No room is special by name" and "every door counted open" stand.

**For place-pipeline story 009 (`PlaceRoomLayers`, `tools/place/bake/room_layers.gd`).** In
`_clear(x, z, ...)`, the escape at line 166 (`between[other][z] >= reach + slack`, with `other` the
room across opening k) becomes: every room w with `from_opening[k][w] <= reach` has
`between[w][z] >= reach + slack`. The `2.0 * reach + slack` test and the rest are unchanged, and
`from_opening` already holds d(o, W) for every room. The class doc comment's statement of (ii)
changes to match. `tests/unit/places/place_rooms_test.gd` gains the counter-example above as a test
(X and Z too near), and the street test keeps 4 layers. The bake's extra work is a count: for
each opening and each Z, one look-up per room within R of the opening.

## Cost at run time

When a light moves, `LightMasks.mask_of` walks breadth-first over openings. The count per moved light:
every room in its mask is visited once, and each open opening of each visited room gets one
point-to-rectangle distance test. Openings tested = the sum, over the rooms in the mask, of their
opening counts; under the one-step rule it was the opening count of the light's own room. Rooms in
the mask are bounded by the rooms with an opening within R of the light, plus its own; with R =
12 m in a dense dungeon that is more than one step reached. Then one `light_cull_mask` write, as
before. Not timed; no frame-time figure is claimed here, and ADR-0013's budget is not changed by
this file.

## What this supersedes in ADR-0002

- **Decision 12, "A light's mask"**: "the layer of its room plus the layer of every room joined to
  that room by an opening within the light's reach" is replaced by the chain above.
- **Decision 12, "Known limits not measured"**: the line that a light's pool is cut hard at the far
  door of the joined room, "since the mask goes one step only", with its 1.8 in 255, is
  **superseded**. The door-shutting part of that bullet stands, read with the chain: a door that
  shuts drops at once every room reached only through it.
- **Decision 12, "When two rooms may share a layer"**: clause (ii) is replaced by the corrected (ii)
  above; the Reason paragraph's "A light in P" case is replaced by the "light in W" case.
- **Validation Criterion 15**: "the cut-off at the joined room's far door" and its "1.8 in 255
  without the cut-off, 0 with it" are replaced by the pass condition above (at most 2 in 255 across
  any door, at reach 10 m and 12 m).

## Consequences

- **The far-door edge is gone by construction.** The art bible's principle 3 is met at doors.
- **The shared-wall leak reaches further.** ADR-0002's "Known limit: the shared wall" now applies to
  every room on the chain: each is lit within reach behind its walls, not only the first joined
  room. `art-director` accepted the leak in Round 2 for one joined room; more of it will show in
  dense places.
- **Story 030's fixture changes meaning.** With the light at (-2.5, 1, 0) and reach 10, D's far door
  is 6.5 m away, so D is now in the mask and lit. `art-director`'s "D still 0 pixels changed"
  (evidence.md, Round 2) holds, in the evidence's own words, only "where it has no opening to the
  light within reach": the 0-pixel check stays on C (joined to none), and on D only with the light
  placed so that D's far door is beyond reach.
- **Layer counts may rise** under the corrected (ii); the remedies in ADR-0002's "More rooms than
  layers" stand.
- M4's figures stand: its three rooms had a layer each, and its room C has no opening on any chain.

## Validation

We will know this was right if:

1. story 030's retaken `light_in_a_far_door_d_dark.png` and `stamp.txt` show the B to D threshold
   step at most 2 in 255 at range = reach = 10 m and at 12 m, with C still 0 pixels changed, and
   `art-director` signs;
2. the doorway flight stays under 0.7 in 255 a frame (no pop as rooms join the chain);
3. story 009's test of the counter-example reports X and Z too near, the street test still gives
   4 layers, and Validation Criterion 24 (two rooms sharing a layer) passes on the corrected rule;
4. no place's bake that passed before fails the 18-layer limit without the bake report naming the
   pairs the corrected (ii) added.
