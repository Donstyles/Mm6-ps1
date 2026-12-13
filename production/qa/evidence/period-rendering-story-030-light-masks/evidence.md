# Story 030 evidence: light masks by room (art-director judgement)

Story: `production/epics/period-rendering/story-030-light-masks-by-room.md`
Rule judged against: `design/art/art-bible.md`, section 2, "Only movers move the shadows" (a light never reaches a room it has no opening to within its reach; into a joined room it can show anywhere within its reach behind the shared wall) and "The place owns the light" (a step of colour that shows where two areas meet is a fault).

## What I looked at

- `light_in_a_doorway_in_reach.png`: top view, light in A at (-4, 1, 0), range 10, reach 10. A and B read as one even falloff across x = -2 with no step at the room line. C is flat black. Builder's figures: A +69.9, B +16.3 in 255, C 0 pixels changed with the light 7 m off. No leak into an unjoined room. Passes.
- `light_in_a_doorway_out_of_reach.png`: light at (-6, 1, 0), range 10, reach 1.5. B 0 pixels changed. The still shows a hard vertical edge at x = -2: A's floor is still lit at the room line and B's is black. This pairing (range 10, reach 1.5) cannot happen in the game, because `LightPool` sets `omni_range` from the same reach the mask uses (`src/render/light_pool.gd`, lines 219 and 247). So the edge is a fixture artefact, not a defect, but the still does not show what the game draws.
- `stamp.txt`: Godot 4.7.2 stable, gl_compatibility, llvmpipe, written 2026-12-13T20:40:28.
- Flight figures (no still, from the story's completion notes and `tests/picture/render_light_through_doorway_picture.gd`): range = reach = 3 m, as the game sets them; largest change of B's mean 1.46 in 255 per sixth-frame sample, at most about 0.24 per frame, under the 0.7 limit. No pop. Passes.
- The fixture (`_build()` in the picture test): floors only. No wall is drawn between A and B, and there is no fourth room behind a far door of B.

## Judgement

- No leak through walls into an unjoined room: met (C 0 pixels).
- No pop through the doorway: met (0.24 per frame, under 0.7).
- The two stills ADR-0002 Validation 15 and the story's second criterion name are not here. There is no shared wall in either still, so the leak behind the wall beside the doorway cannot be seen as the player would see it. There is no far door, so the far-door cut-off, the one place this rule draws a hard line on a floor by design, has not been shown at all. The out-of-reach still shows a hard line, but under a range the game never uses.

## Fix that would let me sign

In `tests/picture/render_light_through_doorway_picture.gd`, with range = reach as `LightPool` sets them:
1. Draw the A/B wall (x = -2, 3 m high) with its 2 m doorway, and retain a still of the light in A with B lit; report B's floor mean behind the wall and through the doorway, in 255.
2. Add a room D joined to B only, by a far door within the light's range of a light in A, with that wall drawn; retain the still; report D's floor changed pixels (expected 0) and the step in 255 between B's floor and D's floor across the far-door threshold.
3. Re-take the out-of-reach still with range = reach = 1.5 (B 0 pixels changed, as now).

SIGNED OFF is given on those three stills and figures.

NOT SIGNED OFF: the leak and far-door stills are missing; retain a still with the A/B wall drawn and a still of a room D behind B's far door (range = reach), reporting D's floor changed pixels and the threshold step in 255.

## Round 2 (2026-12-14)

The builder made the three fixes asked for above. Every figure below comes from `stamp.txt` (rework, written 2026-12-13T20:51:30, Godot 4.7.2 stable, gl_compatibility, llvmpipe).

### What I looked at

- `stamp.txt`: rooms A (x -8..-2), B (x -2..4), D (x 4..10) and C (z 4..10, joined to none). The A/B wall at x = -2 and the B/D wall at x = 4 are drawn, each with a 2 m doorway at z = 0. Walls are drawn grey and unlit. Range = reach, as `LightPool` sets them.
- `light_in_a_doorway_in_reach.png`: light in A at (-4, 1, 0), range = reach = 10. A and B fall off as one pool through the doorway. Both walls show, and D and C are black. Figures: A +69.9, B +16.3; B beside the wall reads +33.1 behind it and +41.5 through the doorway; C 0 pixels changed.
- `light_in_a_far_door_d_dark.png`: light in A at (-2.5, 1, 0), range = reach = 10. B is lit right up to the far wall. D is black, so a straight edge runs across the floor of the far doorway at x = 4. Figures: D 0 pixels changed; across the far-door threshold B reads 12.7 and D 0.0 in 255.
- `light_in_a_doorway_out_of_reach.png`: light at (-6, 1, 0), range = reach = 1.5. A small pool in A, with B and D black. Figures: B 0 and D 0 pixels changed. With range equal to reach the still now shows what the game draws: no edge anywhere.
- Flight through the doorway (range = reach = 3 m): largest change of B's mean 1.46 in 255 per sixth-frame sample, about 0.24 per frame, under the 0.7 limit.

### Judgement

- Leak through the shared wall: accepted. B is lit behind the wall at +33.1 against +41.5 through the doorway. Art bible section 2, "Only movers move the shadows", allows exactly this: a light shows anywhere in a joined room within its reach, behind the shared wall too.
- No leak into an unjoined room: met (C 0 pixels, D 0 pixels).
- No pop through the doorway: met (0.24 per frame, under 0.7).
- Cut-off at the far door: not accepted at this size. The light stops in a straight line on the floor of the far doorway, from 12.7 in 255 to 0.0. ADR-0002 (Known limits; Validation 15) was written on a far-door step of 1.8 in 255. This one is about seven times that. Three parts of the art bible stand against a drawn edge here. Principle 3 says the world's light has no drawn edge, and one sharp surface spends the credibility of the whole picture. Section 2, "The place owns the light", rules that a step of colour where two areas meet at a threshold is a fault. Section 3 makes the threshold the hero shape the eye goes to. A doorway is where the player looks, so this is where the edge would show. Round 1 said I would sign on these stills and figures. They show the cut clearly, and judging that cut was the purpose of the still, so I am not signing.
- This fixture is not the worst case. The shipped `room_light_reach_max` is 12 m. A 12 m torch held at the near doorway would put more light on the far threshold than 12.7.

### Fix that would let me sign

The fix is measured at the far-door threshold, on the floor of the far doorway, with range = reach. Pass condition: the step between B's floor and D's floor is at most 2 in 255, in line with the ADR's 1.8. Measure it with the light at (-2.5, 1, 0) at range 10, and again with the light at the near doorway at range = reach = 12 m (`room_light_reach_max`). D must still change 0 pixels where it has no opening to the light within reach. How to get there (fading a light's pool before a joined room's far door, a second step of mask, or ADR-0002's own mitigation of cutting rooms so a far door lies farther from an opening) is for the technical-director and technical-artist to choose. Choosing the third changes level layout and must go to the creative-director. I need a retaken `light_in_a_far_door_d_dark.png` and both figures in `stamp.txt`.

NOT SIGNED OFF: the far-door cut-off is a 12.7 in 255 drawn edge across the doorway floor; retake light_in_a_far_door_d_dark.png with the B-to-D threshold step at most 2 in 255 at range = reach = 10 and at 12 m (room_light_reach_max), D still 0 pixels changed.
