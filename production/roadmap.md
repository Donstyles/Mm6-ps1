# Roadmap: The Folded Kingdom (working title)

Decided 2026-12-12. The owner's word, verbatim: "You decide on the approach. I want a full
solid game." The agent team decided what follows; the owner overrules any of it.

## What is being built

The first finished game is the concept's Tier 1, "the inner fold": the sanctuary and three
regions in complete loops, two dungeons, two villains, five creature skeletons and the sealed
heart reachable. About five to eight hours, with every system present. Tiers 2 and 3 add regions
to a game that is already finished (`design/gdd/game-concept.md`, Scope Tiers).

## How it is built

1. **Nothing after the look tests is thrown away.** Every milestone below is built in the game
   proper (`src/`), under tests. The concept's grey-box proofs are built as the first real
   pieces: the combat room is a real room, the two-region loop is the first two regions.
2. **Every milestone ends in a build the owner can run** and in pictures. The owner's part is
   to look, play and say what is wrong.
3. **Design is written just before it is built.** Thirteen documents exist, which is what a
   fight needs. The other 34 are each written when their milestone reaches them, not ahead.
4. **The agent team runs the reviews and the gates.** Each document is read by a reviewer that
   did not write it, at the lean depth (one reviewer per document, no panel of specialists).
   The team fixes what is found and records what it accepted. Nothing waits on the owner
   starting a session.
5. **Places are laid out by hand, built by script, then baked.** The owner objected on
   2026-12-12 that places written only as scripts leave them unable to give input, place by hand
   or designate spots. That is right, and the decision changed the same day. Where things stand
   is a layout the owner can edit by hand: in the Godot editor, from inside the game with a
   marking key, or by pointing at a gridded map. What the ground and the masonry are made of
   stays a script, because the agents who build them cannot work an editor and the look tests
   reached the look that way. The record is `docs/architecture/adr-0001-how-places-are-made.md`
   (Proposed).
6. **The go or no-go on combat stands** (concept, MVP step 1). It is judged on the real combat
   room at Milestone 3. If timing four heroes against tells is not good to play, Pillar 4 is
   reworked before any region is built on it.

## Milestones

| | Milestone | What it holds | It ends when |
|---|---|---|---|
| 0 | Design gate | Independent review of the 13 documents, the fixes, one cross-document check | Every document has passed a review and the cross-check has no open conflict |
| 1 | Technical setup | Architecture and its decisions (how places are made, the picture and its lights, what a save can identify, collision and paths, input, sound, and the budgets for frame time and memory), the test rig, the project skeleton, builds. One real creature shown to the owner with its warning move, its shadow, a spell's light and a hit effect, before the rendering decision is accepted. The art bible brought into one text and signed off | The game starts to a title, the tests run on every push, a build comes out, the owner has seen the creature, and every decision record is accepted |
| 2 | The walk | The decision on how the world loads, made with system 3's document and proved on the mountain grey-box (the systems index puts it there). One real place made through the real pipeline, with its layout, the marking mode and the gridded map (the owner's three ways to place and point), and with walking, looking, falling, the HUD's frame and the map, and a bed of sound. The mountain grey-box at final scale: the sealed heart in view from the sanctuary, one distant landmark reachable on foot, frame time and memory measured on the reference machine (the concept's MVP step 2) | The owner walks the gorge and the mountain in a build, moves a landmark and places a thing by hand, and the measurements are written down |
| 3 | The fight | The combat room: four heroes and their acts, four creatures, hits, conditions, and everything seen and heard in a fight | The owner fights in a build, on keyboard and on a controller. Go or no-go |
| 4 | The first loop | Two regions joined by a lift and a far-side gate, a rest shrine, a hidden master, a creature too strong to face, saving, one hero's menus, one signature sound and one piece of music. The 16 vertical-slice systems, each designed as it is reached | Thirty to sixty minutes of the real game |
| 5 | The inner fold | The rest of Tier 1: the sanctuary, the third region, two dungeons, two villains, the heart, party creation, the economy, the story. The 16 remaining systems | A finished game of five to eight hours |
| 6 | Release | Polish, performance, options, and putting the game on a store. Store features (system 44) stay in the full vision unless the owner promotes them | Tier 1 is out |

Milestone 3 answers the concept's MVP step 1 and Milestone 2 its step 2. They run in that order
because the party must walk before it can fight; the go or no-go on combat still comes before any
region is built on it. Milestone 4 answers steps 3 to 6.

## Where each pillar is first tested

The thirteen documents describe a fight, so pillars 1 and 3 are in no document yet. Each pillar
has a milestone where a build first puts it in front of the owner:

| Pillar | First tested | By what |
|---|---|---|
| 1 One Place, Folded | Milestone 2 (the long sight), Milestone 4 (the folding) | The sealed heart seen from the sanctuary and a far landmark walked to; then two regions joined by a lift and a far-side gate |
| 2 Danger Is the Only Gate | Milestone 3, then Milestone 4 | Creatures that can be read and survived; then a creature too strong to face, standing on an open road |
| 3 Earned by Finding | Milestone 4 | A hidden master and the first finds |
| 4 Free Feet, Four Committed Hands | Milestone 3 | The combat room, on keyboard and on a controller. Go or no-go |
| 5 A 1999 Showpiece | Milestone 1 (one creature), Milestone 2 (a place), Milestone 3 (a fight) | The creature shown to the owner; the gorge and the mountain; everything seen and heard in a fight |

If Milestone 3's answer is no-go, pillar 4 is reworked before Milestone 4. If Milestone 2's
measurements say the mountain cannot be shown at final scale, pillar 1's long sight is thought
again before any region is built. If Milestone 4's hidden master and first finds do not feel
earned, pillar 3's rewards are reworked on that slice before the inner fold is built on them.

## Where it stands

| Date | Milestone | State |
|---|---|---|
| 2026-12-12 | 0 Design gate | The first gate (the concept into systems design) is judged: PASS, with all four directors READY (`production/gate-checks/gate-systems-design-2026-12-12.md`). The second gate (systems design into technical setup) is judged: CONCERNS, nothing blocking (`production/gate-checks/gate-technical-setup-2026-12-12.md`). The creative director and the technical director READY; the art director CONCERNS, with three things carried forward and nothing to fix now (no creature is approved yet; the owner's answers are open; the art bible is brought into one text in Milestone 1); the producer CONCERNS, with the one thing to do first done (the last review stamps committed) and two carried (Milestone 1's estimate looks optimistic; the architecture document was still in review). The project advanced to Technical Setup on that verdict. The skill asks for the owner's own yes to advance on concerns; the owner was not asked, and the agents accepted the six carried risks under the owner's standing instruction not to ask. They are listed for the owner on `production/decisions-for-the-owner.md`, who can undo the advance. Each of the fourteen documents (the concept and thirteen systems) was read by a reviewer who did not write it: a first review, a second on the revised text, a closing check, and then short confirming checks of each later round of fixes, which read what had changed and not the whole document again. Every last verdict is APPROVED with nothing blocking. All the documents were checked against each other four times. The third check, on the fixes made at the gate, found five contradictions that the single-document checks had passed (ruling R91). The fourth, after rulings R92 and R93, found one more that blocked and seven smaller ones (rulings R94 and R95), and ended PASS (`design/gdd/gdd-cross-review-2026-12-12.md`). One more disagreement was found afterwards by an engine test and not by any check (the party's body had two shapes; ruling R96 makes it a plain cylinder). Rulings R1 to R96 record every decision made on the way (`design/gdd/reviews/cross-document-rulings-2026-12-12.md`), and the registry of shared figures holds 411 entries with no conflict. What the owner may strike is on one page: `production/decisions-for-the-owner.md` |
| 2026-12-12 | 1 Technical setup | Begun early. Done: the test rig and its CI run, which now takes tests that wait for frames and checks itself (17 tests); export templates fetched for Windows, Linux and macOS. Three decision records are written and Proposed, none accepted. ADR-0001 (how places are made): a hand-editable layout and a script, revised after the owner's objection and two reviews. ADR-0002 (the rendering path), in its third form after the owner ruled that the party carries a light, that spells and shots cast light and that creatures' shadows are wide and soft: the Compatibility renderer, the party's light and up to six effect lights with no shadows of their own, movers' shadows from the sun with a soft edge. Four engine tests back it, the fourth joining every part in one scene; the technical director found the third form fit to stay Proposed. One more measurement then changed how a cave keeps its own dark haze: the first way stopped working past 255 objects, so the colour is now baked into the place's meshes and passes from day to dark over 4 m inside the mouth; the technical director is confirming that change. ADR-0003 (what a save can identify): backed by a test of 79 checks; a fourth review asked for one more rule (what happens to older saves when a field becomes one a save must have), now being written. The architecture document (`docs/architecture/architecture.md`: layers, one frame order, how systems talk, data, saving) was revised after the technical director and the lead programmer each found blocking points (6 and 5); a test of the physics engine has since answered its one open question (a place's geometry answers in the same frame it is added, under the Jolt engine on the main thread), and their second looks follow. The accessibility requirements, the interface pattern library and the HUD's interface spec are written, reviewed, revised and all three APPROVED (`design/accessibility-requirements.md`, `design/ux/`). A first creature was taken through the model service: it stands, walks and winds up, and is not yet fit to show. Still to do: one pass on ADR-0001 with what the other two records and the architecture ask of it, saying what it assumes of systems 3, 26 and 27; eleven more records (frame order and clocks; state and how a system gets what it needs; events; data and text; scenes and loading; input; collision, bodies and paths; the interface layer; sound; budgets, naming the machine they are measured on; how a figure takes baked light), the first seven before any code; the creature for the owner; the art bible in one text; the project skeleton; the first build. Nothing has been run on a real graphics card or on the owner's machine |
| 2026-12-13 | 1 Technical setup | Seventeen decision records are written. Each was reviewed by the technical director, and all were then read together as one set: they fit (APPROVE, eight wording faults fixed). The architecture review ended CONCERNS (`docs/architecture/architecture-review-2026-12-13.md`): each of the 270 technical requirements of the thirteen design documents has a written decision, with no gap and no open conflict, but no record is accepted. Acceptance needs the owner's own word, and the technical director would not take the owner's standing leave as that word (`docs/architecture/acceptance-decision-2026-12-13.md`). Fourteen records are ready for it. The rendering record (ADR-0002) waits for the creature shown to the owner and a run on a real graphics card; the records for places (ADR-0001) and saves (ADR-0003) follow it by their own terms. Done besides: the architecture document (version 6), the registry of requirement ids (270), the traceability index, 33 review rulings and design ruling R99 (14 points, the thirteen design documents re-stamped). Still to do: the creature for the owner; the registry of architectural stances; the list of coding rules drawn from the records (it needs accepted records); the project's settings and skeleton; the first build; the benchmark on a real machine. Nothing has been run on a real graphics card or on the owner's machine |
| 2026-12-13, later | 1 Technical setup | The creature for the owner is made and ready to be shown: a clip of 16 seconds and four stills (`prototypes/owners-look-spike/`), the Needlejaw in a torchlit corridor and a sunlit court with its warning move, its shadow, a spell's light, a hit and its death. The art director judged it three times and found the last state fit to show after two small fixes, both made. What the test measured went into the design as ruling R100 (nine points: how a burst's light comes on and where it stands, soft cards, pieces at every distance; proposed and waiting for the owner, the carried light giving way to the sun and a floor on how dark a figure's skin may be), checked by an independent reviewer (NEEDS REVISION, then APPROVED), with the thirteen design documents re-stamped and the registry at 415 entries. Four records follow it (ADR-0001, ADR-0002, ADR-0004, ADR-0013; the technical director read the changes three times), and all seventeen stay Proposed. The measuring program for a real graphics card is built for Windows, Linux and macOS by a workflow and waits for the owner to run it; it has only ever run on software drawing, and its Windows and macOS builds have never been started by anyone. Still to do: the owner's word on the look, the run on a real card, and the owner's "accept the fourteen"; then the list of coding rules, the project's settings and skeleton, the first build and the benchmark. The art bible is not changed by R100: its two proposed additions wait for the owner's yes |
| 2026-12-13, later still | 1 Technical setup | The owner turned the creature down, verbatim: "The creature looks like shit. Probably have to do a different pipeline for animated characters or creatures." The rendering record's first condition is not met. The rejected part is the creature (a model service's mesh cut to 584 triangles and a 128 px skin flattened to 14 tones); a new route for creatures is tried before anything else is built on figures |
| 2026-12-13, on the owner's PC | 1 Technical setup | The owner ran the measuring program on their own Windows PC (an NVIDIA GeForce RTX 4070 SUPER): all 20 measures ran, 16 PASS, 0 FAIL, 4 recording figures only. The rendering record's second condition (a run on a real graphics card) is met and its figures are in its Last Verified; its first condition, a creature the owner does not turn down, is still open, so it stays Proposed. The costs are a few hundredths of a millisecond each on that card, which says nothing yet about the reference laptop |
| 2026-12-13, evening | 1 Technical setup | The new creature route: the owner turned down sprites, liked the stepped animation (held poses at 11 a second with a slight stutter), called the painted skin "mush" and then "comic like" up close. Three moody skins were made with no paid service call; the owner picked B (`prototypes/creature-route-spike/shots/for_owner_moody.jpg`). The rendering record's first condition stays open until the owner sees that creature with its warning move, shadow, a spell's light and a hit together |

## Estimates

These are estimates in working sessions like those of December 2026, not dates.

- Milestone 0: one or two. Milestone 1: four to six (it read two or three until 2026-12-12,
  when its row grew to eleven more decision records, the creature for the owner and the art
  bible). Milestone 2: three to five.
  Milestone 3: six to ten. Milestone 4: ten to fifteen.
- Milestone 5 is not estimated. The concept's figure for Tier 1 was 10 to 24 months at low
  confidence, and no pace has been measured on built work. It is estimated when Milestone 3
  ends, from the pace of Milestones 2 and 3.

## Open, and whose it is

- **Models of creatures and props.** The concept leaves the 3D art source open. A model
  generation service is connected to the agents' environment. On 2026-12-12 one creature was
  taken through it for 66 of 1,643 credits (`prototypes/figure-route-spike/`): a picture first,
  then a mesh from the picture, then the service's rig and walk; the agents' own scripts cut it
  to the art bible's limits; every attack, flinch and death is posed by hand in data, because
  the service's stock moves do not fit. It is rough: no shadow yet, a weak outline from the
  front, no teeth. Milestone 1 writes the route down as a decision and brings this creature up
  to the look test; Milestone 3 times three creatures through it. Owner may overrule.
- **How the owner runs a build.** Which machine the owner plays on is not known. Milestone 1
  produces builds for Windows, Linux and macOS; the export templates are fetched. Placing by
  hand needs more than a build: the editor way needs the project and Godot on the owner's
  machine, and both the editor way and the marking mode need the changed file to come back to
  the repository. Neither has been tried. Until it is settled, the gridded map is the way in:
  it needs nothing but a picture.
- **The owner's eye is still owed** on the decisions the agents made without asking. They are
  on one page, `production/decisions-for-the-owner.md`: five things wait for an answer (the
  shadow's softness, the torch pictures, the gorge pictures, the redrawn map, whether a hero can
  die) and the rest stand unless the owner strikes them. One thing waits for the owner's own
  word and not for silence: the creature shown in Milestone 1, because the owner has turned
  down three first looks. It is ready since 2026-12-13 (`prototypes/owners-look-spike/`). The other questions do not hold a milestone; the choice in use
  stands until the owner says otherwise.
- **The art bible is a draft with two amendments.** It is brought into one text and signed off
  by the art director in Milestone 1, before the gate into pre-production. The three things the
  art director's look at the gate found were written into it on 2026-12-12 (ruling R80's rule on
  width; the carried light and the shadow's edge as decided; the defeat screen's close, smooth
  and never dithered). Two more are the art director's for later: the `battered` and
  `down` portraits show cuts and bruises while the fight draws no blood (the portraits are the
  owner's own direction, so they stand; the rule on blood is on the owner's page); and Tobin's
  `ailing` face reads close to his resting face at plate size, to be checked in the HUD's frame
  at Milestone 2.
- **Three systems that the decision records lean on have no document yet:** 3 World structure
  and area loading, 26 the world's lasting state, 27 Saving. Each record says what it assumes
  of them; their documents are written at Milestones 2 and 4 and the records are read again
  then.
