# Systems Index: The Folded Kingdom (working title)

> **Status**: Draft
> **Created**: 2026-12-08
> **Last Updated**: 2026-12-13
> **Source Concept**: design/gdd/game-concept.md
> **Technical Director Review (TD-SYSTEM-BOUNDARY)**: CONCERNS 2026-12-08. Map changes applied; the changed map was not re-reviewed. Remaining items are under "Contracts each design document must state".
> **Producer Review (PR-SCOPE)**: OPTIMISTIC 2026-12-08. The owner applied the combat-first tiering; the other suggestions are under "Priority Tiers".
> **Creative Director Review (CD-SYSTEMS)**: CONCERNS 2026-12-08. On the owner's choice, system 24 moved to Vertical Slice and system 19 left the cut candidates; every concern is recorded under "Priority Tiers". The changed index was not re-reviewed.

---

## Overview

The Folded Kingdom is a first-person party RPG. Four heroes move as one body
through a kingdom of interconnected regions, fight in real time with each hero's
attack or spell as a separate committed act, and grow by what they find. It needs
47 systems: 7 Core, 13 Gameplay, 4 Progression, 4 Economy, 3 Persistence, 7 UI,
2 Audio, 3 Narrative and 4 Meta. Nothing is procedural, networked or scaled to
the party, so the weight sits in combat, the world's structure and what the
world remembers.

### How the tiers map to the concept

The concept's "MVP" is six proof steps. This index splits them across two tiers
so the riskiest test comes first (the owner's decision, 2026-12-08).

| Tier here | Systems | What it covers | Concept term |
|---|---|---|---|
| MVP | 13 | The combat room, built as a real room in the game proper (`production/roadmap.md`, How it is built 1): the go/no-go for the whole concept | MVP step 1 |
| Vertical Slice | 16 | The mountain at final scale (a grey-box inside the real game, roadmap Milestone 2), a save that survives a world edit, the two-region loop with attrition pressing the party home, the menu proof, the sound proof | MVP steps 2 to 6 |
| Alpha | 16 | Every remaining system a finished game needs | Needed for Tier 1, the smallest shippable game |
| Full Vision | 2 | Store features; set-piece stealth | Later |

No tier before Alpha is shippable. The first releasable game is Alpha plus the
concept's Tier 1 content.

These tiers set the order of design, not of building. The roadmap
(`production/roadmap.md`, Milestones) builds the concept's step 2, the walk
(Milestone 2), before its step 1, the fight (Milestone 3), because the party
must walk before it can fight; the combat go/no-go still comes before any
region is built on it.

### Owner decisions that shape this index (2026-12-08, verbatim)

- World structure: "doesn't have to be one continuous map. It's more about it
  being interconnected. Doenst have to load the whole kingdom at once that would
  be nuts. Think dark souls 1 or ocarina of time."
- "Rudimentary Stealth in set pieces perhaps."
- "Weather effect definitely needed."
- World time: "Fixed time per region".
- Journal: "A record, not a guide".
- Tiering: "Combat first".
- Controls: "Attacking or using a spell switches to the next ready character. I
  say attack and quick spell are the right shoulder Buttons." A ready hero can
  be stepped to or picked, "but unready Heroes can't be picked that way".
  Pillar 4's design test was amended to match.

The owner's 21 menu screenshots in `references/interface/` were read as evidence
of which systems the owner wants. Names, numbers, terms and content are this
game's own.

### Core

- **1 Input and bindings.** Keyboard, mouse and controller treated equally,
  every action rebindable, several buttons held at once. Attack and quick spell
  act through the hero who is up. It comes first because Pillar 4 asks one
  player to drive four heroes and the feet at once.
- **2 Party movement and camera.** The party walks, strafes and looks as one
  first-person body, and rides moving platforms. Pillar 4's "free feet".
- **3 World structure and area loading.** Regions are separate areas joined by
  passages and shortcuts, loaded as the party nears them, with far landmarks in
  view (Pillar 1). Whether a crossing is seamless or a short load is not decided.
- **4 Period rendering.** The techniques behind the 1999-machine picture: a
  small smoothed picture, small filtered textures, smooth haze, light baked at
  the vertices, moving shadows. The art bible sets the look (as amended on
  2026-12-10 after the look test); this system sets how it is produced. It
  also owns how many moving lights the picture can afford and how they look
  (the lights that 31's looks of fire and magic carry, and 11's torch spell),
  within what the rendering decision record measures; such lights cast no
  shadow. The owner ruled it on 2026-12-12: "Perhaps spell light and torch
  light doesnt need to cast shadows if that's too computer heavy, but just
  cast light. You decide what's feasible and if it will look fitting".
  Carried here by ruling R77. Proposed, waiting for the owner's eye (ruling
  R100): this system is to own the rule for the carried light in sun. While
  that light is lit, its strength is multiplied by one less the party's sun
  share: the baked sun share of the ground the party stands on, taken the
  way a mover takes its own (ADR-0014) and eased over 0.35 s
  (`carried_light_ease`). In full sun it adds
  nothing, in full shade it is whole, and it never moves in a step while the
  party walks. The game
  never switches it, and the lights that looks carry are not changed. Until
  this system is written the rule stands in 31's rule 10a.
- **5 Interaction (inferred).** Pointing at a thing and using it, and the name
  shown on pointing. Shortcuts, shrines, chests and people must all be used the
  same way.
- **6 Game flow (inferred).** Which mode the game is in and what pauses the
  world. Fights are always real time, so every menu, conversation, entrance and
  defeat must say whether the world stops.
- **45 Region atmosphere and weather.** Each region's fixed hour, season,
  weather and haze. The owner asked for weather; the art bible writes "one
  season under one weather at one fixed hour".

### Gameplay

- **7 Heroes and party.** What a hero is (attributes, health, magic) and how
  four make one party. It also owns how every bonus and penalty combines.
- **8 Hero actions.** Each hero's attack or spell as its own timed act with
  wind-up, commit and recovery. This is Pillar 4 and the concept's go/no-go.
- **9 Hits, damage and defence (inferred).** Whether a blow lands, on whom, and
  how much it hurts, by one set of rules for heroes and creatures.
- **10 Conditions (inferred).** Passing and lasting states such as poisoned,
  asleep or fevered, on heroes and creatures alike.
- **11 Spells and schools.** Magic grouped into schools, cast as a committed act
  and paid for from a hero's magic. It also holds the light the party carries,
  a torch spell, which the owner asked for on 2026-12-12 ("Torch spell / player
  light is needed. Spells and projectiles need to be able to cast dynamic
  light."; the owner ruled it on 2026-12-12). While it is lit, that light is always drawn, casts no shadow, and is outside 31's
  limit on moving lights, `fx_lights_max` (ruling R77). When it is lit is the
  player's: it is cast and it ends as a spell does. Proposed, waiting for the
  owner's eye (ruling R100): while it is lit, its strength is multiplied by
  one less the party's sun share, so it adds nothing in full sun, is whole in
  full shade and never moves in a step while the party walks; the game never
  switches it (31's rule
  10a, until 4 Period rendering is written).
- **12 Creature behaviour (inferred).** How creatures notice, chase, show a tell
  and attack. Learning tells needs creatures that act in readable patterns. It
  also owns perception, which stealth would use.
- **13 Creature roster and threat reading.** What each creature family is, and
  the Pillar 2 rule that a creature "must read as too strong before it is
  fought".
- **14 Shortcuts and mechanisms.** Lifts, gates barred from the far side,
  bridges and levers that stay open once opened. The fold itself (Pillar 1).
- **15 Rest shrines, defeat and return.** Resting restores the party and
  announces that the party rested; defeat returns the party to the last shrine.
- **16 The sanctuary.** The home place, which fills with the people the party
  finds and gains services as it does.
- **17 Villain encounters.** The rules of a fight with a staged villain: arena,
  stages, permanent defeat.
- **46 Set-piece stealth.** Tentative; the owner said "perhaps". A thin layer of
  scripted staging over Creature behaviour's perception.
- **47 Creature population (inferred).** Which creatures are alive where, what
  rest resets, what happens when an area unloads, and what "permanently dealt
  with" means. Added on the technical director's finding that no system owned
  these.

### Progression

- **18 Skills and masters.** Skills in ranks, taught by masters hidden in the
  world (Pillar 3). It also settles whether kills grant any experience.
- **19 Party creation (inferred).** Choosing and building the four heroes at the
  start: "four people you chose".
- **20 Danger gradient and encounter placement.** How dangerous each place is
  with no scaling, and the rules for placing creatures by hand (Pillar 2).
- **21 The sealed heart.** What opens it, how many of those things exist, and
  how the game ends.

### Economy

- **22 Items, equipment and inventory.** What items are, what heroes wear and
  wield, how much the party carries. It owns money as something the party holds.
- **23 Placed rewards and loot.** Rewards placed by hand and what creatures
  drop, so that finding beats farming (Pillar 3).
- **24 Attrition and supplies.** What drains on a push and what restores it away
  from a shrine. It owns every cost, including the cost of defeat.
- **25 Trade and services.** Prices, buying and selling, paid services such as
  training.

### Persistence

- **26 World state and object identity.** A stable identity for every lasting
  thing, the rule each system follows to be saved, and three classes of state:
  permanent, reset on rest, lost on unload.
- **27 Save and load.** The versioned save file built on that rule, including
  saves from older versions of the world.
- **28 Settings (inferred).** Video, sound, control and comfort options, kept
  between sessions.

### UI

- **29 Interface foundation (inferred).** The shared kit: pieces made as
  things of the world (oak, brass, vellum), smooth lettering, focus movement
  on a controller, button pictures that match the device, and the rule that
  all text comes from keyed tables.
- **30 HUD.** The four hero plates along the bottom and the slot the map fills,
  as the owner laid them out.
- **31 Combat presentation and feedback.** How a hero's wind-up, commit and hit
  are shown and heard with no hands on screen. Tuned with Hero actions.
- **32 Hero menus.** Hero sheet, skills, equipment, inventory, spell book.
- **33 Map.** The corner map and a full map, drawn from what the party has seen,
  with no markers.
- **34 Conversation and service screens (inferred).** Talking, trading, learning
  from a master, resting.
- **35 Title and system menus (inferred).** Title, save, load, options, pause.

### Audio

- **36 Sound playback and mix (inferred).** Playing, placing and balancing every
  sound. Tells are heard as well as seen.
- **37 Music and signature sounds.** Music per place and a signature sound for
  every place and villain (Pillar 5).

### Narrative

- **38 People and conversation (inferred).** Masters, sanctuary residents and
  others, and what they say.
- **39 Staged entrances.** The composed moment that introduces each place and
  villain, from whichever side the party arrives (Pillar 5).
- **40 Journal (inferred).** A written record of what the party has seen and
  been told. No task list and no markers.

### Meta

- **41 Onboarding.** How the first session teaches the game without a tutorial
  screen.
- **42 Accessibility options (inferred).** Text size, cues that do not rely on
  colour, hold or toggle. Four timed heroes is a heavy input load.
- **43 Localisation readiness (inferred).** Delivery of translated text and the
  letters the drawn typefaces must cover.
- **44 Store platform integration.** Store features, including the button
  pictures the store supplies.

### Relationships that matter most

- **Combat is one chain.** Heroes and party feeds Hits, damage and defence,
  which feeds Conditions, Hero actions, Creature behaviour and the Creature
  roster, which feed the HUD and Combat presentation. A no-go in the combat room
  sends all of them back to Pillar 4.
- **The world is another chain.** World state and object identity feeds World
  structure, which feeds Shortcuts, Creature population, Region atmosphere,
  Music, Staged entrances and the Map. The undecided crossing (seamless or a
  short load) shapes all of them.
- **Growth is a third.** Items, Spells, and People and conversation feed Skills
  and masters, which feeds Party creation, the Sanctuary and the Danger
  gradient.
- **Hero actions and Combat presentation are tuned together**, as are Hero
  actions and Creature behaviour (wind-up lengths against tell lengths). Neither
  pair is a dependency loop.

### Left out on purpose

- Ruled out by the concept: enemy scaling, quest markers, free fast travel,
  procedural regions, multiplayer.
- Not requested: crafting, a clock or calendar.
- Experience, levels and skill points are not a system. Whether kills grant
  any experience is answered for now by system 13
  (`creature-roster-and-threat-reading.md`, rule 7): killing earns nothing by
  itself; the owner has not ruled.
- Travel between shrines is decided in Rest shrines, defeat and return.
- Developer tools (sightline and loop checks) are tracked with the architecture.

---

## Systems Enumeration

In "Depends On", entries are separated by semicolons because some names contain
commas. An entry marked "(soft)" is one the system works without but is better
with, as its own document says; an unmarked entry is hard.

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Input and bindings | Core | MVP | Approved | [input-and-bindings.md](input-and-bindings.md) | 6 Game flow (soft); 7 Heroes and party (soft); 29 Interface foundation (soft) |
| 2 | Party movement and camera | Core | MVP | Approved | [party-movement-and-camera.md](party-movement-and-camera.md) | 1 Input and bindings; 6 Game flow; 7 Heroes and party; 3 World structure and area loading; 26 World state and object identity (soft); 36 Sound playback and mix (soft) |
| 3 | World structure and area loading | Core | Vertical Slice | Not Started | — | 4 Period rendering; 26 World state and object identity; 6 Game flow (proposed) |
| 4 | Period rendering | Core | Vertical Slice | Not Started | — | 2 Party movement and camera |
| 5 | Interaction (inferred) | Core | Vertical Slice | Not Started | — | 1 Input and bindings; 2 Party movement and camera; 6 Game flow; 29 Interface foundation (proposed) |
| 6 | Game flow (inferred) | Core | MVP | Approved | [game-flow.md](game-flow.md) | 1 Input and bindings; 29 Interface foundation (soft); 7 Heroes and party (soft, in the combat room only); 8 Hero actions (soft, in the combat room only); 28 Settings (soft, proposed) |
| 7 | Heroes and party | Gameplay | MVP | Approved | [heroes-and-party.md](heroes-and-party.md) | 29 Interface foundation (soft) |
| 8 | Hero actions | Gameplay | MVP | Approved | [hero-actions.md](hero-actions.md) | 1 Input and bindings; 2 Party movement and camera; 6 Game flow; 7 Heroes and party; 9 Hits, damage and defence; 10 Conditions; 29 Interface foundation (soft) |
| 9 | Hits, damage and defence (inferred) | Gameplay | MVP | Approved | [hits-damage-and-defence.md](hits-damage-and-defence.md) | 7 Heroes and party; 2 Party movement and camera; 6 Game flow; 30 HUD; 3 World structure and area loading (soft) |
| 10 | Conditions (inferred) | Gameplay | MVP | Approved | [conditions.md](conditions.md) | 7 Heroes and party; 9 Hits, damage and defence; 6 Game flow; 2 Party movement and camera (soft); 29 Interface foundation (soft) |
| 11 | Spells and schools | Gameplay | Vertical Slice | Not Started | — | 7 Heroes and party; 8 Hero actions; 9 Hits, damage and defence; 10 Conditions; 31 Combat presentation and feedback (soft) |
| 12 | Creature behaviour (inferred) | Gameplay | MVP | Approved | [creature-behaviour.md](creature-behaviour.md) | 2 Party movement and camera; 6 Game flow; 7 Heroes and party; 9 Hits, damage and defence; 10 Conditions; 8 Hero actions (soft); 3 World structure and area loading (second pass only) |
| 13 | Creature roster and threat reading | Gameplay | MVP | Approved | [creature-roster-and-threat-reading.md](creature-roster-and-threat-reading.md) | 7 Heroes and party; 9 Hits, damage and defence; 10 Conditions; 12 Creature behaviour; 2 Party movement and camera; 6 Game flow; 8 Hero actions (soft); 36 Sound playback and mix (soft) |
| 14 | Shortcuts and mechanisms | Gameplay | Vertical Slice | Not Started | — | 2 Party movement and camera; 3 World structure and area loading; 5 Interaction; 26 World state and object identity |
| 15 | Rest shrines, defeat and return | Gameplay | Vertical Slice | Not Started | — | 5 Interaction; 7 Heroes and party; 26 World state and object identity; 2 Party movement and camera; 6 Game flow (proposed); 10 Conditions (soft, proposed) |
| 16 | The sanctuary | Gameplay | Alpha | Not Started | — | 15 Rest shrines, defeat and return; 18 Skills and masters; 25 Trade and services; 26 World state and object identity; 38 People and conversation |
| 17 | Villain encounters | Gameplay | Alpha | Not Started | — | 8 Hero actions (soft); 12 Creature behaviour; 13 Creature roster and threat reading; 26 World state and object identity; 39 Staged entrances; 47 Creature population |
| 18 | Skills and masters | Progression | Vertical Slice | Not Started | — | 7 Heroes and party; 8 Hero actions; 11 Spells and schools; 22 Items, equipment and inventory; 26 World state and object identity; 38 People and conversation |
| 19 | Party creation (inferred) | Progression | Alpha | Not Started | — | 7 Heroes and party; 11 Spells and schools; 18 Skills and masters; 22 Items, equipment and inventory; 29 Interface foundation |
| 20 | Danger gradient and encounter placement | Progression | Alpha | Not Started | — | 3 World structure and area loading; 13 Creature roster and threat reading; 18 Skills and masters; 23 Placed rewards and loot; 47 Creature population |
| 21 | The sealed heart | Progression | Alpha | Not Started | — | 3 World structure and area loading; 14 Shortcuts and mechanisms; 17 Villain encounters; 23 Placed rewards and loot; 26 World state and object identity |
| 22 | Items, equipment and inventory | Economy | Vertical Slice | Not Started | — | 7 Heroes and party; 8 Hero actions; 9 Hits, damage and defence; 10 Conditions |
| 23 | Placed rewards and loot | Economy | Alpha | Not Started | — | 5 Interaction; 13 Creature roster and threat reading; 22 Items, equipment and inventory; 26 World state and object identity; 7 Heroes and party (soft, proposed) |
| 24 | Attrition and supplies | Economy | Vertical Slice | Not Started | — | 7 Heroes and party; 11 Spells and schools; 15 Rest shrines, defeat and return; 22 Items, equipment and inventory; 10 Conditions (soft, proposed) |
| 25 | Trade and services | Economy | Alpha | Not Started | — | 7 Heroes and party (soft); 22 Items, equipment and inventory; 38 People and conversation |
| 26 | World state and object identity | Persistence | Vertical Slice | Approved | [world-state-and-object-identity.md](world-state-and-object-identity.md) | 10 Conditions (soft) |
| 27 | Save and load | Persistence | Vertical Slice | Not Started | — | 6 Game flow; 26 World state and object identity; 2 Party movement and camera; 7 Heroes and party (proposed); 10 Conditions (soft) |
| 28 | Settings (inferred) | Persistence | Alpha | Not Started | — | 1 Input and bindings; 4 Period rendering; 36 Sound playback and mix; 29 Interface foundation; 2 Party movement and camera (soft) |
| 29 | Interface foundation (inferred) | UI | MVP | Approved | [interface-foundation.md](interface-foundation.md) | 1 Input and bindings; 6 Game flow; 36 Sound playback and mix (soft) |
| 30 | HUD | UI | MVP | Approved | [hud.md](hud.md) | 7 Heroes and party; 8 Hero actions; 10 Conditions; 29 Interface foundation; 6 Game flow; 9 Hits, damage and defence; 13 Creature roster and threat reading; 1 Input and bindings (soft); 5 Interaction (soft); 12 Creature behaviour (soft); 28 Settings (soft); 31 Combat presentation and feedback (soft); 36 Sound playback and mix (soft) |
| 31 | Combat presentation and feedback | UI | MVP | Approved | [combat-presentation-and-feedback.md](combat-presentation-and-feedback.md) | 8 Hero actions; 9 Hits, damage and defence; 13 Creature roster and threat reading; 30 HUD; 36 Sound playback and mix; 7 Heroes and party; 10 Conditions; 12 Creature behaviour; 29 Interface foundation; 1 Input and bindings (soft); 2 Party movement and camera (soft); 6 Game flow (soft); 28 Settings (soft); 4 Period rendering (when it is designed) |
| 32 | Hero menus | UI | Vertical Slice | Not Started | — | 7 Heroes and party; 10 Conditions; 11 Spells and schools; 18 Skills and masters; 22 Items, equipment and inventory; 29 Interface foundation; 30 HUD (soft); 6 Game flow (proposed); 8 Hero actions (soft, proposed); 9 Hits, damage and defence (soft, proposed); 13 Creature roster and threat reading (soft, proposed, if a book of creatures is wanted); 31 Combat presentation and feedback (soft) |
| 33 | Map | UI | Alpha | Not Started | — | 3 World structure and area loading; 26 World state and object identity; 29 Interface foundation; 30 HUD; 6 Game flow (proposed) |
| 34 | Conversation and service screens (inferred) | UI | Alpha | Not Started | — | 15 Rest shrines, defeat and return; 18 Skills and masters; 25 Trade and services; 29 Interface foundation; 38 People and conversation; 6 Game flow (proposed) |
| 35 | Title and system menus (inferred) | UI | Alpha | Not Started | — | 6 Game flow; 27 Save and load; 28 Settings; 29 Interface foundation; 36 Sound playback and mix (soft, proposed) |
| 36 | Sound playback and mix (inferred) | Audio | MVP | Approved | [sound-playback-and-mix.md](sound-playback-and-mix.md) | 6 Game flow; 2 Party movement and camera; 7 Heroes and party (soft); 3 World structure and area loading (soft, when it is written) |
| 37 | Music and signature sounds | Audio | Vertical Slice | Not Started | — | 3 World structure and area loading; 36 Sound playback and mix |
| 38 | People and conversation (inferred) | Narrative | Vertical Slice | Not Started | — | 5 Interaction; 6 Game flow; 26 World state and object identity |
| 39 | Staged entrances | Narrative | Vertical Slice | Not Started | — | 2 Party movement and camera; 3 World structure and area loading; 6 Game flow; 26 World state and object identity; 37 Music and signature sounds; 36 Sound playback and mix (soft, proposed) |
| 40 | Journal (inferred) | Narrative | Alpha | Not Started | — | 3 World structure and area loading; 26 World state and object identity; 29 Interface foundation; 38 People and conversation; 13 Creature roster and threat reading (soft, proposed, if a book of creatures is wanted) |
| 41 | Onboarding | Meta | Alpha | Not Started | — | 2 Party movement and camera (soft); 8 Hero actions (soft); 13 Creature roster and threat reading; 14 Shortcuts and mechanisms; 15 Rest shrines, defeat and return; 30 HUD (soft) |
| 42 | Accessibility options (inferred) | Meta | Alpha | Not Started | — | 1 Input and bindings (soft); 28 Settings; 29 Interface foundation; 31 Combat presentation and feedback; 30 HUD (soft); 2 Party movement and camera (soft); 36 Sound playback and mix (soft, proposed) |
| 43 | Localisation readiness (inferred) | Meta | Alpha | Not Started | — | 29 Interface foundation; 38 People and conversation; 40 Journal |
| 44 | Store platform integration | Meta | Full Vision | Not Started | — | 27 Save and load; 28 Settings; 29 Interface foundation (soft) |
| 45 | Region atmosphere and weather | Core | Alpha | Not Started | — | 3 World structure and area loading; 4 Period rendering; 36 Sound playback and mix |
| 46 | Set-piece stealth (tentative) | Gameplay | Full Vision | Not Started | — | 2 Party movement and camera (soft); 12 Creature behaviour |
| 47 | Creature population (inferred) | Gameplay | Vertical Slice | Not Started | — | 3 World structure and area loading; 12 Creature behaviour; 13 Creature roster and threat reading; 15 Rest shrines, defeat and return; 26 World state and object identity; 10 Conditions (soft, proposed) |

---

## Categories

| Category | Description | Systems here |
|----------|-------------|--------------|
| **Core** | Foundation systems everything depends on, and the world's picture | 1, 2, 3, 4, 5, 6, 45 |
| **Gameplay** | The systems that make the game fun | 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 46, 47 |
| **Progression** | How the party grows over time | 18, 19, 20, 21 |
| **Economy** | Resource creation and consumption | 22, 23, 24, 25 |
| **Persistence** | Save state and continuity | 26, 27, 28 |
| **UI** | Player-facing information displays | 29, 30, 31, 32, 33, 34, 35 |
| **Audio** | Sound and music systems | 36, 37 |
| **Narrative** | Story and its delivery | 38, 39, 40 |
| **Meta** | Systems outside the core game loop | 41, 42, 43, 44 |

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency |
|------|------------|------------------|----------------|
| **MVP** | The 13 systems of the combat room, built as a real room in the game proper. Without these the 30-second loop cannot be tested. | The combat go/no-go (concept MVP step 1) | Design FIRST |
| **Vertical Slice** | The 16 systems of the concept's other proof steps: the mountain, the save, the two-region loop, the menu proof, the sound proof. | Concept MVP steps 2 to 6 | Design SECOND |
| **Alpha** | The 16 remaining systems a finished game needs. All features present in rough form. | Concept Tier 1, the smallest shippable game | Design THIRD |
| **Full Vision** | Store features, and set-piece stealth if the owner keeps it. | After Tier 1. The roadmap's Milestone 6 (Release) ships Tier 1 and keeps store features in the full vision unless the owner promotes them | Design as needed |

> **Creative Director Note** (MVP): CD-SYSTEMS returned CONCERNS on 2026-12-08.
> - **Accepted condition**: the 13 MVP systems deliver only Pillar 4 and the
>   threat-reading half of Pillar 2. The core fantasy (the fold, the reversal, a
>   party you chose) is first testable at the end of the Vertical Slice.
> - **Retreat must work** (12): Pillar 2 depends on probing a road and getting
>   away. Creature behaviour's document states leash and give-up rules and
>   pursuit speed against the party's, with "retreat is viable" as an acceptance
>   criterion. The combat room tests it.
> - **Judge tells in the period picture** (4, 31): the combat room runs at the
>   target internal resolution with placeholder haze, so a pass is not undone
>   when the period picture arrives. That is a slice of Period rendering, not
>   its whole design.
> - **One spell-shaped act** (8): the combat room includes at least one cast
>   with a magic cost, owned by Hero actions, so a mixed party is tested before
>   Spells and schools exists.
> - **Vertical movement** (2): Party movement's document says whether the party
>   can jump, fall, take fall damage, climb or swim.
>
> **Creative Director Note** (Vertical Slice):
> - **Attrition and supplies (24) moved here from Alpha** on the owner's choice.
>   Without drain and a cost of defeat, the two-region loop cannot test whether
>   a shortcut home feels earned. It is designed in full and built only as far
>   as the proof needs.
> - **No keys** (14, 22): neither document may add a key or key item that gates
>   new ground. Only far-side bars and one-way shortcuts are allowed (Pillar 2).
> - **Travel between shrines** (15): tested against the anti-pillar "NOT quest
>   markers or free fast travel". At most, travel along shortcuts the party has
>   physically opened.
> - **A home point**: the two-region loop needs one before The sanctuary (16)
>   is designed; a rest shrine may stand in.
>
> **Creative Director Note** (Alpha):
> - **Party creation (19) is not a cut candidate.** The core fantasy is "four
>   people you chose". A ready-made party may stand in only until Alpha.
> - **Finding must out-earn farming** (18, 23, 25, 47): creatures reset on rest,
>   drop loot, and loot sells for money that buys training. These four documents
>   share the rule that placed finds out-earn repeat kills; Danger gradient (20)
>   tests it.
> - **One lock only** (21, 17): the sealed heart is the single sanctioned lock,
>   and its document says so and why. A villain's arena does not trap the party
>   as a way to keep it from ground.
> - **Weather never hides a tell** (45): weather and haze do not hide a
>   creature's tell or a threat read at combat range.
>
> **Creative Director Note** (Full Vision):
> - **Stealth without instant failure** (46): if kept, being detected leads to a
>   real-time fight or a retreat, never an instant fail.
>
> **Creative Director Note** (originality, all tiers): no system name copies
> another game. Ranked skills from masters (18), paid training (25), magic in
> schools (11), a condition list (10), four hero plates along the bottom (30)
> and rest that uses supplies (24) are each a genre convention, but together
> they resemble one particular series. Rank count and names, the set of schools,
> condition names and effects, and the make-up of a hero plate must be this
> game's own. The art director and UX designer check the HUD against
> `references/interface/`. Unverified: the creative director did not open those
> screenshots, so this is a caution, not a finding.

> **Producer Note** (all tiers): PR-SCOPE returned OPTIMISTIC on 2026-12-08
> against the first tiering (28 systems at MVP). The owner chose "Combat first",
> which is the tiering above. Still open from that review:
> - **Not assessed**: build effort per system. No architecture exists and no
>   pace has been measured, so the concept's "10-20 weeks" for its MVP is
>   neither confirmed nor corrected.
> - **Measure pace** after the first three design documents (systems 1, 6, 7):
>   sessions, owner hours and calendar days per document. Re-estimate from that.
> - **Sliced builds** (Vertical Slice): design 11, 18, 22, 24 and 32 in full, but
>   build only what the proofs need (one master, one hero's equipment and spell
>   screen), as the concept's MVP excludes "full menus, the economy".
> - **Proofs before documents** (Vertical Slice): the mountain grey-box and the
>   save that survives a world edit can run as engineering work while the owner
>   judges combat. World state and object identity has the most dependents and
>   an unproven engine risk; its proof should not wait for its document.
> - **Cut candidates** if ever wanted: 46 Set-piece stealth, 44 Store platform
>   integration. The producer also named 19 Party creation; the owner removed it
>   on the creative director's concern (see the Alpha note above).
> - **Owner's setting, unchanged**: at workflow `full` every system gets an
>   eight-section document, a review and all ADRs. Lighter documents for small
>   systems (5, 6, 10, 28, 35, 36, 40, 43, 44, 46) would mean fewer approvals.

---

## Dependency Map

"Depends on" means a design dependency: a system's design document cannot be
written until the documents it depends on exist. It is not a statement about
code coupling. The layers are also the order in which the systems are built.

Layers follow hard dependencies only: soft dependencies are listed but never
move a system, and a hard entry marked "(proposed)" counts as hard.
Foundation has no hard dependency; Core has hard dependencies only on
Foundation or on other Core systems; Feature depends on Core or Feature;
Presentation is interface and feedback that wrap them; Polish is meta. A hard
dependency that points up the layers is named under Circular Dependencies,
with its reason.

The layers were redrawn on 2026-12-12 at the mapping pass.

### Foundation Layer (no hard dependencies)

1. **1 Input and bindings**: every act the player makes starts here. It
   depends hard on nothing, and softly on 6 Game flow, 7 Heroes and party and
   29 Interface foundation, which do not move it.
2. **7 Heroes and party**: plain party data, and the rule for combining
   modifiers. 21 systems read it, as many as read Game flow. It has one
   dependency, and that one is soft and on a later layer: 29 Interface
   foundation, which gives words for its `hero.` and `stat.` text keys.
   Because the dependency is soft, and Heroes and party works without it, the
   system stays in this layer.
3. **26 World state and object identity**: identity and the save rule. 15
   systems depend on it. It depends softly on 10 Conditions (the record of
   Conditions' rule 25), which does not move it.

### Core Layer (hard dependencies on Foundation or Core only)

1. **6 Game flow**: defines the modes and pause rules that others join.
   Depends on 1 (each mode names an input context). Depends softly on 29 (its
   notices and the combat room's bare screens are drawn with the kit), in the
   combat room only on 7 and 8, and on 28 (proposed: it stores
   `pause_on_focus_loss`). In Foundation until the mapping pass of 2026-12-12,
   which moved it here for its hard dependency on 1; the soft dependencies
   came from rulings R36, R69 and R76.
2. **29 Interface foundation**: depends on 1, 6, and softly on 36 for the
   kit's cues. The shared rule with Period
   rendering (how the interface sits over the world picture) is now its rule 1:
   two layers, each fitted to the screen in its own way. It is a shared rule,
   not a dependency.
3. **2 Party movement and camera**: depends on 1, 6, on 7 for its
   walking-speed stat, and on 3 for arrival points, deep water and the kind of
   ground; softly on 26 and 36. 2, 3 and 4 form a cycle (Circular
   Dependencies).
4. **3 World structure and area loading**: depends on 4, 26, and on 6
   (proposed: it hands tasks to Loading).
5. **4 Period rendering**: the picture's techniques. Depends on 2, whose view
   and `view_fov` it draws from (found by Party movement and camera's
   document). In Foundation until the mapping pass of 2026-12-12.
6. **36 Sound playback and mix**: depends on 6 and on 2 (the listener is the
   party's view), and softly on 7 and, when it is written, 3. In Foundation
   until the mapping pass of 2026-12-12, which settled the layer its document
   left open.
7. **9 Hits, damage and defence**: depends on 7, and on 2 for the party's body and facing, on 6 for the world clock and on 30 for showing which hero a blow fell on (all found when it was designed), and softly on 3, which will tell it when the party leaves an area. Its hard dependency on 30 points up the layers and is named under Circular Dependencies.
8. **27 Save and load**: depends on 2, 6, 26, and on 7 (proposed), and softly
   on 10.
9. **28 Settings**: depends on 1, 4, 29, 36, and softly on 2.

### Feature Layer (depends on Core or Feature)

1. **5 Interaction**: depends on 1, 2, 6, and on 29 (proposed).
2. **10 Conditions**: depends on 6, 7, 9, and softly on 2 and 29.
3. **8 Hero actions**: depends on 1, 2, 6, 7, 9, 10, and softly on 29.
4. **12 Creature behaviour**: depends on 2, 6, 7, 9, 10, softly on 8, and on 3 for its second pass.
5. **13 Creature roster and threat reading**: depends on 2, 6, 7, 9, 10, 12, and softly on 8 and 36.
6. **22 Items, equipment and inventory**: depends on 7, 8, 9, 10.
7. **11 Spells and schools**: depends on 7, 8, 9, 10, and softly on 31.
8. **38 People and conversation**: depends on 5, 6, 26.
9. **14 Shortcuts and mechanisms**: depends on 2, 3, 5, 26.
10. **15 Rest shrines, defeat and return**: depends on 2, 5, 7, 26, on 6 (proposed), and softly on 10 (proposed).
11. **47 Creature population**: depends on 3, 12, 13, 15, 26, and softly on 10 (proposed).
12. **18 Skills and masters**: depends on 7, 8, 11, 22, 26, 38.
13. **37 Music and signature sounds**: depends on 3, 36.
14. **39 Staged entrances**: depends on 2, 3, 6, 26, 37, and softly on 36 (proposed).
15. **45 Region atmosphere and weather**: depends on 3, 4, 36.
16. **23 Placed rewards and loot**: depends on 5, 13, 22, 26, and softly on 7 (proposed).
17. **24 Attrition and supplies**: depends on 7, 11, 15, 22, and softly on 10 (proposed).
18. **25 Trade and services**: depends on 22, 38, and softly on 7.
19. **17 Villain encounters**: depends on 12, 13, 26, 39, 47, and softly on 8.
20. **20 Danger gradient and encounter placement**: depends on 3, 13, 18, 23, 47.
21. **16 The sanctuary**: depends on 15, 18, 25, 26, 38.
22. **19 Party creation**: depends on 7, 11, 18, 22, 29.
23. **21 The sealed heart**: depends on 3, 14, 17, 23, 26.
24. **46 Set-piece stealth**: depends on 12, and softly on 2.

### Presentation Layer (interface and feedback that wrap them)

1. **30 HUD**: depends on 6, 7, 8, 9, 10, 13, 29, and softly on 1, 5, 12, 28 and 36. It defines the slot the map fills.
2. **31 Combat presentation and feedback**: depends on 7, 8, 9, 10, 12, 13, 29, 30, 36, softly on 1, 2, 6 and 28, and on 4 when that is designed.
3. **32 Hero menus**: depends on 7, 10, 11, 18, 22, 29, and on 6 (proposed); softly on 30 and 31, and on 8, 9 and 13 (proposed; 13 if a book of creatures is wanted).
4. **33 Map**: depends on 3, 26, 29, 30, and on 6 (proposed).
5. **34 Conversation and service screens**: depends on 15, 18, 25, 29, 38, and on 6 (proposed).
6. **35 Title and system menus**: depends on 6, 27, 28, 29, and softly on 36
   (proposed). "New game" hands
   over to Party creation, which owns its own screen.
7. **40 Journal**: depends on 3, 26, 29, 38, and softly on 13 (proposed, if a
   book of creatures is wanted).

### Polish Layer (meta)

1. **41 Onboarding**: depends on 13, 14, 15, and softly on 2, 8, 30.
2. **42 Accessibility options**: depends on 1, 28, 29, 31, and softly on 2, 30
   and 36 (36 proposed).
3. **43 Localisation readiness**: depends on 29, 38, 40.
4. **44 Store platform integration**: depends on 27, 28, 29.

### Bottlenecks (direct dependents)

| System | Dependents |
|---|---|
| 6 Game flow, 7 Heroes and party | 21 each |
| 29 Interface foundation | 18 |
| 2 Party movement and camera | 17 |
| 26 World state and object identity | 15 |
| 3 World structure and area loading, 10 Conditions | 13 each |
| 8 Hero actions, 36 Sound playback and mix | 11 each |
| 1 Input and bindings, 9 Hits, damage and defence, 13 Creature roster and threat reading | 9 each |
| 12 Creature behaviour, 22 Items, equipment and inventory, 28 Settings, 30 HUD, 38 People and conversation | 6 each |

Counted on 2026-12-12 from the "Depends On" column above, hard and soft
together. Recounted the same day at the mapping pass, after the relations of
the Next Steps' mapping items were added: 6 went from 16 to 21, 7 from 19 to
21, 29 from 15 to 18, 2 from 12 to 17, 10 from 8 to 13, 8 from 9 to 11, 36
from 8 to 11, 9 from 8 to 9 and 13 from 7 to 9, and 28 joins the table with 6.
The earlier figures for 29 and 8 had missed ruling R76's additions to row 6.

Systems nothing depends on: 16, 19, 20, 21, 24, 32, 33, 34, 35, 41, 42, 43, 44,
45, 46.

### Contracts each design document must state

From the technical director's review (TD-SYSTEM-BOUNDARY, CONCERNS). These are
shared rules that need one owner. They are obligations on the named documents,
not extra dependencies.

- **Combined stats** (7): Heroes and party defines how modifiers from equipment,
  conditions, skills and spells combine. Sources register modifiers; 7 combines
  them. Movement speed changes reach 2 the same way.
- **Who can be hit** (9): Hits, damage and defence defines a damage receiver
  that heroes and creatures both are, and the rule for which hero takes a blow.
  Conditions (10) target that receiver, not hero data.
- **What is saved** (26, 27): 26 defines identity, the rule a system follows to
  be saved, and the three classes of state. 27 owns the versioned file. Every
  system's document says what it saves and in which class. 26 does not hold
  other systems' data.
- **Creature population** (47): owns spawning, unloading, what rest resets and
  permanent defeat. Rest shrines (15) only announces the rest. Its acceptance
  criteria must carry the placement check withdrawn from Creature behaviour's
  AC-41: from every reachable place there is a way out that does not cross a
  barring creature's ground, or the check reports it.
- **Each region's atmosphere** (45): owns hour, season, weather and haze per
  region, how a crossing between two regions looks, and how a far landmark in
  another region is lit. Period rendering (4) keeps only the techniques.
- **Actions as data** (8): an action is defined so a weapon or skill can supply
  its numbers without Hero actions knowing about items.
- **Cost of defeat** (24): Attrition and supplies owns it, so Rest shrines does
  not grow a hidden dependency on items.
- **Navigation links** (3): World structure owns each area's navigation links.
  Shortcuts (14) switch them; Creature behaviour (12) reads them.
- **Lifts** (2, 14): Party movement owns riding any moving platform. Shortcuts
  owns the lift as a mechanism.
- **Modes** (6): Game flow defines a list of modes that systems extend, with a
  pause rule for each, including entrance, defeat and crossing.
- **Settings** (28): defines a registry that systems join, so its dependency
  list does not grow with every system.
- **Text** (29): the rule that every name and line comes from a keyed table
  lives in Interface foundation, from the first piece of content. Localisation
  readiness (43) is delivery only. Written: `interface-foundation.md`, rules
  31 to 38.
- **Held buttons** (1, 8): alternatives to holding several buttons at once are
  written into Input and Hero actions, not left to Accessibility options.
- **Tells and threat** (12, 13, 31): 12 owns behaviour and perception; 13 owns
  creature data and the too-strong rule; 31 owns how both are shown.
- **Device pictures** (1, 29, 44): 1 identifies the active device; 29 draws the
  button pictures; 44 only supplies the store's own. Written:
  `interface-foundation.md`, rules 26 to 30.
- **Money** (22): Items, equipment and inventory owns it.

Unverified until the documents settle them: whether Hero menus (32) assign
actions and so depend on 8; whether music reacts to combat (37 on 12); whether
weather affects what creatures perceive (45 on 12 and 46); whether Accessibility
options also needs 2, 4 and 36. Not assessed by the review: whether the engine
can give objects identities that survive scene edits, and can load areas while
keeping far landmarks in view. Both belong to ADRs.

---

## Recommended Design Order

Dependencies first, then tier. Effort is design effort only: S = 1 session,
M = 2-3 sessions, L = 4 or more.

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | 1 Input and bindings | MVP | Foundation | game-designer, ux-designer, gameplay-programmer | M |
| 2 | 6 Game flow | MVP | Core | systems-designer, gameplay-programmer | S |
| 3 | 7 Heroes and party | MVP | Foundation | game-designer, systems-designer, art-director | M |
| 4 | 36 Sound playback and mix | MVP | Core | game-designer, audio-director, sound-designer | S |
| 5 | 2 Party movement and camera | MVP | Core | game-designer, ux-designer, gameplay-programmer | M |
| 6 | 9 Hits, damage and defence | MVP | Core | game-designer, systems-designer, ai-programmer | M |
| 7 | 29 Interface foundation | MVP | Core | game-designer, ux-designer, ui-programmer, art-director | L |
| 8 | 10 Conditions | MVP | Feature | game-designer, systems-designer | S |
| 9 | 8 Hero actions | MVP | Feature | game-designer, systems-designer, ux-designer, gameplay-programmer | L |
| 10 | 12 Creature behaviour (first pass) | MVP | Feature | game-designer, ai-programmer, systems-designer | L |
| 11 | 13 Creature roster and threat reading | MVP | Feature | game-designer, systems-designer, art-director | L |
| 12 | 30 HUD | MVP | Presentation | game-designer, ux-designer, ui-programmer, art-director | M |
| 13 | 31 Combat presentation and feedback | MVP | Presentation | game-designer, ux-designer, art-director, technical-artist, sound-designer | L |
| 14 | 4 Period rendering | Vertical Slice | Core | systems-designer, engine-programmer, technical-artist, art-director | M |
| 15 | 26 World state and object identity | Vertical Slice | Foundation | systems-designer, gameplay-programmer, engine-programmer | M |
| 16 | 3 World structure and area loading | Vertical Slice | Core | systems-designer, engine-programmer, level-designer | L |
| 17 | 27 Save and load | Vertical Slice | Core | systems-designer, gameplay-programmer, engine-programmer | M |
| 18 | 5 Interaction | Vertical Slice | Feature | game-designer, ux-designer, gameplay-programmer | S |
| 19 | 14 Shortcuts and mechanisms | Vertical Slice | Feature | game-designer, level-designer, gameplay-programmer | M |
| 20 | 15 Rest shrines, defeat and return | Vertical Slice | Feature | game-designer, systems-designer, level-designer | M |
| 21 | 47 Creature population, with the second pass of 12 | Vertical Slice | Feature | game-designer, ai-programmer, systems-designer | M |
| 22 | 38 People and conversation | Vertical Slice | Feature | game-designer, narrative-director, writer | M |
| 23 | 22 Items, equipment and inventory | Vertical Slice | Feature | economy-designer, systems-designer, game-designer | L |
| 24 | 11 Spells and schools | Vertical Slice | Feature | game-designer, systems-designer, art-director | L |
| 25 | 24 Attrition and supplies | Vertical Slice | Feature | economy-designer, systems-designer, game-designer | M |
| 26 | 18 Skills and masters | Vertical Slice | Feature | game-designer, systems-designer, economy-designer | L |
| 27 | 37 Music and signature sounds | Vertical Slice | Feature | game-designer, audio-director, sound-designer | M |
| 28 | 39 Staged entrances | Vertical Slice | Feature | game-designer, narrative-director, art-director | M |
| 29 | 32 Hero menus | Vertical Slice | Presentation | game-designer, ux-designer, ui-programmer, art-director | L |
| 30 | 28 Settings | Alpha | Core | systems-designer, gameplay-programmer | S |
| 31 | 45 Region atmosphere and weather | Alpha | Feature | systems-designer, art-director, technical-artist | M |
| 32 | 23 Placed rewards and loot | Alpha | Feature | economy-designer, systems-designer, level-designer | M |
| 33 | 25 Trade and services | Alpha | Feature | economy-designer, systems-designer, game-designer | M |
| 34 | 17 Villain encounters | Alpha | Feature | game-designer, ai-programmer, narrative-director | L |
| 35 | 20 Danger gradient and encounter placement | Alpha | Feature | game-designer, systems-designer, level-designer | L |
| 36 | 16 The sanctuary | Alpha | Feature | game-designer, level-designer, narrative-director | M |
| 37 | 19 Party creation | Alpha | Feature | game-designer, systems-designer, ux-designer | M |
| 38 | 21 The sealed heart | Alpha | Feature | game-designer, narrative-director, level-designer | M |
| 39 | 33 Map | Alpha | Presentation | game-designer, ux-designer, ui-programmer | M |
| 40 | 34 Conversation and service screens | Alpha | Presentation | game-designer, ux-designer, ui-programmer | M |
| 41 | 35 Title and system menus | Alpha | Presentation | game-designer, ux-designer, ui-programmer | S |
| 42 | 40 Journal | Alpha | Presentation | game-designer, narrative-director, writer | S |
| 43 | 41 Onboarding | Alpha | Polish | game-designer, ux-designer | M |
| 44 | 42 Accessibility options | Alpha | Polish | game-designer, ux-designer, accessibility-specialist | M |
| 45 | 43 Localisation readiness | Alpha | Polish | systems-designer, localization-lead | S |
| 46 | 46 Set-piece stealth | Full Vision | Feature | game-designer, ai-programmer, level-designer | S |
| 47 | 44 Store platform integration | Full Vision | Polish | systems-designer, engine-programmer, release-manager | S |

Design effort by tier, counting S as 1 session, M as 2.5 and L as 4:

| Tier | Systems | S | M | L | Sessions |
|---|---|---|---|---|---|
| MVP | 13 | 3 | 5 | 5 | about 36 |
| Vertical Slice | 16 | 1 | 10 | 5 | about 46 |
| Alpha | 16 | 4 | 10 | 2 | about 37 |
| Full Vision | 2 | 2 | 0 | 0 | 2 |
| Total | 47 | 10 | 25 | 12 | about 121 |

How long a session takes has not been measured.

The order of the systems not yet written was checked at the mapping pass of
2026-12-12 and stands: every relation added then points to a system that is
already written, or to one that comes earlier in this order.

---

## Circular Dependencies

Four two-way relationships were found when the map was first drawn, and
broken by giving one side the shared rule:

- **Hits, damage and defence (9) <-> Conditions (10)**: a condition can deal
  damage and a hit can apply a condition. 9 owns the damage rule; 10 depends on
  9. Applying a condition on a hit is done by the acting system (8, 11 or 12),
  which depends on both.
- **Hero actions (8) <-> Items, equipment and inventory (22)**: a weapon shapes
  an action, but an action needs no item to exist. 8 owns the action
  definition; 22 depends on 8.
- **Rest shrines, defeat and return (15) <-> Attrition and supplies (24)**: rest
  restores what attrition drains, and rest may cost supplies. 15 owns the rest
  event; 24 depends on 15 and owns every cost and restore amount.
- **Danger gradient (20) <-> Placed rewards (23) and Skills and masters (18)**:
  danger sets where rewards go, and rewards set how much danger is survivable.
  18 and 23 own reward kinds and their value scale; 20 depends on them and owns
  the pairing of danger with reward value.

Four more two-way relationships were found when the thirteen documents were
written and reviewed (recorded 2026-12-12). Both documents of each pair exist
and each names the other, so none of them blocks the design order. They are
relations between designs, not calls between pieces of code: in the build the
lower system announces what happened and never calls the upper one, and the
architecture record says how for each.

- **Input and bindings (1) <-> Game flow (6)**: Game flow names the input
  context for each mode and phase, and answers a lost controller and lost
  focus that Input reports (hard); Input takes its base context and the
  interface clock from Game flow (soft). Game flow owns the mapping from
  mode to context; Input knows contexts and nothing of modes.
- **Input and bindings (1) <-> Interface foundation (29)**: the interface is
  worked through Input's actions (hard); the binding screen is drawn with the
  interface's kit (soft). Input owns the actions and the bindings as data; the
  screen that shows them belongs to the interface.
- **Party movement and camera (2) <-> Sound playback and mix (36)**: Sound
  places the listener at the party's view (hard); movement asks for footfalls
  (soft). Movement announces a step; Sound reads where the view is.
- **Hits, damage and defence (9) <-> HUD (30)**: the HUD shows what Hits
  decided (hard). Hits names the HUD (hard) because its promise, that every
  blow has a reason the player can name, is not kept unless the plate shows
  which hero the blow fell on. Hits owns every outcome and announces it; the
  HUD owns how it is shown.

Three more were recorded on 2026-12-12 after the second cross-document run
(rulings R73, R76 and R78; they stand until the owner overrules them). Both
documents of each pair exist and each names the other.

- **Game flow (6) <-> Interface foundation (29)**: the interface adds the
  Notice mode and follows Game flow's modes and clocks (hard); Game flow's
  notices (its rules 17 and 18) and the combat room's bare screens are drawn
  with the interface's kit (soft). Game flow owns the modes; the interface
  owns how a screen is drawn.
- **Hero actions (8) <-> Game flow (6)**: Hero actions runs on Game flow's
  clocks and modes (hard); in the combat room only, Game flow's bare pause
  screen shows the draught rows of Hero actions' rule 24a (soft). Game flow
  owns the screen; Hero actions owns the draughts.
- **HUD (30) <-> Combat presentation and feedback (31)**: Combat
  presentation builds a blow's telling round the plates and draws its edge
  mark on the HUD's frame (hard); the HUD's tick takes its slot's note from
  Combat presentation's `ready_steps` (soft). The HUD owns the plates and
  the tick; Combat presentation owns the notes.

One cycle and four loops were found at the mapping pass of 2026-12-12, when
the relations of the Next Steps' mapping items were added to the "Depends On"
column. The documents of 3, 4, 5, 26 and 28 are not yet written; each must
keep the split below when it is.

- **Party movement and camera (2) -> World structure and area loading (3) ->
  Period rendering (4) -> 2**: all three links are hard. 2 reads arrival
  points, each area's lowest point, deep water and the kind of ground from 3;
  3 depends on 4, as the map gave when it was first drawn; 4 draws the
  picture from 2's view and `view_fov`. 2 owns the view; 3 owns the areas and
  their ground; 4 owns the techniques of the picture. All three are in the
  Core layer, so no link points up the layers.
- **World structure and area loading (3) <-> Game flow (6)**: 3 would depend
  on Game flow, hard, to hand tasks to Loading and to add Crossing
  (proposed). Game flow reaches 3 only through soft links (29 and 36, and 8
  to 2 in the combat room). Game flow owns the modes; 3 adds its own and owns
  the areas.
- **Interaction (5) <-> Interface foundation (29)**: Interaction would depend
  on the interface, hard, because its prompt and its messages are kit pieces
  (proposed). The interface reaches 5 only through soft links (Game flow on 8
  in the combat room, and the HUD's say line on 5). The interface owns the
  kit; Interaction owns what the prompt says; the HUD only holds it.
- **Game flow (6) <-> Settings (28)**: Game flow would depend softly on
  Settings, which stores `pause_on_focus_loss` (proposed). Settings depends on
  1, 2, 29 and 36, and each of those reaches Game flow. Settings owns the
  registry and the stored values; Game flow owns what its option means and
  joins the registry, which adds nothing to Settings' own list.
- **World state and object identity (26) <-> Conditions (10)**: 26 depends
  softly on Conditions for the record of its rule 25. Conditions reaches 26
  through 2 (softly, and through 9 to 2), and 2 depends softly on 26. Every
  link back is soft. 26 owns identity and the save rule and holds no other
  system's data; Conditions owns its record.

The layers were redrawn on 2026-12-12 at the mapping pass (Dependency Map).
Every hard dependency now points to its own layer or a lower one, except 9 on
30 (the pair above). Through that link the hard chain also runs from 30 to 8,
10 and 13 and back to 9; it is the same relation and is broken the same way.

One deliberate exception to the tier order: **Creature behaviour (12)** is MVP
and depends on **World structure and area loading (3)**, which is Vertical
Slice. Its document is written in two passes. The first covers everything a
single room needs. The second, on creatures pursuing between areas, is written
with Creature population (47) after 3 exists.

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| 8 Hero actions, 12 Creature behaviour, 31 Combat presentation and feedback | Design | Four separately timed heroes with free movement may not feel good, especially on a controller. The concept makes this its go/no-go; failure returns to Pillar 4. | Designed first and built first as the combat room. Tune wind-ups against tells, and feedback against a playable room. |
| 3 World structure and area loading | Technical | Seamless crossing or a short load between regions is undecided. It shapes 12, 37, 39, 45 and 47. Far landmarks must stay in view either way. | Decide in an ADR written with this system's document, before the documents it shapes. Prove with the grey-box mountain. |
| 26 World state and object identity | Technical | Whether the engine can give objects identities that survive scene edits is unproven. 15 systems rest on it. | Prove early with the save-survives-a-world-edit test and an ADR; the proof should not wait for the document. |
| 7 Heroes and party | Design | 21 systems read it. If the rule for combining modifiers is unclear, it spreads into every one. | State the modifier rule in its document; review it with 9 and 10 before 8 is written. |
| 29 Interface foundation, 32 Hero menus | Scope | Menus for four heroes with full controller support are a large volume of screens. The three faces are not yet chosen, and every piece of the kit is a small painting. | Fix focus movement and the kit once in 29. Prove with one hero's equipment and spell screen before the rest. |
| 13 Creature roster and threat reading | Scope | Creature and animation volume through an unproven art pipeline. | Time three creatures through the full pipeline alongside the combat room, as the concept asks. |
| 20 Danger gradient and encounter placement | Design | Balance in a world with no scaling that can be walked in any order. | Design after rewards and skills exist; test from more than one road. |
| 15 Rest shrines, defeat and return, 24 Attrition and supplies | Design | What dying costs is undecided, and it prices the player's nerve. The concept asks for it "in the first system design". | Here that is system 15, with the cost owned by 24. The owner is asked at that point. No earlier document may assume an answer. |
| 37 Music and signature sounds | Scope | No source for music and signature sounds is identified. | Settle the route with the sound proof: one signature sound and one music cue. |
| 46 Set-piece stealth | Scope | Tentative. It could grow into a full stealth system. | Keep it a thin layer over 12's perception. Promote or cut on the owner's word. |

---

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 47 |
| Design docs started | 13 |
| Design docs reviewed | 13 (each read by reviewers who did not write it, on 2026-12-12: a first review, a second on the revised text, a closing check, a confirming check after the gate's fixes, and then a stamp after each later round of rulings, the confirming check and the stamps on what had changed; and four times across documents, `gdd-cross-review-2026-12-12.md`) |
| Design docs in review | 0 |
| Design docs approved | 13 (each log's last entry in `design/gdd/reviews/`, 2026-12-12: APPROVED, nothing blocking; the closing checks' recommended revisions and rulings R79 to R96 are applied) |
| MVP systems designed | 13/13 |
| Vertical Slice systems designed | 0/16 |

---

## Next Steps

- [ ] Design MVP-tier systems first, in the order above (`/design-system [system-name]` or `/map-systems next`)
- [x] After systems 1, 6 and 7 are designed, record the pace and re-estimate. Recorded 2026-12-08: all three were designed within one working day of agent time; the owner's hours were not measured. Writing the documents is not the slow step. The slow steps are the reviews, each of which the owner must start in a fresh session, and the owner's time for questions: the owner asked on 2026-12-08 for far fewer design questions and asked when a level can be seen. No calendar estimate is given from one day of data
- [x] Run `/design-review` on each completed GDD. Done 2026-12-12 for all thirteen and for the concept: two full reviews each by reviewers who had not written the document, then a closing check on the final text by the second reviewer; every last verdict is APPROVED (`design/gdd/reviews/<document>-review-log.md`). The recommended revisions in the closing entries were applied the same day, with rulings R79 to R90 from the phase gate; each second reviewer then confirmed the changes and stamped the final text (APPROVED, nothing blocking, all fourteen). Rulings R91 to R95 followed from the third and fourth checks across documents, the creative director's look at the gate and the review of the interface documents; each second reviewer stamps the text again after them (the last entry of each log)
- [x] When 31 Combat presentation and feedback is designed, decide whether it depends on 1 Input and bindings (vibration) and on 6 Game flow (slowing the world). Neither is listed here. Decided 2026-12-12 by system 31's document: yes to both, softly (its rules 33 and 48). The dependency column gains them at the next mapping pass, with the others that document found. Done 2026-12-12 at the mapping pass.
- [x] At the next mapping pass, add the relations system 6's document found: 3, 15, 30, 32, 33, 34 and 36 use Game flow's modes or announcements; and decide whether Game flow stays in the Foundation layer now that it depends on 1. Done 2026-12-12 at the mapping pass. Game flow moved to the Core layer.
- [ ] Every system in the game world must say in its document that it measures time by Game flow's world clock (`design/gdd/game-flow.md`, rule 5)
- [x] At the next mapping pass, add the relations system 7's document found: 2 (walking speed as a stat), 23 (finds that raise an attribute), 27 (saving hero records) and 31 (hearing falls and rises) read Heroes and party, and 36 Sound playback and mix depends softly on it (it reads a hero's slot and `party_size`). Done 2026-12-12 at the mapping pass.
- [ ] Every document that turns an attribute into a bonus uses edge (`design/gdd/heroes-and-party.md`, formula 2), and every document that adds a modifier gives it a label, says whether it has a stack key and says what ends it (rules 13 to 15)
- [x] When 9 Hits, damage and defence is designed, decide whether blows roll to hit; Aim and Fortune in system 7 depend on the answer. Decided 2026-12-10 by the authoring agent, without asking the owner: no roll to hit. A blow lands if it touches; one roll decides glancing, solid or telling. Aim, Quickness and Fortune move that roll and Brawn adds harm (`design/gdd/hits-damage-and-defence.md`, rules 12, 15 and 24). The owner may overrule it
- [x] The owner ruled on system 9's decisions on 2026-12-12, verbatim: on a hero caught open taking a telling blow, "I dont like it"; on two rows chosen by the party's facing, "Dumb System."; on a fall costing 6% a metre, "Fall damage needs to be exponential". `design/gdd/hits-damage-and-defence.md` was rewritten to match: heroes are never open, a blow falls on any Standing hero, and a fall's cost doubles every 2.5 m. No roll to hit, and telling blows on open creatures, stand: the owner said nothing against them
- [ ] The owner has not seen the new fall figures in `design/gdd/hits-damage-and-defence.md` (nothing to 3 m, 5% just past it, 20% at 8 m, 80% at 13 m, everything from 13.8 m), nor said whether a fall may kill. The authoring agent chose that it may
- [ ] The owner has not seen what the look test settled on 2026-12-13 (ruling R100 in `design/gdd/reviews/cross-document-rulings-2026-12-12.md`): the light of a burst drawn at full, whole in its first frame, where that light stands, a soft card's life of 0.3 s and the dust card `scale` gains, and the proposed rule that the light the party carries fades with the party's sun share (point 7, marked proposed in the rows for systems 4 and 11). Shown to the owner in the look test's clip (`prototypes/owners-look-spike/`)
- [x] At the next mapping pass, add the relations system 9's document found: 30 HUD must show which hero a blow fell on and from which side it came; 3 World structure and area loading tells it when the party leaves an area; 32 Hero menus is the likely place to read the account of a blow. Done 2026-12-12 at the mapping pass.
- [ ] System 9 has interface requirements (which hero a blow fell on, the account of a blow): run `/ux-design` for those before writing epics. It also asks for hit marks, flinches and sounds: run `/asset-spec system:hits-damage-and-defence` once the art bible is approved
- [ ] System 7 has interface requirements (hero plates, the hero sheet and its breakdown of every number): run `/ux-design` for those screens before writing epics. It also asks for portraits, voice sets and calling marks: run `/asset-spec system:heroes-and-party` once the art bible is approved
- [ ] System 1 has interface requirements (the bindings screen, input options, prompts that follow the device): run `/ux-design` for those screens before writing epics
- [ ] System 29 was designed on 2026-12-12 with no question to the owner. The owner saw its first mock-up the same day and rejected the look ("i dont like the UI. its not beaitiful and diagetic. doesnt fit the game world. font too pixelated. not the style i was going for."). The document was rewritten that day: the interface is a smooth layer of made things (oak, brass, vellum) with pen and book lettering, drawn at the screen's own resolution. The owner's verdict on the second mock-up (`prototypes/interface-mockup/shots/`), the same day: "map and compass looks bad. rest is really cool". So that is the style meant. The map was redrawn at once as an inked sheet on an oak board with north as a drawn rose, and the owner has not yet seen it. Still unseen or unanswered: "diegetic" read as made of the world's things and not as placed in the scene; one rail or four boards for the party; three text sizes for reading text only; a held world shown undimmed behind a panel; a notice may stop a running world only in answer to the player's own press; typing on a controller uses a letter board
- [x] At the next mapping pass, add the relations system 29's document found: 29 depends softly on 36 (the kit's cues); 28 stores three options of 29; 5 Interaction depends on 29 (its prompt and its messages); 29 adds the Notice mode to Game flow; every system that shows words keeps them under text keys in its own group (`design/gdd/interface-foundation.md`, rule 32). By the key groups, 7 Heroes and party, 8 Hero actions and 10 Conditions depend softly on 29, and 13 Creature roster and threat reading shares the text rule with it (neither depends on the other); 31 Combat presentation and feedback depends on 29 (the edge frame, its two interface pieces and `flash_max`); 4 Period rendering shares rule 1 with it (neither depends on the other). Done 2026-12-12 at the mapping pass.
- [ ] System 29 is the base of the interaction pattern library: run `/ux-design` for `design/ux/interaction-patterns.md` and for `design/accessibility-requirements.md` before writing epics. It also asks for three outline faces, a kit of painted pieces in every state, button pictures and ten cues: run `/asset-spec system:interface-foundation` once the art bible is approved
- [ ] System 10 was designed on 2026-12-12 with no question to the owner. Its decisions the owner has not seen: no dice at all (a clean blow lays a condition, a glancing blow does not, Grit or Spirit shortens it); one dose of each kind, and the stronger wins; harm over time can take a hero Down; a condition may take one hero's hand away for at most 8 s, only on a blow the feet could have answered and never twice running; no condition stops the feet; nothing is done to the picture; ten kinds, of which the combat room needs Poisoned, Hobbled and Dazed; Fevered and Cursed are ended by a cure only (`design/gdd/conditions.md`, Open Questions)
- [x] At the next mapping pass, add the relations system 10's document found: 10 depends on 6 Game flow (the world clock) and softly on 29 Interface foundation (the `cond.` text keys and the marks); 15 Rest shrines, defeat and return, 24 Attrition and supplies, 31 Combat presentation and feedback and 47 Creature population depend on 10. System 10 also adds two stats (`hold_body`, `hold_mind`) and one kind of harm (`venom`) that systems 13 and 22 must give figures for. Done 2026-12-12 at the mapping pass.
- [ ] System 10 has interface requirements (marks, pips and a stepped clock on each hero plate; the whole list on the hero sheet): run `/ux-design` for the HUD and the hero sheet before writing epics. It also asks for ten marks, two more portrait states for every hero (ailing, addled) and a set of cues: run `/asset-spec system:conditions` once the art bible is approved
- [ ] System 8 was designed on 2026-12-12 with no question to the owner. Its decisions the owner has not seen: a heavy blow breaks a hero's wind-up, which costs the act in hand and no extra harm (the owner ruled out "a hero caught exposed" the same day, and may not want the lost act either); a press that cannot act does nothing and says why, with no fallback to an ordinary attack; every hero has a second act, the Warden's is a shield, and the player's words proposed for the two buttons are "Strike" and "Art"; mana is spent when a spell goes off, not when it is begun; a swing at empty air costs a quarter more recovery; a press with nobody ready is remembered for 0.15 s and costs nothing; cover is the heroes' only guard; getting up costs 3 s, and a use from a menu in a stopped world costs 2 s, three uses at most; nothing about a hand is saved; drawing a bow slows the party's step by a quarter until the arrow flies (ruling R92) (`design/gdd/hero-actions.md`, Open Questions)
- [ ] System 8's own sign-off stands at CONCERNS, with four recorded: whether walking backwards while shooting is too strong, which the creative director at the phase gate would not leave to play, so a bow's draw now slows the party by a quarter (ruling R92) and the combat room tunes the amount; whether waiting for the moment beats pressing as soon as a hand is ready, which rests on systems 12 and 13 and is the concept's go or no-go; whether stopping the world to use things should be refused in a fight; whether the Warden's cover is too safe. Systems 12 and 13 must give creatures tells and openings that the first wind-ups (0.25 s to 1.1 s) can be timed against
- [x] At the next mapping pass, add the relations system 8's document found: 8 depends on 6 Game flow (the world clock and the modes) and softly on 29 Interface foundation (the `act.` text keys); 12 Creature behaviour, 13 Creature roster and threat reading and 32 Hero menus depend softly on 8. System 8 also adds one hero stat (`haste`), and its eight first acts are stand-ins until 11 Spells and schools and 22 Items, equipment and inventory give the real ones. Done 2026-12-12 at the mapping pass.
- [ ] System 8 has interface requirements (each hero's hand on its plate with a wind-up fill that tracks the real time, who is up, the reason a press is refused): run `/ux-design` for the HUD before writing epics. It also asks for six looks of the action-state shape, the sign for who is up, a shield sign, traces in the world for each kind of blow, and wind-up, release, whiff, ready, break and fizzle sounds: run `/asset-spec system:hero-actions` once the art bible is approved
- [ ] System 12 was designed on 2026-12-12 with no question to the owner (first pass: everything one room needs). Its decisions the owner has not seen: nothing is left to chance, so a creature chooses its blow by where the party stands; a creature cannot stop or aim again once its tell has begun, and does not dodge, block or read the heroes; a blow the party stepped out of leaves a longer opening; an ambushed creature and a sleeping one are open, one walking home is not; a heavy blow breaks a tell, never twice running; a creature that gives up keeps its wounds, and shooting it from beyond its ground is allowed; slow steps are quieter and standing still is silent; creatures that bar the way do not chase and are never placed across the only way out; at most two tells at once and one blow in any half second; the fastest creatures cannot be outrun, and retreat works by how far a creature follows (`design/gdd/creature-behaviour.md`, Open Questions)
- [ ] System 12's own sign-off stands at CONCERNS, with four left open: a creature too strong to face can be worn down from safety, which strains Pillar 2; the first figures leave a tenth of a second to step aside from the fast creature and let a party that backs away ignore the slow one; whether getting away from a creature that is both fast and too strong works rests on system 13's figures; and that tells can be read with no meter rests on poses and sounds that systems 13 and 31 have yet to make
- [x] At the next mapping pass, add the relations system 12's document found: 12 depends on 6 Game flow (the world clock) and 7 Heroes and party (the stat catalogue), and softly on 8 Hero actions ("act released", heard as noise); 30 HUD and 31 Combat presentation and feedback depend on 12. System 12 also adds one creature stat (`move_speed`), and its three profiles and five acts are stand-ins until 13 Creature roster and threat reading gives the real ones. 13 must give for each kind of creature its body, stats and the weight of each blow, and say whether it is never open, bars the way or stands alone. Done 2026-12-12 at the mapping pass.
- [ ] System 12 has no interface requirements of its own. It asks for poses and sounds: for each kind of creature seven held poses beyond rest and walk, and for each act a wind-up, its locked form and a release; and a developer's overlay of every creature's mind, hand and senses: run `/asset-spec system:creature-behaviour` together with 13 and 31 once the art bible is approved
- [ ] System 13 was designed on 2026-12-12 with no question to the owner. Its decisions the owner has not seen: a creature's health is never a bar or a number, but three states of its body and one word; looking at a creature for a third of a second gives its name and one of four words, slight, a fair fight, dangerous or not today, worked from its heaviest blow against the party as it is now; nothing about a creature scales to the party; there are no small deadly creatures, since mass is held to rank; what is too strong is never fast and never the one to surprise the party; the heavier the blow, the longer its tell; no one blow ends a fresh party; killing earns nothing by itself; what bars a road cannot be put to sleep, dazed, frightened, hushed or blinded; and a fourth creature, too strong for the first party, is added to the combat room (`design/gdd/creature-roster-and-threat-reading.md`, Open Questions)
- [ ] System 13's own sign-off stands at CONCERNS, with four left open: the reading of "too strong" is finished by a word in the interface, which the owner's verdict on the interface may overrule; the word counts one creature's heaviest blow and says nothing of packs or long fights; the first too-strong creature can be killed by more than three hundred arrows from beyond its reach, and by nerve only on paper, until 24 Attrition and supplies prices arrows and time; and a gate that is always slow, long in its tells and seen first may be tame
- [x] At the next mapping pass, add the relations system 13's document found: 13 depends on 2 Party movement and camera (the view line) and uses 6 Game flow's world clock, and depends softly on 8 Hero actions (the first party's acts are its second yardstick) and 36 Sound playback and mix (the Effects group and the rule on warnings that loop); 30 HUD depends on 13 (it draws the read); 32 Hero menus and 40 Journal would depend softly on 13 if a book of creatures is wanted. System 13 also adds one creature stat (`max_health`), keeps its words under the text group `creature.`, and adds a fourth kind, the `loomer`, to the combat room's three. 47 Creature population must run two checks on a placement: one creature in a pack whose blow bars acts, and a clear sight of every rank 4 or 5 creature from 40 m. Done 2026-12-12 at the mapping pass.
- [ ] System 13 has interface requirements (one line of words for the creature that is looked at: its name, a standing word and a hurt word; and nothing drawn on a creature): run `/ux-design` for the HUD before writing epics. It also asks, for each kind, for two hurt offsets of the body, a death fall and a lying pose, a cry of pain, a failing breath and a death sound, and that the part a creature strikes with show what its blow carries: run `/asset-spec system:creature-roster-and-threat-reading` together with 12 and 31 once the art bible is approved
- [ ] System 30 was designed on 2026-12-12 with no question to the owner. Its decisions the owner has not seen: the party is four separate oak boards standing together at the foot of the picture, under half its width, and not one rail; no number of health, mana or harm is on the HUD; a hero with no mana has no second tube; a hero's health band shows as bites broken out of the board's upper edge; each hand's state is a brass lozenge with seven looks (ready, winding up, held, spent, broken, down, barred); who is up is shown by a brass yoke carrying the two act buttons; words have three fixed places (the player's own refusals directly above the party, the game's messages in the upper left, the creature looked at as one line at the head of the picture); an aim mark only while a press would aim; three brass keys in the lower corners; the upper right corner kept empty for the map; the plates stay in view under a panel and everything is put away under a sheet or in a staged mode. Each is in `design/gdd/hud.md`, Open Questions, for the owner to overrule
- [ ] System 30's own sign-off stands at CONCERNS, with four left open: the owner called the second mock-up "really cool", its map apart (2026-12-12), but no picture exists of this layout, whose boards stand closer together; Pillar 4's reading rests on seven looks of one small shape being told apart from the corner of the eye, which only the combat room can show; no numbers on the plates departs from the party games this one looks back to; and a permanent rise of an attribute, the reward Pillar 3 is built on, shows as one passing line
- [ ] Make a new picture of the HUD by system 30's rules before `/ux-design` (the mock-up in `prototypes/interface-mockup/` has the boards further apart and no yoke, studs, bites or tide mark), and show it to the owner
- [x] At the next mapping pass, add the relations system 30's document found: 30 depends on 6 Game flow (the level in force and the interface clock), 9 Hits, damage and defence (which hero a blow fell on, how cleanly, and a stagger) and 13 Creature roster and threat reading (the read), and softly on 1 Input and bindings, 5 Interaction (the prompt on the say line), 28 Settings (one option, `aim_mark`) and 36 Sound playback and mix; 32 Hero menus depends softly on 30 (it must show every number the HUD leaves out) and so does 42 Accessibility options (it must ask for a place for captions). 30 adds two things to Interface foundation's kit, the action shape and the tide mark on a bar, and the text group `ui.hud.`. Done 2026-12-12 at the mapping pass.
- [ ] System 30 is the HUD: run `/ux-design` to write `design/ux/hud.md` from it, and `/ux-review` on that, before writing epics. It also asks the art for one hero board with three upper edges, eleven painted pictures for each hero (ten if the proposed `battered` is struck, ruling R82), seven looks of the action shape, two glass tubes, the yoke, a shield sign, vellum slips and three key marks; run `/asset-spec system:hud` once the art bible is approved
- [ ] System 31 was designed on 2026-12-12 with no question to the owner. Its decisions the owner has not seen: nothing of the party is drawn in the world, so no hands, no weapon at the foot of the picture, no body and no shadow; no blood, a struck creature throws off pieces of its own stuff (scales, rags, moss, mud); nothing is drawn on or over a creature, so a creature's conditions show on its body (a drip, a limp, a sway) and as marks on the read tag while it is looked at, which changes what Conditions asked for; the side a blow came from is an iron wedge on the left or right edge of the picture, higher for a blow from ahead, lower and barbed for one from behind, with no red and no wash; the view kicks a little when the party is struck, under an option that starts On; the world slows for a moment in three cases only (a hero falls, a creature that was Dangerous or Not today dies, a telling blow lands on an open creature), under an option that starts On and never more often than once in three seconds, except for a fall; numbers for harm are an option that starts Off; the Grave cue sounds once on entering Grave and not at each blow; heroes cry out when hurt, at most two to a blow; every wind-up sound, a hero's or a creature's, is put together to the exact length of its act so that the release can be timed by ear, and a creature's open part is heard as well as seen. All are in `design/gdd/combat-presentation-and-feedback.md`, and the owner can overrule any of them
- [ ] System 31's own sign-off stands at CONCERNS, with five left open: timing by ear, which is Pillar 4's test, rests on sounds nobody has heard, alone or four at once; with the sound off a hero's wind-up is read on the plate alone, where the document's own Player Fantasy says the fight must not live; the world slows for a telling blow on an open creature although the Player Fantasy turns away from hit-stop on every strike; no arc, piece, card, ring or edge mark has been drawn or built, so Pillar 5 is served by description only; and the sound list asks for about 150 recordings
- [ ] Make a picture of system 31's edge mark with the HUD's new picture, and build one struck creature's hit effect in a look test before the combat room, and show both to the owner
- [x] At the next mapping pass, add the relations system 31's document found: 31 depends on 7 Heroes and party (bands, falls, slots and voice sets), 10 Conditions (laid, not laid, tick, ended), 12 Creature behaviour (what a creature announces), 29 Interface foundation (the edge frame, the kit, interface motion and the flash limit), and softly on 1 Input and bindings (vibration), 2 Party movement and camera (the view, for the kick), 6 Game flow (the two clocks and the slowed moment) and 28 Settings (four options: `harm_numbers`, `view_kick`, `slowed_moments`, `bright_effects`); it will depend on 4 Period rendering, which draws its pieces and cards; 11 Spells and schools depends softly on 31 (each spell names a `look` and the stuff of its ring and burst) and so does 32 Hero menus (a hero's page shows that hero's lines of the account of blows). 31 asks 13 Creature roster and threat reading for a `stuff` word on each kind and a limp offset for each kind that walks, and asks 30 HUD for four additions (a row for the edge marks, the cleat, condition marks on the read, two messages), all of which are written into those documents. Done 2026-12-12 at the mapping pass.
- [ ] System 31 puts one piece on the picture, the edge mark, and four options on the options screen: run `/ux-design` for the HUD with it, and for the options when 28 Settings is designed. It asks the art for four sets of soft cards, four flying things, about twenty thrown pieces and two interface pieces: run `/asset-spec system:combat-presentation-and-feedback` once the art bible is approved. Its rule 46 is the list of every fighting sound, 142 definitions (34 of them Tell or above) over about 150 recordings: give it to `/team-audio` with Sound playback and mix
- [x] At the next mapping pass, add to the rows of systems not yet written the dependencies that the written documents declare for them and that those rows do not show yet (found by the cross-document review, 2026-12-12; each checked against the document's own line that day). These rows are not edited until then. Many of the documents mark them "would" or "proposed"; that is noted where it applies. Hard: 3 World structure and area loading on 6 Game flow (`game-flow.md` line 727, "would"); 4 Period rendering on 2 Party movement and camera (`party-movement-and-camera.md` line 951); 5 Interaction on 29 Interface foundation (`interface-foundation.md` line 1373, "would"); 15 Rest shrines, defeat and return on 2 (`party-movement-and-camera.md` line 952) and on 6 (`game-flow.md` line 729, "would"); 27 Save and load on 2 (`party-movement-and-camera.md` line 953) and on 7 Heroes and party (`heroes-and-party.md` line 895, "would"); 28 Settings on 29 (`interface-foundation.md` line 1372); 39 Staged entrances on 2 (`party-movement-and-camera.md` line 957; added to row 39 on 2026-12-12 after that document's second review). Soft: 11 Spells and schools on 31 Combat presentation and feedback (`combat-presentation-and-feedback.md` line 1572); 15 on 10 Conditions (`conditions.md` line 1101, proposed); 23 Placed rewards and loot on 7 (`heroes-and-party.md` line 894, "would"); 24 Attrition and supplies on 10 (`conditions.md` line 1102, proposed); 28 on 2 (`party-movement-and-camera.md` line 955); 32 Hero menus on 8 Hero actions (`hero-actions.md` line 1192, proposed), on 9 Hits, damage and defence (`hits-damage-and-defence.md` line 1359, "would"), on 13 Creature roster and threat reading (`creature-roster-and-threat-reading.md` line 1086, "would", if a book of creatures is wanted) and on 31 (`combat-presentation-and-feedback.md` line 1573); 35 Title and system menus on 36 Sound playback and mix (`sound-playback-and-mix.md` line 916, "would"); 39 on 36 (`sound-playback-and-mix.md` line 911, "would"); 40 Journal on 13 (`creature-roster-and-threat-reading.md` line 1086, "would", if a book of creatures is wanted); 42 Accessibility options on 2 (`party-movement-and-camera.md` line 958) and on 36 (`sound-playback-and-mix.md` line 913, "would"); 47 Creature population on 10 (`conditions.md` line 1105, proposed). Line numbers are as of 2026-12-12 and may move. Two more, found by the second cross-document run (2026-12-12), so that the pass sees the whole set: Game flow on 28 Settings, soft (`game-flow.md` line 855, "would use it": it stores `pause_on_focus_loss`, and the document says this adds nothing to Settings' own list); and 26 World state and object identity on 10 Conditions, soft, with 27 Save and load (`conditions.md` line 1145: the record of its rule 25, covered by the index's rule that every document says what it saves). Done 2026-12-12 at the mapping pass.
- [ ] Run `/gate-check technical-setup` when the 13 MVP systems are designed and reviewed
- [ ] Prove the highest-risk systems early: the combat room first, then the grey-box mountain and the save that survives a world edit
