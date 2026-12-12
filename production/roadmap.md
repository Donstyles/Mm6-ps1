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
5. **Places are written, then baked.** The people who build the levels here work without an
   editor, and the look tests reached the look that way. This becomes the first architecture
   decision of Milestone 1, with its reasons and what it rules out.
6. **The go or no-go on combat stands** (concept, MVP step 1). It is judged on the real combat
   room at Milestone 3. If timing four heroes against tells is not good to play, Pillar 4 is
   reworked before any region is built on it.

## Milestones

| | Milestone | What it holds | It ends when |
|---|---|---|---|
| 0 | Design gate | Independent review of the 13 documents, the fixes, one cross-document check | Every document has passed a review and the cross-check has no open conflict |
| 1 | Technical setup | Architecture and its decisions (how places are made, the picture, how the world loads, what a save can identify), the test rig, the project skeleton, builds | The game starts to a title, the tests run on every push, a build comes out |
| 2 | The walk | One real place made through the real pipeline, with walking, looking, falling, the HUD's frame and the map, and a bed of sound. The mountain grey-box at final scale: the sealed heart in view from the sanctuary, one distant landmark reachable on foot, frame time and memory measured on the reference machine (the concept's MVP step 2) | The owner walks the gorge and the mountain in a build, and the measurements are written down |
| 3 | The fight | The combat room: four heroes and their acts, four creatures, hits, conditions, and everything seen and heard in a fight | The owner fights in a build, on keyboard and on a controller. Go or no-go |
| 4 | The first loop | Two regions joined by a lift and a far-side gate, a rest shrine, a hidden master, a creature too strong to face, saving, one hero's menus, one signature sound and one piece of music. The 16 vertical-slice systems, each designed as it is reached | Thirty to sixty minutes of the real game |
| 5 | The inner fold | The rest of Tier 1: the sanctuary, the third region, two dungeons, two villains, the heart, party creation, the economy, the story. The 16 remaining systems | A finished game of five to eight hours |
| 6 | Release | Polish, performance, options, the store | Tier 1 is out |

Milestone 3 answers the concept's MVP step 1 and Milestone 2 its step 2. They run in that order
because the party must walk before it can fight; the go or no-go on combat still comes before any
region is built on it. Milestone 4 answers steps 3 to 6.

## Where it stands

| Date | Milestone | State |
|---|---|---|
| 2026-12-12 | 0 Design gate | Started. Thirteen reviews running |

## Estimates

These are estimates in working sessions like those of December 2026, not dates.

- Milestone 0: one or two. Milestone 1: two or three. Milestone 2: three to five.
  Milestone 3: six to ten. Milestone 4: ten to fifteen.
- Milestone 5 is not estimated. The concept's figure for Tier 1 was 10 to 24 months at low
  confidence, and no pace has been measured on built work. It is estimated when Milestone 3
  ends, from the pace of Milestones 2 and 3.

## Open, and whose it is

- **Models of creatures and props.** The concept leaves the 3D art source open. A model
  generation service is connected to the agents' environment and has not been used. Milestone 1
  decides the route and Milestone 3 times three creatures through it. Owner may overrule.
- **How the owner runs a build.** Which machine the owner plays on is not known. Milestone 1
  produces builds for Windows, Linux and macOS if the export templates can be fetched.
- **The owner's eye is still owed** on the gorge pictures, the redrawn map, and the decisions
  listed for each document under Next Steps in `design/gdd/systems-index.md`.
