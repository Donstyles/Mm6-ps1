# Game Concept: The Folded Kingdom (working title)

*Created: 2026-12-07*
*Status: Draft*

> **Creative Director Review (CD-PILLARS)**: REVISED 2026-12-07 — returned CONCERNS; all four requested changes applied. Pillar 5 was reworded again afterwards at the owner's direction (1999 limits per object, modern scene scale). The creative director looked at that wording on 2026-12-12: verdict CONCERNS, with four fixes, all applied (ruling R81 in `design/gdd/reviews/cross-document-rulings-2026-12-12.md`).
> **Art Director Review (AD-CONCEPT-VISUAL)**: STRONG 2026-12-07 — the art director recommended a different direction (Cut-Paper Mountain); the owner chose Moss and Mortar. Mitigations for its rated weaknesses are recorded under Visual Identity Anchor.
> **Technical Director Review (TD-FEASIBILITY)**: CONCERNS (accepted) 2026-12-07 — engine-specific feasibility NOT ASSESSED at the time, because no engine was chosen. Since then Godot 4.7.2 is chosen (`project.yaml`); feasibility is assessed for rendering only (look-test room); combat feel, saves and loading are not yet assessed.
> **Producer Review (PR-SCOPE)**: OPTIMISTIC 2026-12-07 — adjustments applied (owner playtest time, tier structure, MVP order). Estimates are uncalibrated.

---

## Elevator Pitch

> It's a first-person party RPG where you lead four heroes through a mountain
> kingdom built as one interlocking knot, kicking open shortcut after shortcut
> on the way to its sealed heart.

In the owner's words: "an original first-person, party based, open world fantasy
RPG developed by a AAA game studio in 1999 ... Low poly. PlayStation or n64 3d
graphics."

---

## Core Identity

| Aspect | Detail |
| ---- | ---- |
| **Genre** | First-person party RPG; open-world action RPG with an interlocked world |
| **Platform** | PC (Steam / Epic), mouse and keyboard plus controller |
| **Target Audience** | Explorers who want a dense handcrafted world to learn by heart; see Target Player Profile |
| **Player Count** | Single-player |
| **Session Length** | 30 minutes to 2 hours (the session-level loop below) |
| **Monetization** | None yet (project goal: hobby) |
| **Estimated Scope** | Large (30-60+ months to the full vision, AI agent team directed by one owner; smallest shippable tier 10-24 months). Producer's first estimate; superseded by `production/roadmap.md` for planning, which re-estimates when its Milestone 3 ends. |
| **Comparable Titles** | Might and Magic VI, Dark Souls, The Legend of Zelda: Ocarina of Time. Sales and audience: not researched. |

---

## Core Fantasy

Holding an entire handcrafted land in your head, and realising the tower you see
from the valley is where you will stand ten hours later.

You are four people you chose, walking into a kingdom nobody will explain to you.
Every road is open, most of them will kill you today, and each one you survive
ends by opening a way home. The reward is not a number going up; it is the moment
a place that once ended your journey becomes a path you stroll through.

---

## Unique Hook

It's like a late-90s first-person party RPG, AND ALSO the open world is a single
dense place folded on itself: lifts, gates barred from the far side and broken
bridges tie every region back to one sanctuary, and the sealed heart of the
kingdom is visible from that sanctuary on day one.

Why this hook and not another: density comes from layout rather than acreage, so
a world small enough to build can still feel endless. Alternatives considered
and set aside during brainstorming: discovery as currency in a map-making game
(The Cartographers' Charter), a keep rebuilt from loot and defended in sieges
(Marchwarden), seven theatrical tyrants each with a song (Court of Masques),
skill teachers as the plot (The Last Masters), and a combat-first design (Four
Against the Dusk). The theatrical tone and the four-hero party survive from
those as Pillars 5 and 4.

---

## Player Experience Analysis (MDA Framework)

### Target Aesthetics (What the player FEELS)

| Aesthetic | Priority | How We Deliver It |
| ---- | ---- | ---- |
| **Sensation** (sensory pleasure) | 5 | Period look with modern scene scale; a signature sound for every place and villain; the thud of a committed blow landing |
| **Fantasy** (make-believe, role-playing) | 4 | A party of four you chose and built; a kingdom with its own names and history |
| **Narrative** (drama, story arc) | 3 | Told by places, masters and staged villains, in whatever order the player arrives; no quest log leading the way. A journal records what the party has seen and been told; it is "a record, not a guide" (owner, 2026-12-08) |
| **Challenge** (obstacle course, mastery) | 2 | No enemy scaling; readable but lethal enemies; four separately timed heroes |
| **Fellowship** (social connection) | N/A | Single-player |
| **Discovery** (exploration, secrets) | 1 | One interlocked world; shortcuts, hidden masters, relics; landmarks you see long before you reach them |
| **Expression** (self-expression, creativity) | 6 | Party composition and which masters' teachings each hero takes |
| **Submission** (relaxation, comfort zone) | N/A | The sanctuary is a rest between pushes, not a mode of play |

### Key Dynamics (Emergent player behaviors)

- Players build a mental map and predict connections ("that barred gate must come out by the mill").
- Players probe a road, read that it is too dangerous, retreat, and try another.
- Players return to an old danger once stronger, and enjoy the reversal.
- Players plan party builds around the masters they have found so far.
- Players learn each enemy's tells and sequence four heroes' actions against them.

### Core Mechanics (Systems we build)

1. **The folded world.** One interconnected kingdom: regions joined by passages and physical shortcuts (lifts, far-side gates, bridges) around a central sanctuary, each loaded as the party reaches it.
2. **Four committed hands.** Real-time first-person combat where the party moves as one body and each hero's attack or spell is a separate act with wind-up and recovery.
3. **Progression by finding.** Skills taught by masters hidden in the world, placed relics and spells; nothing scales to the party.
4. **Rest shrines.** Resting restores the party and resets enemies that are not permanently dealt with.
5. **The sanctuary.** The place to train, trade and resupply, which fills with the people you find.
6. **Staged entrances.** Every place and villain is introduced with a composed moment and a signature sound.

---

## Player Motivation Profile

### Primary Psychological Needs Served

| Need | How This Game Satisfies It | Strength |
| ---- | ---- | ---- |
| **Autonomy** (freedom, meaningful choice) | Every road is open from the first minute; the party is the player's own design | Core |
| **Competence** (mastery, skill growth) | Places that killed you become routes; each shortcut is proof; enemy tells are learned | Core |
| **Relatedness** (connection, belonging) | The party as your people; the sanctuary filling up; villains who know you are coming | Supporting |

### Player Type Appeal (Bartle Taxonomy)

- [x] **Achievers** (goal completion, collection, progression) — How: mastery tiers from masters, every shortcut opened, the sealed heart as a visible final goal.
- [x] **Explorers** (discovery, understanding systems, finding secrets) — How: the primary audience; the whole game is learning one place by heart.
- [ ] **Socializers** (relationships, cooperation, community) — How: not served; single-player.
- [ ] **Killers/Competitors** (domination, PvP, leaderboards) — How: not served.

In Quantic Foundry's terms the lead motivations are Discovery and Fantasy, with
Challenge second.

### Flow State Design

- **Onboarding curve**: The game opens in the sanctuary with the sealed heart in view. The gentlest road shows a gate barred from the far side within minutes, and the first shortcut opens within the first session. A clearly too-strong monster is visible early on another road, to teach that danger is the gate.
- **Difficulty scaling**: None by level. The player sets difficulty by choosing a road; danger grows with distance and depth from the sanctuary.
- **Feedback clarity**: Shortcuts opened, masters found, and old dangers that have become easy.
- **Recovery from failure**: The party returns to the last rest shrine. What dying costs is not decided yet (see Open Questions); it is settled in system 15 Rest shrines, defeat and return, with the amounts owned by system 24, because it is what prices the player's nerve.

---

## Core Loop

### Moment-to-Moment (30 seconds)
Read the space, pick your ground, and strafe around a pack while timing each
hero's committed swing or spell against the enemy's tells. Movement is always
free; damage has to be earned. The owner asked for a blend of deliberate, weighty
combat and fast free-flowing skirmish, and this is that blend: quick feet, heavy
hands.

### Short-Term (5-15 minutes)
Push from a known safe point into unknown ground while health, mana and supplies
drain. The pull is "one more corner": a tower through the trees, a gate barred
from the far side. The choices are which road, what to spend, and when to turn
back.

### Session-Level (30-120 minutes)
Leave the sanctuary, choose a road, press on until a shortcut opens or a rest
shrine is reached, then return to train, sell and resupply. Natural stopping
points are the shortcut kicked open, the new shrine, and the trip home. The
reason to come back is the place you saw and could not reach, or the road that
was too dangerous today.

### Long-Term Progression
The party grows through skills taught by masters hidden across the kingdom, plus
gear and spells found in the world. Because nothing scales, getting stronger
means more of the map becomes survivable. The long-term goal is the sealed heart;
it opens with things found out in the world, not with story flags, and the game
is done when the party stands inside it.

### Retention Hooks
- **Curiosity**: Landmarks seen but not reached; gates seen from the wrong side; roads abandoned as too dangerous.
- **Investment**: A party built by hand; a web of opened shortcuts; a sanctuary that has filled up.
- **Social**: None in the game.
- **Mastery**: Enemies and villains to learn; old dangers to overturn.

---

## Game Pillars

### Pillar 1: One Place, Folded
The kingdom is one interconnected handcrafted place that loops back on itself,
and anything you can see, you can eventually stand on.

*Owner's clarification (2026-12-08)*: "doesn't have to be one continuous map.
It's more about it being interconnected. Doenst have to load the whole kingdom
at once that would be nuts. Think dark souls 1 or ocarina of time." Regions are
separate areas joined by passages and shortcuts and loaded as needed. Whether a
crossing is seamless or a short load is decided with the World structure and
area loading design (`design/gdd/systems-index.md`, system 3).

*Design test*: If we're debating a new standalone area or a new connection
between existing ones, this pillar picks the connection. If we're debating a
skybox backdrop or a real, reachable landmark, it picks the landmark.

*Owner's clarification*: Not every region has to be visible from the sanctuary.
Enclosed regions such as catacombs or a deep wood cannot be looked into from
outside. What is hidden is not promised; what is shown is.

### Pillar 2: Danger Is the Only Gate
Every road is open from the first minute. No door but the sealed heart ever keeps you from new ground;
one-way gates only shorten roads you could already walk. Only the party's
strength and the player's nerve decide where they go.

*The one lock*: the sealed heart is the single sanctioned lock. It opens with
things found out in the world, never with a key from a story flag, and no other
door or key keeps the party from ground. A villain's arena never traps the party
as a way to keep it from ground (systems index, Creative Director Note, Alpha;
system 21 The sealed heart says how and why).

*Design test*: If we're debating a locked door or a monster too strong for now,
this pillar picks the monster, and that monster must read as too strong before
it is fought.

### Pillar 3: Earned by Finding
Power comes mainly from what you discover (teachers, relics, shortcuts); fighting
may sustain the party but never beats exploring as the way to grow.

*Design test*: If we're debating experience from repeat kills or a reward placed
in the world, this pillar picks the placed reward. There must always be another
road to try.

### Pillar 4: Free Feet, Four Committed Hands
The party moves as one body and can always reposition; each hero's attack or
spell is a separate, committed, timeable act with a price if mistimed.

*Design test*: If we're debating a quick safe attack or a slower one that can be
punished, this pillar picks the one that can be punished. If we're debating
whether one press makes the whole party act or one hero act, it picks one hero.

*Owner's decision (2026-12-08)*: "Attacking or using a spell switches to the
next ready character. I say attack and quick spell are the right shoulder
Buttons." Attack and quick spell act through the hero who is up; after the act
the next ready hero is up. The player can step to or pick another ready hero,
"but unready Heroes can't be picked that way". This replaces the earlier test
line, which picked a separate button for each hero
(`design/gdd/input-and-bindings.md`).

### Pillar 5: A 1999 Showpiece
Every place and villain gets an entrance, a signature sound and a moment. Each
object is built to 1999 limits (polygons, texture size); the number of objects,
effects and moving things on screen is not limited. An effect's card or piece is
held to the same limits as any object. How many there are, how they blend and
the light they carry belong to the scene, and may be modern. The limits are
given as numbers in the art bible's "## 8. Asset Standards"
(`design/art/art-bible.md`).

*Design test*: If we're debating more detail or better staging, this pillar
picks staging. For a single object, a period technique beats a modern one. For
scene scale, effects, dynamics and usability, modern is fine; usability always
respects the player's time.

### Intended tensions
- Pillar 2 lets the player wander into death; Pillar 3 rewards wandering.
- Pillar 5 builds each object to 1999 limits, while the number of objects, the effects and the light are not limited. So a scene can outgrow the look its objects promise, and staging has to hold them together as one picture.
- Pillar 1 wants long sightlines; the chosen art direction and period haze hide them.
- Pillar 2's any-order roads work against staged story beats, which must land whichever way the player arrives.

### Anti-Pillars (What This Game Is NOT)

- **NOT enemy scaling**: it would compromise Danger Is the Only Gate.
- **NOT locked doors or key gates**: it would compromise Danger Is the Only Gate. The sealed heart is the one sanctioned lock (Pillar 2).
- **NOT quest markers or free fast travel**: it would compromise One Place, Folded. Getting around quickly comes from shortcuts the player has physically opened.
- **NOT procedural or filler regions**: it would compromise One Place, Folded.
- **NOT respawn farming as the best way to grow**: it would compromise Earned by Finding.
- **NOT turn-based or pause-and-queue party combat**: it would compromise Free Feet, Four Committed Hands. Fights are always real time.
- **NOT one avatar with followers**: the party the player built is the protagonist.
- **NOT normal maps or high-resolution textures**: it would compromise A 1999 Showpiece. Dynamic shadows, lights that move (the owner's ruling of 2026-12-12: "Spells and projectiles need to be able to cast dynamic light.") and modern scene scale are the allowed exceptions.
- **NOT any name, place, character or map from an existing game**: this is an original work, and that binds every department.

---

## Visual Identity Anchor

**Direction: Moss and Mortar**

**Visual rule**: Everything built is losing to everything growing; read who holds
a place by what grows on it.

**Supporting principles**

1. **Growth tells history; upkeep tells danger.** Overgrowth means long abandoned, which is where finds lie. Scrubbed stone, fresh timber and trampled ground mean something holds this place.
   *Design test*: If we're debating a sign or marker or a change in what grows, pick the growth.
2. **The fold breaks the canopy.** Landmarks rise above the treeline as real, reachable geometry. Every wood breaks onto an overlook where the mountain reads in haze bands. A monster that bars a road stands in a clearing or a gap, so it reads before the fight.
   *Design test*: If we're debating a denser wood or a sightline to a landmark, pick the sightline.
3. **One fictional 1999 machine, fenced.** Small textures that the machine smooths; stable geometry, correct texture perspective and smooth haze; shapes that are crude, not geometric. Each object keeps a period budget; scenes may hold modern numbers of objects, effects and moving things. (Rewritten 2026-12-10: it first read "hard unfiltered texels and dither". See the rendering rules below.)
   *Design test*: If we're debating more detail on one object or more objects and better staging, pick the objects and the staging.

**Colour philosophy**: Naturalistic greens, ochres and lichen greys, with season
as each region's identity (a spring wood, an autumn wood, a winter pass). No
colour is reserved for anything: on 2026-12-08 the owner ruled that the sealed
heart does not have to be visually distinct, so its look is open (art bible,
Section 1). No meaning is carried by hue alone.

**Mood**: Hushed, damp and intimate, like a garden gone wild; wonder at small
scale, such as a shrine in a birch wood.

**Rendering rules chosen by the owner**
- The machine smooths (owner's decisions, 2026-12-08 and 2026-12-10). The owner first chose a hybrid machine with PlayStation-side hard texels and dither. The look-test room was built that way and the owner rejected it: "You overdid it with the low poly and pixelatedness. The references are not geometric, just crudely modelled. And textures are mushy rather than pixelated". World textures are now small photo-sourced tiles read with filtering, the picture is smoothed, haze is smooth, shapes are crude but not faceted, and nothing built is a single sheet ("No infinitely thin roof planes please. Also well doenst have a shaft."). Still standing from the first choice: stable geometry, correct texture perspective, no vertex wobble or texture warp. The full record is the amendment at the head of the art bible.
- Fidelity: 1999 detail and textures per object; modern limits on drawn objects, effects and dynamics.
- Dynamic shadows: cast by moving things only (characters, creatures, moving machinery). The world's own shadows are baked.
- The world's baked light is soft, as in the owner's reference images (owner's decision, 2026-12-08): gentle shading that is darkest in recesses and where things meet the ground, with no shadow designed as a hard-edged shape. This replaces the art director's earlier rule of a hard edge and one flat tone per region.
- Still standing from the art director: characters do not shadow themselves; fog covers shadows at distance. A mover's own cast shadow is soft, with a wide edge (the owner's ruling of 2026-12-12: "Mushy wide shadows sounds better."). No light other than the sun casts a shadow. The figures are in `docs/architecture/adr-0002-rendering-path.md`. A thing thinner than 0.15 m, such as an arrow in flight, throws no shadow (ruling R80).
- Screen layout (owner's decision, 2026-12-08): the 3D picture fills the screen with no fixed viewport; four hero portraits with health bars sit at the bottom, a map most likely in the top right, with trims and buttons, and no full opaque bands (art bible, Section 7).

**Starting figures** (from the look-test room for the world; the art director's
first feel for figures): an internal picture of 960 by 540, multisampled and
upscaled with smoothing; world tiles of 128 or 256 px across two to four metres;
roughly 300-600 triangles for creatures and 800-1,500 for villains, which no
figure has yet tested. Environment triangle budgets are suspended until measured
again (art bible, amendment of 2026-12-10). The earlier figures were about 360
lines unsmoothed and 64 px tiles; the owner rejected the room built to them.

**World rules that follow from the pillars**
- Landmarks are real geometry in their true place, never painted into the sky.
- Gates are grilles, not slabs: a one-way gate shows the ground beyond and the bar on its far side, so it reads as a promise and never as a lock.
- Shortcut hardware shares one material and shape signature across the kingdom.
- Entrances play once; roads are re-walked many times and nothing staged may hold the player on a return visit.
- Mood attaches to place, never to story progress, because roads can be walked in any order.

**References**: Ten world images supplied by the owner are in `references/`.
They guide mood and composition (a path leading to a threshold; a landmark in
haze; mossy stone; one atmospheric hue per scene), and by the owner's decision
of 2026-12-08 they are also the standard for the world's baked light. Three of
the first six exceed a 1999 per-object budget. None of their layouts or assets
are to be reproduced. Nothing in them anchors characters, creatures, villains or
night.

A further 21 interface screenshots of an existing game, supplied by the owner on
2026-12-08, are in `references/interface/`. They are a reference for the
character of the lettering and for how menus are organised. Nothing in them is
reproduced: this game's screen, pictures, names, terms and typefaces are its own
(art bible, Sections 7 and 9).

**Recorded disagreement**: The art director rated Moss and Mortar the most
labour-heavy of three directions and the weakest for One Place, Folded, because
canopy and mist hide the fold. Principle 2 above is the mitigation. Each region
needs its own plant set and three growth states of its stonework.

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Might and Magic VI | A free-roaming first-person party; skills taught by masters you have to find; running real-time fights | No turn-based mode; one folded world instead of separate maps; our own world, names and characters | Shows a self-built party and open roads can carry a long game |
| Dark Souls | An interlocked world, shortcuts home, a hub, readable lethal enemies, regions hidden from the hub | First person, a party of four, power from finding rather than kills, an overgrown daylight tone | Shows density can come from layout |
| The Legend of Zelda: Ocarina of Time | Sense of place; dungeons as set pieces; the landmark you see long before you reach it | No item gates | Shows period 3D can stage memorable places |
| Stronghold Crusader | Castles as characters; rivals with showmanship | No building or strategy layer | Informs masonry and villain staging |
| A villain's musical number in Baldur's Gate 3 | Theatricality: a villain with a signature song and a grand entrance | Every place and villain gets an entrance and a signature sound, inside 1999 staging | The emotional target for entrances |

How well any of these sell or how large their audiences are: not researched.

**Non-game inspirations**: Overgrown ruins and walled gardens; stagecraft (the
entrance, the held beat, a motif per character).

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | Not researched; assumed adults who played or admire late-90s and early-2000s RPGs |
| **Gaming experience** | Mid-core to hardcore |
| **Time availability** | Sessions of 30 minutes to 2 hours |
| **Platform preference** | PC |
| **Current games they play** | Interlocked-world action RPGs, classic party RPGs, 3D action-adventures |
| **What they're looking for** | A dense handcrafted world to learn by heart, a party to build, and no hand-holding |
| **What would turn them away** | Wanting quest markers and a guided story, turn-based tactics, a relaxed low-stakes game, or multiplayer |

---

## Technical Considerations

| Consideration | Assessment |
| ---- | ---- |
| **Engine** | Godot 4.7.2, chosen with `/setup-engine` (`project.yaml`) and run and screenshotted in the agents' cloud container (`docs/engine-reference/godot/VERSION.md`; `prototypes/look-test-room/shots/`). The owner had no preference. |
| **Key Technical Challenges** | Real-time four-hero combat feel (go/no-go); creature and animation volume; saves that survive years of world edits; an interconnected world of regions loaded as needed, with long sightlines; period rendering with dynamic shadows; RPG menus for four heroes with full controller support |
| **Art Style** | 3D stylized: period low-poly on a fictional 1999 console |
| **Art Pipeline Complexity** | High (custom 3D). Source undecided: owner-supplied, hand-made, generated then cleaned up, or a mix. Licence terms of any generation service and store AI-content disclosure rules: not researched. |
| **Audio Needs** | Music-heavy, with a signature sound per place and villain. No source identified yet. |
| **Networking** | None |
| **Content Volume** | Full vision: a sanctuary plus 8-10 regions, 10-12 dungeons, 6-8 staged villains, creature families on 12-15 shared skeletons, about 30-50 hours |
| **Procedural Systems** | None (anti-pillar) |

**What the engine must be able to do** (technical director; written for the engine
choice at `/setup-engine`; the Milestone 1 architecture checks Godot 4.7.2
against each):
1. Custom rendering: unlit vertex-colour shading that can still read dynamic shadows, a low-resolution picture scaled up with smoothing, interface at native resolution, smooth haze. (Amended 2026-12-10 with the art bible: it first asked for an unsmoothed upscale and custom banded haze. The look-test room does all of this in Godot 4.7.2's Compatibility renderer, while `project.yaml` names Forward+. Which renderer the game uses is open: it is a decision of the Milestone 1 architecture record on the picture, and this concept does not pick one. That record, `docs/architecture/adr-0002-rendering-path.md`, is Proposed and proposes Compatibility; it is not yet accepted, and `project.yaml` still names Forward+ until it is.)
2. Large-world support: precision at mountain scale; manual far versions of landmarks; long draw distance.
3. A first-person controller that is reliable on lifts and moving platforms; pathfinding with links and dynamic blockers.
4. Rebindable input treating keyboard and mouse and controller equally, with several buttons held at once.
5. Shared skeletons and retargeting; animation events for tell and hit frames; fast reimport from modelling tools.
6. Stable per-object identifiers that survive scene edits; versioned saves.
7. Editor scripting for in-house tools and headless runs for automated tests.
8. Steam and Epic integration with controller glyphs.
9. A version policy that can be lived with for years.

**Production assumptions**: The game is built by AI agents in this repository.
The owner directs, supplies some assets, and has committed 10-20 hours a week to
playing and judging feel, look and sound. Approvals are batched: whole changesets
approved once or twice a day in guided mode.

---

## Risks and Open Questions

### Design Risks
- Four separately timed heroes with free movement may not feel good, especially on a controller. This is the go/no-go for the concept; failure means returning to Pillar 4, not a technical fix.
- With no markers and any-order roads, players may feel lost or miss the story.
- The chosen art direction hides the fold that Pillar 1 depends on.
- Balance in a non-scaling world that can be played in any order.
- What dying costs is undecided, and it prices the player's nerve.

### Technical Risks
Ranked by the technical director (verdict: CONCERNS):
1. Real-time four-hero combat: HIGH. Readability and input load, not hit detection.
2. Creature, animation and asset volume: HIGH as production risk. Several hundred clips at dozens of creatures.
3. Persistent state and long-lived saves: MEDIUM, HIGH cost if built late.
4. Continuous world, sightlines and far landmarks: MEDIUM, probably easier than it looks at period budgets.
5. Period rendering with dynamic shadows: MEDIUM, engine-dependent.
6. Solo tooling (blockout, sightline checks, loop graph): MEDIUM.
7. Any-order arrival: LOW technically, MEDIUM for design and testing.
Also: RPG menu volume, lifts and moving platforms in first person, testing a 30-50 hour game, engine version churn over years.
Engine-specific feasibility (Godot 4.7.2): assessed for rendering only (look-test room); combat feel, saves and loading not yet assessed.

### Market Risks
- Nothing about the market has been researched: audience size, comparable sales, store policy, or whether a 5-8 hour first tier is commercially viable. The project goal is hobby, so this affects a later release decision, not the concept.

### Scope Risks
Ranked by the producer (verdict: OPTIMISTIC):
1. Owner judgement time is the critical path: combat feel, the look on real hardware, playtests, sound, approvals.
2. The combat go/no-go.
3. Creature animation volume through an unproven pipeline.
4. Tier boundaries in a one-knot world.
5. Moss and Mortar art labour across every region.
6. Resolved: Godot 4.7.2 runs and is screenshotted in the agents' cloud container (`docs/engine-reference/godot/VERSION.md`, `prototypes/look-test-room/shots/`), so visual checks need not all fall to the owner.
7. No named source for music and signature sounds.
8. Menu volume; balance and testing; no deadline and a hobby goal mean additions face no natural brake.

### Open Questions
- What does dying cost? Decide in the first system design. Still open; assigned to system 15 Rest shrines, defeat and return, with the amounts owned by system 24 (systems index, High-Risk Systems). No earlier document may assume an answer.
- Do kills grant any experience at all? Decide with the progression design. Answered by `design/gdd/creature-roster-and-threat-reading.md`, rule 7: killing earns nothing by itself, no experience and no coin. The owner has not yet seen this.
- Is there any travel between rest shrines, or only physical shortcuts? Still open; assigned to system 15 (systems index, Left out on purpose).
- What opens the sealed heart, and how many of those things are there? Still open; system 21 The sealed heart. That it is the one sanctioned lock is settled (Pillar 2).
- Decided 2026-12-08 by the owner: time of day is fixed per region; there is no clock or calendar. Each region also has its own weather ("Weather effect definitely needed").
- Is a crossing between regions seamless or a short load? Decide with the World structure and area loading design. Still open; assigned to system 3.
- Is there set-piece stealth? The owner said "Rudimentary Stealth in set pieces perhaps"; it is system 46 in the systems index, tentative, tiered Full Vision.
- How is one hero's committed act shown with no visible hands: portraits, overlays, sound? Answered by systems 8, 30 and 31: a brass lozenge with seven looks on each hero's board and a brass yoke for who is up (`design/gdd/hud.md`), and wind-up sounds built to the act's exact length (`design/gdd/combat-presentation-and-feedback.md`). The owner has not seen a picture of it.
- Does the party cast a shadow on the ground? Does it carry a light? The shadow is answered by `design/gdd/combat-presentation-and-feedback.md`, rule 5: nothing of the party is drawn in the world, so no body and no shadow. It carries a light when a torch spell is cast: the owner ruled on 2026-12-12 that a carried light is needed (`design/gdd/reviews/cross-document-rulings-2026-12-12.md`, ruling R77). The spell is 11 Spells and schools' to design; how the light is drawn is the rendering decision record's.
- Are entrances a short camera move or seen in first person?
- Which regions are the hidden ones (catacombs, deep wood), and how do later tiers join the inner fold without a locked door? For creative-director and level-designer.
- May the first tier ship with fewer stonework growth states? For art-director.
- What is the edge of the world in the fiction?
- Which engine, which 3D art source, which music source? Which engine is answered by `project.yaml`: Godot 4.7.2. The 3D art source and the music source are still open; the roadmap's Milestone 1 decides the art route (`production/roadmap.md`, Open).
- Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the MVP steps are built as real pieces in the roadmap's order, walk before fight (MVP Definition).
- Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the combat room holds three enemy types plus one too strong to face, and that too-strong creature is the one used in the two-region loop (MVP steps 1 and 4).
- Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the combat go/no-go counts timing by the creature's tell and by sound, without watching the hero plates; a run with the sound off is recorded but does not decide it (MVP step 1).
- Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Tier 1 carries every system except the two the systems index tiers Full Vision, store features (44) and set-piece stealth (46); Tier 1 can still be released on a store without store features.
- Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: a session is 30 minutes to 2 hours, the session-level loop's own range.

---

## MVP Definition

**Core hypothesis**: Pushing out from a sanctuary through dangerous ground with a
four-hero real-time party, and opening a shortcut home, is satisfying on both
mouse and keyboard and controller.

**Required for MVP**. The steps were first planned as throwaway grey-boxes. They
are now built as real pieces under tests in the game proper, and nothing after the
look tests is thrown away (`production/roadmap.md`, How it is built 1). Build
order follows the roadmap: walk, then fight, because the party must walk before it
can fight (Milestone 2 The walk, then Milestone 3 The fight); the combat go/no-go
still comes before any region is built on it. Milestone 4 answers steps 3 to 6.
0. An engine run-and-screenshot test in the agents' cloud container. Done: Godot 4.7.2 (`docs/engine-reference/godot/VERSION.md`, `prototypes/look-test-room/`).
1. A combat room (roadmap Milestone 3): three enemy types (one slow and readable, one fast, one ranged) plus one too strong to face (the `loomer`, `design/gdd/creature-roster-and-threat-reading.md`), and four heroes with one or two committed actions each. The owner playtests both control schemes. This is an explicit go/no-go; pass means testers time actions against tells, reading the creature and the sound without watching the hero plates, after about 15 minutes, and the controller scores about as well as mouse and keyboard. The owner decides; the measures are those in the Feel Acceptance Criteria of `design/gdd/hero-actions.md` (the controller within 15 percentage points of mouse and keyboard) and of `design/gdd/creature-roster-and-threat-reading.md` (at least six new players, passing at five in six). In parallel: three creatures timed through the full art pipeline.
2. The visible mountain at final scale: the sealed heart visible from the sanctuary, one distant landmark actually reachable, frame time and memory measured. Carried by roadmap Milestone 2 (The walk), which names these measurements.
3. A save that survives a world edit, as an automated test.
4. A two-region loop with one lift and one far-side gate, one rest shrine, one hidden master, one clearly too-strong enemy (the combat room's too-strong creature), and a stub villain entrance tested from both directions.
5. A menu proof: one hero's equipment and spell screen driven entirely by controller.
6. One signature sound and one music cue made through whichever route is chosen.

**Explicitly NOT in MVP** (defer to later):
- Final art beyond the two-region loop.
- A polished villain; more than three enemy types plus the too-strong one.
- Full menus, the economy, the story.

### Scope Tiers (if budget/time shrinks)

Estimates are the producer's, in calendar time, low to very low confidence, and
assume the owner's 10-20 hours a week and daily batched approvals. They are the
producer's first estimate; superseded by `production/roadmap.md` for planning,
which estimates in working sessions and re-estimates when its Milestone 3 ends.

How the tiers map to the systems index: this concept's MVP (steps 0 to 6) is the
index's MVP (step 1) plus its Vertical Slice (steps 2 to 6); Tier 1 is the index's
Alpha on top of those.

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **MVP** (first real pieces, not shippable) | Combat room, the mountain at scale, two-region loop | Core loop only | 10-20 weeks |
| **Tier 1: the inner fold** (smallest shippable game) | Sanctuary plus 3 regions in complete loops, 2 dungeons, 2 villains, 5 creature skeletons, the sealed heart reachable; about 5-8 hours | Every system except store features (44) and set-piece stealth (46), which the index tiers Full Vision, unless the owner promotes them | 10-24 months in total |
| **Tier 2** | Adds 2 regions, 3 dungeons, 2 villains, 3 skeletons; about 15-20 hours | Tier 1's systems | 18-42 months in total |
| **Tier 3: full vision** | Sanctuary plus 8-10 regions, 10-12 dungeons, 6-8 villains, 12-15 skeletons; about 30-50 hours | Tier 1's systems, plus store features (44) and set-piece stealth (46) if the owner keeps them. The roadmap's Milestone 6 (Release) ships Tier 1 and leaves store features in the full vision unless the owner promotes them | 30-60+ months in total |

**Tier rules**
- Each tier is a finished game with every loop complete. Never ship part of a tier.
- Per the owner, later-tier regions are enclosed ones (catacombs, a deep wood) that cannot be looked into from the inner fold, so a smaller release shows nothing it cannot deliver.
- Tier 1 is smaller in content, not in systems: it carries all of the expensive systems.

---

## Next Steps

This list is overtaken. The plan is now `production/roadmap.md`, with the per-system
steps under Next Steps in `design/gdd/systems-index.md`. What became of each item:

- [x] `/prototype` (a browser sketch before any engine): withdrawn; the engine is chosen and the roadmap builds real pieces instead.
- [x] `/setup-engine`: done, Godot 4.7.2 (`project.yaml`).
- [x] `/art-bible`: done (`design/art/art-bible.md`).
- [x] `/design-review design/gdd/game-concept.md`: done 2026-12-12 (`design/gdd/reviews/game-concept-review-log.md`).
- [x] The creative director's look at Pillar 5 as reworded: given on 2026-12-12, verdict CONCERNS with four fixes, all applied (ruling R81).
- [x] The `creative-director` agent refining the pillars: Pillar 2 now states the one lock from the systems index's Creative Director Note.
- [x] `/map-systems`: done (`design/gdd/systems-index.md`, 47 systems).
- [ ] `/design-system`: 13 documents written; the rest are written as their roadmap milestone reaches them.
- [ ] Architecture, the vertical slice, playtests and the gates: roadmap Milestones 1 to 6.
