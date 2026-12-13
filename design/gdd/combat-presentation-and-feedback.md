# Combat Presentation and Feedback

> **Status**: Approved
> **Author**: the owner and the studio's agents (authoring agent, 2026-12-12)
> **Last Updated**: 2026-12-13
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4, Free Feet, Four Committed Hands; Pillar 2, Danger Is the Only Gate; secondarily Pillar 5, A 1999 Showpiece
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-12. The check was run by the authoring agent against the pillars, as the design skill requires, and the concerns were accepted by the same agent on the owner's standing instruction to decide without asking; no separate reviewer has read this document and the owner has not seen it. Nothing was found that contradicts a pillar. Five concerns stand, and each is in Open Questions: (1) Pillar 4's promise that a release can be timed without watching the interface rests on a wind-up sound cut to length, on two crests and on one lock knock, and nobody has heard any of them, alone or four at once (rules 11, 12 and 39); (2) with no hands in the picture (rule 5), a player with the sound off reads a hero's wind-up on the plate alone, which is where Player Fantasy says the fight must not live; (3) Player Fantasy turns away from hit-stop on every strike, and rule 48 still slows the world for a telling blow on an open creature, held rare only by `slow_gap`; (4) Pillar 5 is served here by description only: no arc, piece, card, ring or edge mark has been drawn or built; (5) the list asks for about 150 recordings for four heroes and four kinds of creature, which is large for this project. Nine decisions of tone that the owner has not seen are listed in the Overview and head the Open Questions.

## Summary

Combat presentation and feedback is what a fight shows and sounds like,
apart from the hero plates: a wind-up sound built to the exact length of
each act so that a release can be timed by ear, an arc, an arrow or a ring
out in the world, pieces of the struck creature's own stuff, an iron mark
at the edge of the picture for the side a blow came from, and the cues of a
hero hurt, fallen and raised. It decides nothing and draws nothing on or
over a creature; there are no hands on screen, no blood, no red wash and,
unless the player asks, no numbers.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Hero actions, Hits damage and defence, Creature behaviour, Sound playback and mix, HUD`

## Overview

Combat presentation and feedback is everything a fight shows and sounds
like, apart from the four hero plates. It owns the sound of each act and of
each blow, the trace a swing leaves in the air, the arrow and the stone in
flight, the ring where a spell will fall, what flies off a struck creature,
the mark at the edge of the picture that says which side a blow came from,
the small kick of the view, the rare slowed moment, and the cues that go
with a hero being hurt, falling and rising. It also keeps two lists that
the other fighting systems left open: the `look` words that turn an act
into poses and sounds, and the definitions of every fighting sound.

It decides nothing. Hero actions says when an act begins, is released, is
broken. Hits, damage and defence says what a blow did. Creature behaviour
and the creature roster say what a creature is doing and how hurt it is.
Conditions says what was laid and what ended. This system listens to those
announcements and answers each in the same frame with a picture and a
sound. Switched off, the fight comes out the same (with the slowed moments
off, rule 2); it is only harder to read.

The game has no hands on screen. There is no sword at the foot of the
picture and no arm that swings it, which is how the 1998 party games this
one looks back to were drawn, and it is the owner's party of four seen
through one pair of eyes. So a hero's act is told in three places and no
others: on that hero's plate (the HUD's), by ear from that hero's side of
the picture, and by what the act does out in the world. This document is
the second and the third.

Why it exists as its own system: Pillar 4 asks that "each hero's attack or
spell is a separate, committed, timeable act", and Pillar 2 that a creature
"must read as too strong before it is fought". Both are promises about what
the player can perceive. The rules that make an act committed are in Hero
actions; whether the player can *feel* the commitment, and time a release
against a creature's tell without watching the interface, is decided here.
The concept's test for the combat room is exactly that.

What it is not. It is not the plates, the say line or the messages (30 HUD).
It is not the mix, the voice budget or the ducking (36 Sound playback and
mix, which plays what this system names). It is not the poses themselves:
Creature behaviour and the roster list the poses a kind must have, and this
document adds only what is seen and heard around them. It is not music.

**Decisions taken here that the owner has not seen.** Each can be overruled.

- **No hands, no weapon, no body and no shadow** for the party (rule 5).
- **No blood.** A struck creature throws off its own stuff: scales, rags,
  moss, mud (rule 24).
- **Nothing is drawn on or over a creature.** A creature's conditions show
  on its body, and as marks on the read tag while it is looked at, not as
  marks floating above it (rules 6 and 42).
- **The mark for a blow's side sits on the left or right edge of the
  picture**, higher for a blow from ahead and lower for one from behind,
  where it changes shape (rule 29).
- **The view kicks a little when the party is struck**, under an option
  that is on at the start (rule 32).
- **The world slows for a moment in three cases only**: a hero falls, a
  creature that mattered dies, a telling blow lands on an open creature.
  Under an option, on at the start, and never more often than once in
  `slow_gap` (rule 48).
- **Numbers for harm are an option, off at the start** (rule 28).
- **The Grave cue sounds once**, on entering Grave, and is not repeated at
  each blow (rule 35).

## Player Fantasy

**I fight by ear and from the corner of my eye, and a blow that lands feels
like the thing it hit.**

The feeling this system serves is the one the old first-person party games
almost had and action games of the same years found: the *weight* of an
exchange. Not numbers rising off a monster. The creak before the Mossback's
arm comes down, the half-second in which the feet decide, the thud and the
clods of moss when Corm's great blow lands in the opening that follows.

A moment as it should play:

> The Mossback's shoulders go up and back and a long wet creak starts under
> it, rising. I know that sound: it is the smash, and it is as long as the
> smash. I am already walking backwards. Somewhere in the creak there is a
> knock, the arm is committed, and I stop minding it. It comes down on
> nothing, with a different sound, the sound of a miss, and a fan of dust
> jumps off the ground a pace short of me. Then the creature sags and
> groans: open.
>
> Corm has been winding up since the knock. His sound is left of middle,
> low and tightening, and it crests as the Mossback sags. The blow goes out:
> one arc in the air from his side, a deep hit with a tail on it, and green
> clods fly off the far shoulder. For a breath the world drags. To the
> right a string hums up and lets go: Wenna, without my looking.
>
> Something bites from behind. I hear it behind me, the picture nods, and
> low on the right edge a barbed iron tooth stands in from the frame. Turn
> right, a long way. Tobin's board has knocked; it was Tobin.

Nothing in that passage is read. No bar was watched and no number appeared.
The player timed two things by ear, learned a reach from a fan of dust, got
the reward for it as weight, and was told the side and the victim of a blow
from out of sight in one glance.

What the player should never feel: that the fight is happening in the
plates while the picture is a backdrop; that a hit was a spreadsheet event
("did that do anything?"); that the screen shouted (flashes, red washes,
shaking that makes aiming a guess); or that the game played a cartoon over
a creature's head to tell them something its body should have told them.

The reference feeling is the heavy, plain, legible hit of *King's Field*
and *Vagrant Story*: few effects, each one meaning one thing, and a sound
you could play the fight by. It is specifically not the modern habit of
confetti, damage numbers and hit-stop on every strike.

## Detailed Design

### Core Rules

#### What this system is

**1. What it owns.** Every picture and every sound a fight makes, with three
exceptions: the hero plates and the words (30 HUD), the made poses of
creatures (12 and 13 list them), and the mix (36). It owns:

- the list of `look` words for heroes' acts and for creatures' acts (rules
  9 and 10);
- the definition of every fighting sound (rule 46);
- what an act leaves in the world: the arc, the arrow, the ring, the burst;
- the moving lights its looks carry (rule 10a);
- what a blow does to what it strikes: pieces, dust, sparks;
- the mark at the edge of the picture for a blow on the party;
- the view kick, the slowed moment and every vibration asked for;
- numbers for harm, where the player has turned them on;
- the wording of the account of a blow;
- four options (rule 50).

**2. It listens, and decides nothing.** It acts only on what other systems
announce: Hero actions' rule 28, Hits' "strike resolved", "whiff" and
"staggered", Conditions' "laid", "not laid", "tick" and "ended", Creature
behaviour's rule 39, the roster's "hurt state changed" and "creature died",
Heroes and party's band, fall and rise. It changes no health, no aim and
nobody's place, and no time except the slowed moments of rule 48. Those
change when events happen on the wall clock, never what they do or their
order on the world clock. With `slowed_moments` Off, a fight run with this
system switched off has the same outcome, blow for blow, and the same
sounds are asked for by every other system.

**3. In the frame of the event.** Every picture begins, whole, in the frame
its announcement is made, and every sound is asked for in that frame.
Nothing eases in and nothing is shown ahead of its event. This is the art
bible's "Nothing may blur, smear or ease away the start of a wind-up",
applied to everything here.

**4. Two ways for everything that matters.** Every event whose sound is
marked Tell or above in rule 46 has a picture and a sound, and either alone
is enough. Nothing is told by colour alone, by sound alone, or by movement
alone.

| The player cannot | Still learns of | From |
|---|---|---|
| Hear | A creature's wind-up, lock and open part | Its poses (12) |
| Hear | A hero ready, broken, hurt, fallen, raised | The plate (30) |
| Hear | A blow from behind | The edge mark (rule 29) |
| See the creature (it is behind) | Its wind-up, lock, release, open part | Its placed sounds (rule 39) |
| See the plates (eyes on the creature) | Whose act is winding up and when it will go | The wind-up sound at that hero's slot (rules 11, 12) |
| Tell colours apart | Everything | Shape, place and pose; no meaning is carried by a colour |

**5. No hands, no weapon, no body, no shadow.** Nothing of the party is drawn
in the world: no arm, no weapon at the foot of the picture, no figure, no
shadow on the ground. A hero's act is told on the plate, by ear from that
hero's side, and by what it does out in the world. Hero actions allowed for
a drawn weapon ("nothing here may depend on it"); none is drawn. Party
movement asked whether the party has a shadow or a visible body; it has
neither.

**6. Nothing on or over a creature.** This is the roster's rule and the art
bible's "no markers in the world", kept here without exception in play: no
bar, ring, number, mark, outline or glow is drawn on, over or under a
creature. Two things stand outside it and are named so that they are not
taken for breaches: numbers for harm, which the player turns on (rule 28),
and the developer's overlays, which are not in the game (rule 53).
Conditions asked for a creature's conditions to be shown "as marks above
the creature"; they are shown on its body and on the read tag (rule 42).

**7. Made of the world's stuff.** An effect is a few pieces of something: a
chip, a scrap, a clod, a drop, a spark, a puff of dust, a tongue of fire.

- Solid pieces have thickness, as the art bible's amendment of 2026-12-10
  asks: nothing solid is a single sheet. This covers an arrow, a stone, a
  chip, a clod and a broken shaft.
- Soft things (dust, spray, smoke, fire, sparks, the streak of a swing) are
  flat cards that face the view, with soft edges that blend into the
  picture. Dust, spray and smoke blend smoothly and are see-through. Fire,
  sparks and magic add light to the picture. No card has a dithered edge.
- A card's picture is period-sized and is read with filtering, so it looks
  soft and never pixelated or sharp. Pillar 5's limit for each object holds
  for a card as for a piece.
- No glow is drawn on things: nothing is drawn as a halo on or round a
  creature or an interface piece. There is no bloom over the whole picture,
  no trail that smears, no coloured outline, no wash over the picture and no
  flash of the whole picture. A card of fire or of magic may itself be
  bright (rule 49), and its look may carry a light that falls on the world
  round it (rule 10a); that is light falling on things, not a glow drawn on
  one.
- Whether a thing throws a moving shadow is judged by its smallest width,
  not its length. A thing whose smallest width is under `shadow_min`,
  0.15 m, throws none. So an arrow in flight throws no shadow, and a thrown
  stone 0.2 m across and every creature throw one. No dark blob is drawn
  under a shot. If players in the combat room lose track of shots, the shot
  is made easier to see or its sound clearer; nothing is put under it.
- Nothing fades in. A card or a piece is at full strength in the frame it
  begins (rule 3). It may fade out over `fx_fade_out`, 0.12 s; at 0 it
  vanishes in one frame. The fade-out lies inside the thing's own time: it
  begins `fx_fade_out` before that time ends, or as the thing begins if its
  time is shorter. So every time this document gives still says when a
  thing is gone, and a trace is still gone at the end of `trace_time`
  (Creature behaviour's cap of 150 ms).
- These points are ruling R79 (cards, fades, glow) and ruling R80
  (shadows).

**8. The order of weight.** There are two orders: one for the drawing budget
and one for the ear.

**For the budget of rule 47.** When two things compete for room to be
drawn, the one higher in this list wins and the lower gives way.

1. A creature's wind-up and lock: what the player times the feet against.
2. A hero falls.
3. A creature's open part: the reward for reading the tell.
4. A blow on the party, and its side.
5. A hero ready, and a hero's act broken.
6. A hero's own wind-up and release.
7. A blow on a creature.
8. Conditions.
9. Everything else: idle sounds, spent shots, pieces lying on the ground.

A pose is never dropped.

**For the ear.** Sound decides who is heard and who is lowered by
importance alone (its rules 18 and 19), so the ear's order is the
importance rule 46 gives each sound, and this list does not govern it:

- Critical: a hero's fall (`hero.fall`).
- Tell: what a creature does that the feet answer (its hunting cry,
  wind-up, crest, lock knock and open part); a blow from behind; a blow
  without effect; a hero ready, broken, staggered, gone Grave, fallen
  (the fall line) or raised; a condition laid on a hero.
- Detail: a creature's idle, failing and giving-up sounds; flights and
  spent shots; stuff; the shield set down; mending; conditions' own
  sounds, ticks and ends.
- Action: every other sound of rule 46: acts, releases, blows, cries and
  the like.

A Tell is never lowered (Sound's rule 19), so a hero's fall lowers the
noise of the fight but never a creature's wind-up.

#### Looks

**9. The heroes' looks.** A `look` is one word on an act's definition (Hero
actions, rule 11). It chooses the act's wind-up sound, its release sound,
its whiff sound and what it leaves in the world. There are seven.

| `look` | Wind-up sound | Release sound | Whiff (rule 17) | Left in the world | Light (rule 10a) |
|---|---|---|---|---|---|
| `swing_light` | A short draw of breath and a creak of leather, rising | A quick cut of air | `act.whiff.light` | A slanting arc of 3 cards | None |
| `swing_heavy` | A long strain, low, tightening | A heavy rush | `act.whiff.heavy` | An arc of 4 cards from overhead down | None |
| `swing_wide` | A turning scrape that gathers | A long sweep of air | `act.whiff.heavy` | A flat arc of 5 cards across the whole stroke | None |
| `staff` | A dry rattle of wood, quickening | A knock of wood on air | `act.whiff.light` | A straight thrust of 2 cards | None |
| `bow` | The string drawn: a rising hum | The string let go | None: a spent shot plays only its `shot.spent.*` sound (rule 15) | The arrow (rule 15) | None: an arrow carries no light |
| `cast` | A gathering hiss, as of kindling catching | A dull cough of fire | None: the burst's `burst.fire` plays at its release whether or not it meets anything (rule 16) | The ring, then the burst (rule 16) | Yes, on the burst of fire: see rule 10a's table |
| `ward` | Wood and iron lifted | The shield set: one firm knock | None: a cover act strikes nothing, so it never whiffs | Nothing; the shield sign is the HUD's | None |

The eight first acts: `cut` is `swing_light`; `hew` is `swing_heavy`;
`sweep` is `swing_wide`; `rap` is `staff`; `loose` and `hamstring` are
`bow`; `kindle` is `cast`; `stand_over` is `ward`. Two acts of one hero may
share a look; their lengths differ, and rule 11 makes the sound as long as
the act.

**10. The creatures' looks.** A creature's act names a `look` as a hero's
does (Creature behaviour, rule 39, announces it). It chooses the family of
the wind-up pose, the wind-up and release sounds and the trace of rule 40.

| `look` | For | Outline in the wind-up | Wind-up sound |
|---|---|---|---|
| `bite` | `dart_bite` | Drawn back and low, head cocked | A thin rising rattle |
| `club` | `sling_club` | One arm up and back | A grunt and a swish gathering |
| `sling` | `sling_shot` | Arm out, the sling turning | A whirr that quickens |
| `charge` | `plod_charge` | Head down, weight back on the haunches | Pawing, and a long drawn breath |
| `smash` | `plod_smash` | Shoulders up and back, arm high | A long wet creak, rising |
| `reap` | `loom_sweep` | The whole body turned away, limb trailing | A groan of great weight turning |
| `stamp` | `loom_stamp` | One foot raised high | A slow intake, and silence at the top |

- Two acts of one kind never share a look. This is Creature behaviour's
  "two acts of one creature never share a wind-up pose", extended to the
  ear.
- A new kind may reuse a look. A new act that fits none adds a row here.
- The pose itself is the roster's asset. This table says what family it is
  in, so that the pose and the sound are made as one thing.
- None of these seven looks carries a light (rule 10a): they are blows of
  bodies, and the sling's stone is a stone. A later creature's look of fire
  or of magic carries one, by rule 10a.

**10a. Lights that move.** A look (a shot's, a burst's or an effect's) may
carry a light. The owner asked for it on 2026-12-12 (Open Questions). A
light is data on the look, in five fields:

- `light_colour`: its colour;
- `light_reach`: how far it lights, in metres;
- `light_strength`: how bright it is at its carrier, as a share of full
  sunlight on the same surface: at 1.0 a surface at the carrier is lit as
  brightly as the sun lights it;
- `light_fade`: in seconds, the time it takes to go out when its carrier
  ends;
- `light_start_share`: the share of its peak it has in the frame its
  carrier begins, when the carrier is drawn at full: 0 to 1 (ruling
  R100).

What it does:

- **It follows its carrier**, the shot, the burst or the effect, for as long
  as the carrier lasts, and then goes out over its `light_fade`. One
  carrier has one light, however many creatures it strikes. The light
  stands clear of what it lights: never inside a body, a wall or the
  floor, on the eye's side of the carrier's middle, and never more than
  half the way from there to the eye. How far toward the eye is the
  rendering record's figure (`light_stand_off`, in
  `docs/architecture/adr-0002-rendering-path.md`), not this document's.
  (Ruling R100.)
- **It comes on with its carrier, when the carrier is drawn at full.** In
  the frame its carrier begins, the light of a carrier drawn at full
  starts at `light_start_share` of its peak: 1.0 for the burst of fire,
  so a fire and its light are seen together; 0 for a look that flies.
  From there it rises at the pace of `light_rise`: its whole peak in
  0.1 s, so the rest of the way in that share of 0.1 s (formula 9a).
  Every other coming on takes `light_rise` and is never one frame: the
  light of a carrier drawn dim from its first frame (the fourth beginning
  in a second, cover above `bright_cover_max`, a card over a tell, or the
  option Dimmed), which starts at 0 and rises to `light_dim_share` of its
  strength; a light that had to wait for a place, which starts at 0 in
  the frame it gets one; and a light that returns to full when a tell
  ends (rule 49), in steps of at most half its peak. So every light that comes on in one frame is a counted
  beginning. In no frame does a light rise by more than half its peak, so
  a rise from 0 takes two frames at the least, however long the frame.
  (Ruling R100, amending ruling R78: with the rise, the look test
  measured no light at all in a hit's first frame.)
- **It is judged with its carrier by rule 49.** A look that carries a light
  is a bright effect. The light is no beginning of its own: carrier and
  light count once toward `flash_max`. When the carrier is drawn in its dim
  form, its light reaches only `light_dim_share`, 0.3, of its
  `light_strength`; with `light_dim_share` at 0 it is not drawn. (Ruling
  R78.)
- **It casts no shadow.** It lights the world and creatures as any light
  does; it is not a glow drawn on, over or under a creature, so rule 6 is
  kept.
- **It is never the only sign of anything.** Every tell, hit and condition
  reads without it, by the pictures and sounds of the other rules here.
- **At most `fx_lights_max`, 6, are drawn at once.** A light holds a place
  for as long as its strength is above 0. When more are asked for than
  there are places, the ones nearest the eye are to be drawn: the farthest
  light that holds a place goes out over its own `light_fade` and keeps its
  place until it is out, and the nearer light that waits begins its rise
  only when a place is free. So none goes out at once, and in no frame are
  more than `fx_lights_max` drawn. Places that fall free are taken nearest
  the eye first. At 0 none is drawn, and the game must read the same.
- **What the picture can afford is not settled here.** How many moving
  lights the picture can afford, and how they are drawn, is 4 Period
  rendering's to settle, within what the rendering decision record
  (`docs/architecture/adr-0002-rendering-path.md`) measures. That record
  (its Decision 4) gives every place one sun and at most eight lights
  without shadows, so `fx_lights_max` is a first value until Period
  rendering measures these lights' cost. One sum is fixed: the rendering path
  lights one piece of the world with at most eight lights besides the sun,
  and the light the party carries is always one of them, so
  `fx_lights_max` + 1 ≤ 8 (ruling R89).
- **Which looks carry one.** Looks of fire and of magic carry a light from
  the start; arrows and stones carry none (rule 9's and rule 10's tables).
- **The light the party carries** (a torch spell) is not a look of this
  system. It belongs to 11 Spells and schools. When it is lit is the
  player's: it is cast and it ends as a spell does. While it is lit it is
  one more light, always has its place, and is not counted in
  `fx_lights_max` (ruling R77's "always drawn" means while it is lit;
  ruling R100). It does not flicker of its own accord, so rule 49 does
  not judge it and the option Dimmed does not change it. 11 Spells and
  schools is asked to light it and put it out over no less than
  `light_rise` (provisional: that document is not written; ruling R78).
- **The carried light in sun** (proposed, waiting for the owner's eye;
  ruling R100). While the party's light is lit, its strength is
  multiplied by one less the party's sun share. The party's sun share is
  the baked sun share of the ground the party stands on, taken the way a
  mover takes its own
  (`docs/architecture/adr-0014-figures-light-shadow-and-animation.md`)
  and eased more slowly, over `carried_light_ease`, 0.35 s.
  Standing in full sun it adds nothing. In full shade it is whole.
  Between, it moves with the party's sun share. While the party walks
  that is never a step. A mover's own ease (`figure_light_ease`, 0.15 s,
  in ADR-0014) is too quick for a light that fills the picture: with it
  the look test measured a change of 6.8 in 255 in one frame at a
  doorway, and at 0.35 s the floor and the wall beside the party changed
  by no more than 3.5. When the party is set down
  (a place entered or loaded, a `stuck` return) the share is taken whole,
  as a mover's is, and the light with it. The game never switches it. It
  is one figure for the whole light: from shade it still falls on sunlit
  ground within reach, and from sun it lights nothing, a dark doorway
  included, until the party stands in shade. How fast it may swell and
  sink under striped shade is not bounded here and is to be judged in the
  clip. Who works the party's sun share is for 4 Period rendering's
  document to say; ADR-0002 Decision 4 says for now that the game code
  hands the light its strength. The lights that looks carry are not
  changed by this: a burst in sun still lights its place. 4 Period
  rendering owns this rule when it is written; until then it stands here
  and in the systems index.

The first values, for the combat room to correct:

| Look that carries a light | `light_colour` | `light_reach` | `light_strength` | `light_fade` | `light_start_share` |
|---|---|---|---|---|---|
| The burst of fire of `cast` (rule 16; `kindle`) | A warm orange, as of embers | 6 m (4 to 8 m) | 1.0 (0.5 to 1.5), a first value for the combat room to correct by eye | 0.3 s (0.2 to 0.4 s) | 1.0 (0 to 1): whole in the first frame of a burst drawn at full |
| Any later look of fire or of magic (11 Spells and schools) | Its own, in words on the look: warm for fire | 4 to 8 m | 0.5 to 1.5 | 0.2 to 0.4 s | 0 for a look that flies; 0 to 1 for a burst |

Whether the ring of rule 16 carries a light while a burst is wound up is
not decided (Open Questions); until it is, it carries none.

**11. A wind-up sound is built to its length.** "The player should be able
to time the release by ear" (Hero actions). So every wind-up sound, a
hero's or a creature's, is made of three parts and is put together when the
act begins (formula 1):

- **The onset**, `onset_len`, 0.08 s: it starts in the frame of the press or
  of the tell's start, and names the look.
- **The body**: a rising sound that is played for as long as is left over.
  It is made to be cut at any length. It is not stretched.
- **The crest**: the last `crest_lead`, 0.12 s, before the release: one
  plain swell to a peak that lands on the release. A crest that is lowered
  in pitch lasts longer by as much (0.12 s at 0.6 lasts 0.20 s), so it is
  begun that much earlier (formula 1). A crest carries no random pitch
  spread, so that its peak is the release. There are two crests in
  the whole game: one for every act of a hero (`act.crest`) and one, darker
  and lowered by rank, for every act of a creature (`tell.crest`). So the
  ear learns two gestures: "mine goes now" and "its blow falls now".

A creature's wind-up carries one thing more: **the lock**, a single knock
(`tell.lock`) at the moment Creature behaviour announces that the aim is
locked. After the knock the blow will fall where it is aimed.

- If the act is shorter than the onset and the crest together, there is no
  body and the onset is cut short to fit. If it is shorter than the crest
  alone, the crest is entered part-way. Its peak lands on the release in
  every case. A part is entered late with the request's `from` and cut
  short by stopping it (Sound's rule 1a).
- If the length of a wind-up is changed after it begins, the crest is moved
  to the new release time. If that time is already past, the crest is
  skipped and the release sound plays.
- **While the world is slowed** (rule 48), a running wind-up sound (its
  onset, body and crest, a hero's or a creature's) plays at the world's
  speed, slower and lower, as a tape slowed, and is back at its own speed
  when the moment ends. So it keeps pace with the act and its peak still
  lands on the release. This is the one exception to Sound's rule 8; every
  other sound of this system keeps its own speed and pitch, the lock knock
  included, since it is asked for at its own event.
- The sound stops within Sound's `steal_fade` when the act is broken or the
  one who makes it reels, falls or dies.

**12. Whose act it is: the slot.** The four heroes act at once, so each
sound of a hero says whose it is.

- Every sound of a hero's act and voice uses Sound's Slot placement: it
  comes from the side of that hero's plate.
- Whatever a hero's act leaves in the world starts from that hero's side:
  `slot_step`, 0.3 m, to the left or right of the middle for each place
  away from it (formula 2). With four heroes that is 0.45 m and 0.15 m to
  each side.
- The four ready cues differ in pitch by `ready_steps`: slot 1 is the
  lowest, and slots 2, 3 and 4 are 3, 7 and 10 semitones above it. Each
  is asked for as the request's `pitch` (Sound's rule 1a): 10 semitones is
  a pitch of 1.78, inside its 0.5 to 2.0.
- A wind-up's side is only a lean (Sound's formula 2), and neighbours are
  close. What tells the four apart by ear is chiefly the look: the first
  four heroes have four different looks (Aldith's light swing, Corm's
  heavy one, Wenna's bow, Tobin's staff and fire), and the side confirms
  it. Two heroes who share a look are told apart by side alone.

#### A hero's act

**13. Act began.** The wind-up sound for the act's look begins at the hero's
slot, within `sound_start_ms`, 50 ms, of the press (Input's target for
`attack` and `quick_spell`). Nothing is drawn in the world, except the ring
of rule 16 for an aimed burst. The plate's shape is the HUD's.

**14. A reach released: the arc.** In the frame of the release the release
sound plays and the arc is drawn in the air in front of the party.

- It is drawn at the strike's true reach and across its true angle (twice
  the half-angle Hero actions gives), so that a swing teaches its own
  reach.
- It is made of the cards rule 9 gives the look. They appear in order along
  the stroke over the first half of `trace_time`, 0.15 s, and are all gone
  at its end. Each fades out over `fx_fade_out` as rule 7 says, so the arc
  is gone within `fx_fade_out` of the swing's end and never smears.
- A card is a pale streak with soft edges (rule 7). It is not lit, it is
  not bright (rule 49) and it throws no shadow.
- The arc is drawn whether or not the blow lands.

**15. A shot released: the arrow.** The arrow is a made thing with
thickness. It throws no shadow, since it is thinner than `shadow_min`
(rule 7). It leaves from the hero's side (rule 12),
`shot_drop`, 0.25 m, below the height of the view, and is brought onto the
shot's true path, in a straight blend, over the first `shot_join`, 3.0 m, of
its flight (formula 2). From there it is drawn exactly where Hits, damage
and defence says the shot is in each frame. A shot that ends sooner than
`shot_join` is drawn at its true end in its last frame.

- In flight it carries a quiet sound of its own (`shot.flight`), placed on
  it.
- Spent against the world, it sticks where it struck and stays for
  `stuck_time`, 20 s. At most `stuck_max`, 12, spent shots lie in the world;
  the oldest is removed first, out of view where that can be done.
- Spent against a creature, it breaks: two halves fall as pieces of rule
  23. Nothing stays stuck in a creature (rule 6).

**16. An aimed burst: the ring, then the burst.** While a hero winds up an
act that is an aimed burst, a ring lies on the ground where it would fall
if released now. Hero actions gives that place each frame.

- The ring has the burst's true radius. It is `ring_pieces`, 12, small
  pieces of the spell's own stuff (for `kindle`, embers) with gaps between
  them, so that it reads as scattered matter and not as a drawn circle.
- Where there is no ground within `ring_drop`, 3 m, under the place, the
  pieces hang at the place itself.
- At the release, if the spell goes off, each ring piece flares and a burst
  of at most `burst_cards`, 8, cards of fire fills the true radius for
  `burst_time`, 0.35 s. This is a bright effect (rule 49).
- In that frame `burst.fire` is asked for, placed at the burst's centre,
  whether or not the burst meets anything. A burst that meets nothing adds
  no second sound: no whiff cue (rule 17). A burst that fizzles does not go
  off and asks for no `burst.fire` (rule 18).
- The ring is removed in the frame the act is released, broken or fizzles.

**17. A whiff.** When Hits announces that a reach met nothing, the whiff
sound that rule 9's table gives the act's look plays in place of any hit
sound: `act.whiff.light` or `act.whiff.heavy`, "plainly cuts air". The arc
is drawn as always. A burst that met nothing plays no whiff cue: its
`burst.fire` has already sounded at the release (rule 16). Nothing
else happens, and that absence is the sign. A spent shot, which Hits also
announces as a whiff, is not a whiff to the ear: it plays only its
`shot.spent.*` sound (rule 15), and no whiff cue.

**18. A fizzle.** When an act is released and fizzles, a short dull cue
(`act.fizzle`) plays at the hero's slot and the ring's pieces drop dead
where they lie: grey, small, gone in `piece_life`. No burst, nothing
bright. The HUD's message says the rest.

**19. A broken act.** The wind-up sound stops (rule 11) and the break cue
(`act.break`) plays at the hero's slot. It is a sound of something taken
away, a snap and a drop in pitch, and cannot be taken for a release. The
ring, if there was one, is removed. No arc is drawn.

**20. The shield.** `ward` has four sounds: its wind-up, the firm knock when
it is set, a ringing knock for each blow taken on it (`ward.blow`), and a
soft set-down when the hold ends (`ward.lower`). While the shield is held
nothing loops. A blow is **taken on the shield** when the struck hero's
hand is Holding an act whose effect is cover (`stand_over` in the first
room) in the frame "strike resolved" is announced; this system asks Hero
actions for the hand state, as its rule 28 lets any system do. A blow taken
on the shield shows its edge mark hollow (rule 29). If the hold is broken, the break cue plays in place of the set-down.

**21. Ready.** When a hero's hand becomes Ready, that slot's ready cue plays
(rule 12). Two heroes ready in one frame both sound; the four pitches are
chosen to sit together.

**22. What is left to the HUD.** A change of who is up, a change of hand, a
refused press and a step of a hold or a recovery are the HUD's, sound and
all. This system makes nothing for them.

#### A blow on a creature

**23. The hit effect.** For each receiver in Hits' "strike resolved" that
is a creature:

| The blow was | The creature | Thrown off | Sound | Its moment lasts |
|---|---|---|---|---|
| Glancing | No flinch | 3 pieces of its stuff, sideways | `hit.glancing`: a scrape | 80 ms |
| Solid | Flinches (12's pose) | 6 pieces, away from the blow | `hit.solid`: a thud | 120 ms |
| Telling | The larger flinch | 10 pieces and one card of dust | `hit.telling`: deep, with a short tail | 200 ms |
| Turned by armour | No flinch | 4 pieces of `grit`: sparks and chips of stone | `hit.turned`: a hard knock | 80 ms |
| Without effect (immune) | No flinch | Nothing of the creature. A flat pale puff at the place, which drops | `hit.immune`: one hollow note, used for nothing else | 120 ms |

- The piece counts are `burst_pieces`. Each hit sound is layered with the
  sound of the creature's stuff (`stuff.*`), so a blow on moss and a blow
  on scale differ.
- Pieces and soft cards are thrown at every distance and beside every form
  of a bright effect. Rule 49 takes none away: it judges only how bright a
  turned blow's sparks are drawn. Only the budgets of rule 47, shared out
  by rule 26 and formula 10, may lessen them. (Ruling R100.)
- A telling blow's card is the soft card of the creature's stuff (rule
  24). Only a telling blow throws it.
- A piece flies, falls and lies. It is removed `piece_life`, 0.6 s, after
  it was thrown.
- A soft card does not lie. It is removed `soft_card_life`, 0.3 s, after
  it was thrown, the last `fx_fade_out` of that as its fade. It never
  outlasts `piece_life`. (Ruling R100: the look test's card lived 0.12 s
  and spent all of it fading.)
- A blow that fells the creature uses the row of its quality. The fall is
  the roster's.
- A creature that died earlier in the same frame and is touched again by a
  later strike of that frame takes nothing (Hits, rule 27; ruling R72). It
  is in the list of hits with harm taken 0 and no quality. That is not the
  immune row: nothing is made for it, no flinch, no piece, no puff and no
  sound. The blow that felled it has already told its fall.
- "Its moment" is how long the blow holds the eye: the time in which the
  flinch is held and the pieces are in the air. Nothing waits on it.
- The flinch is Creature behaviour's flinch (its rule 35), laid over the act
  the creature is in and never in its place; its size, solid or telling, is
  the quality of the blow that staggered. A solid blow that does not stagger
  (the creature is in a tell, or `stagger_rest` holds) shows no flinch: it
  shows by its pieces, its sound and its moment.

**24. Stuff, and no blood.** Each kind of creature names its `stuff`, one
word on its record, and that is what a blow knocks off it.

| `stuff` | First kinds | Solid pieces | Soft card |
|---|---|---|---|
| `scale` | `darter`, the Needlejaw | Thin dark chips | A puff of dry dust: the `rag` card as it is |
| `rag` | `slinger`, the Hedge-slinger | Scraps of cloth and straw | A puff of dust |
| `moss` | `plodder`, the Mossback | Green clods | Damp dust |
| `mud` | `loomer`, the Fordbeast | Wet clods | A spray of water |
| `grit` | Any kind, when armour turns the blow | Sparks and chips of stone | None |

A soft card is thrown by a telling blow only (rule 23). `scale` had none
until 2026-12-13: the owner's look test showed that a telling blow on the
Needlejaw needs one. It throws the `rag` card as it is, a puff of dry
dust, no thinner, so no new picture is asked for. `grit` keeps none: its
sparks are its bright part (rule 49). (Ruling R100.)

No blood is drawn, of creatures or of heroes. Hits proposed this and it is
decided here; the art bible has no rule on it and should gain one. A kind
added later names a stuff from this table or adds a row.

**25. Where it lands and which way it flies.** The pieces start at the place
of the blow that Hits gives. They fly away from the one who struck, inside
a cone of `burst_cone`, 50°, and fall under the world's own gravity. A
glancing blow's pieces go to one side, across the line of the blow. Pieces
do not strike anything, harm nothing and are not walked on.

**26. Many blows in one frame.** A sweep through four creatures makes four
hit effects, each at its own creature. The ear gets one: in a frame this
system asks for one hit sound in all, of the cleanest hit of that frame
(telling, then solid, then turned, then glancing, then without effect),
at that hit's place, with that creature's `stuff.*` where rule 23 layers
one; the nearest wins a tie. Sound's `min_gap` is only a backstop, since it counts
each name apart. If the budget of rule 47 is short, each effect is cut
to its share and none is left out. A telling blow's soft card counts as
one piece of its blow, in what the blow asks and in what it is given, and
it is the last thing cut: an effect cut to its share gives up pieces
first and keeps its card, because the card is the telling blow's sign
(formula 10; ruling R100).

**27. Reeling, and dying.** When a creature reels, its own reel sound plays
and its wind-up sound stops (rule 11); the pose is Creature behaviour's.
When it dies, its death sound plays, by rank (rule 41); the fall is the
roster's. Neither adds an effect of this system's, except the slowed moment
rule 48 allows.

**28. Numbers for harm.** An option, `harm_numbers`, Off or On, and Off at
the start. The game is made to be read without it.

- With it On, each blow that takes health from a creature shows the figure
  on a small chip of vellum at the place of the blow, in the kit's ink.
- The chip is interface: it appears whole, rises `num_rise`, 10 units, over
  `num_time`, 0.7 s on the interface clock, and is gone.
- Its lettering is the reading face at the player's text size for a
  glancing or a solid blow, and the title face for a telling one. A
  glancing blow's figure stands in round brackets. The kit has no size
  below the reading face for a figure (Interface foundation, rules 35 and
  36; ruling R93), so the three are told apart by brackets and by face,
  at every text size.
- Blows on one creature in one frame show as one chip with their sum
  (formula 4). At most `num_max`, 6, chips show; the oldest goes first.
- Harm from a condition's tick shows the same way, as a glancing blow's
  figure does: in the reading face, in round brackets.
- No chip is shown for harm to a hero. That is the plate's.

#### A blow on the party

**29. The edge mark.** Every blow that lands on a hero puts a mark on the
left or the right edge of the picture, on the side the blow came from. It
answers one question: which way do I turn?

- **What a blow is.** A blow is a hit of a reach, shot or burst strike (the
  reason words `blow`, `shot` and `blast` on "strike resolved") whose harm
  is above 0. This is the HUD's definition (ruling R49). Rules 29 to 33,
  the edge mark, the sound of the blow, the cry, the view kick and the
  vibration for a blow, are for blows only. A direct strike gets none of
  them: a strike with the reason `fall` has rule 38; one with the reason
  `return` has nothing of its own (ruling R48); one with the reason
  `poison` has the condition's tick (rule 44). The causes of rules 32 and
  33 that are not blows (a stagger, a fall, a hard landing) come from their
  own rules (34, 36 and 38). What a trap's strike shows is decided in the
  traps' document.

- **What it is.** A wedge of dark iron standing in from the edge, point
  inward. It is an interface piece and stands on Interface foundation's
  edge frame. It is not red, and nothing washes over the picture.
- **Which side.** The side of the one who struck, by its bearing from the
  view. A source within `ahead_dead`, 5°, of straight ahead or of straight
  behind puts the mark on the side of the hero who was struck (the left
  half of the row, or the right; formula 2); a blow that fell on all puts
  one on each side. A blow with no source puts no mark.
- **How high.** The mark's place runs down the edge as the source goes
  round: at the top of its run for a blow from straight ahead, half way for
  one from the side, at the foot for one from straight behind (formula 3).
  The run is from `edge_run_top`, 140, below the frame's head to
  `edge_run_foot`, 44, above its foot, which is clear of the messages, the
  map corner and the corner keys. The one exception is the HUD's rule 6: at
  the largest text size a single tall message may reach under the head of
  the left run, and a mark there is drawn over it (ruling R95).
- **How large.** `edge_len` units long by quality: 10 for glancing, 16 for
  solid, 24 for telling; 8 wide.
- **Its three forms.** Plain: a blow from the front half. **Barbed**, with
  a hook cut into each flank: a blow from further round than `behind_angle`,
  120°. **Hollow**, an outline only: a blow that was taken on the shield, or
  turned by armour. Outside immunity a landed blow always costs at least 1
  health (Hits, rule 19), so hollow does not mean that no health was lost.
  A mark can be barbed and hollow.
- **How long.** It appears whole in the frame of the blow, stands for
  `edge_hold`, 0.6 s on the interface clock, and is gone. With interface
  motion on it is driven in `edge_punch`, 3 units, further and settles back
  within 0.1 s; with it off it does not move.
- **Several.** A new mark within `edge_merge`, 12 units, of one standing on
  the same side replaces it, takes the larger size of the two and starts
  the hold again. At most `edge_max`, 4, marks stand at once, counted over
  both sides together; the oldest goes first, on whichever side it is.
- The mark is shown only while the HUD is whole (HUD rule 7). It is a
  passing piece and is added to the HUD's table of pieces under its rule 36.

Hits asked for a blow from behind to sit "at the bottom edge and shaped
differently". The barbed form is the different shape. The foot of the
picture belongs to the plates, so "the bottom" is the foot of each side
edge.

**30. The sound of the blow.** `party.blow.glancing`, `.solid` or
`.telling`, placed at the one who struck, so the ear has the side as well.
A strike that lands on several heroes asks for one, of its cleanest
quality.
A blow from further round than `behind_angle` adds `party.blow.behind`, a
Tell, whose visible equal is the barbed mark. A blow taken on the shield
plays `ward.blow` in place of the blow sound (rule 20); from behind, it
still adds `party.blow.behind`, since where it came from is still news.

**31. Cries.** A hero who loses health to a blow may cry out, from that
hero's voice set, at that hero's slot.

- Of the heroes hurt by one strike, at most `cries_per_blow`, 2, cry: those
  who lost the most, and the lower slot first where two lost the same
  (formula 5).
- A hero cries at most once in `cry_gap`, 1.2 s.
- A hero who falls speaks the "fall" line and not the "hurt" line, and
  counts as one of the `cries_per_blow`. A fall line is never held back.
- The heroes' lines (`voice.<set>.*`, rule 46) are on the interface clock,
  so a line that has begun is not held when the world stops: the last
  hero's fall line is heard in full as Defeat begins.
- A glancing blow draws no cry. Harm from a condition draws none.
- A hard landing (rule 38) counts, for cries, as one solid strike on every
  hero who lost health to it.

This answers Sound's question of how many cry when several are hurt in one
frame.

**32. The view kick.** A blow on the party kicks the view a little and lets
it come back. It is the only movement of the view this system makes.

| Cause | Angle, `kick_deg` | Which way |
|---|---|---|
| A glancing blow | 0 | |
| A solid blow | 0.6° | Turned away from the blow's side. From dead ahead: tipped back. From behind: tipped forward |
| A telling blow | 1.2° | The same |
| A hero is staggered | 2.0° | The same |
| A hero falls | 3.0° | The same; tipped forward if no blow caused it |
| A hard landing (rule 38) | 1.5° | Tipped forward |

- **Which way, exactly.** For a source between `ahead_dead` and 180° less
  `ahead_dead` from straight ahead, the view turns (yaws) away from the
  source's side. Within `ahead_dead` of straight ahead it tips back
  (pitches up); within it of straight behind, and for a cause with no
  source, it tips forward. Of several causes in one frame, the direction
  is that of the largest.
- The view goes out in `kick_out`, 0.03 s, and comes back in `kick_back`,
  0.15 s, on the interface clock. Of several in one frame the largest is
  used, not their sum; a kick that begins during another replaces it if it
  is larger (formula 6). No kick exceeds `kick_max`, 3.0°.
- **The kick moves the picture and nothing else.** The body does not turn.
  Every act aims from the view as it would be without the kick, and so does
  5 Interaction. For the length of a kick the picture's middle is off the
  true line by at most the kick's angle.
- It is under the option `view_kick`, On or Off, On at the start. Off, the
  view never moves for a blow.
- Hits' push moves the body. That is not a kick and is not under this
  option.

**33. Vibration.** On a controller that can, this system asks Input and
bindings (its rule 20) for vibration. Input applies the player's on or off
and strength. Nothing is told by vibration alone.

| Cause | Strength, 0 to 1 | Length |
|---|---|---|
| A glancing blow on the party | 0.2 | 0.08 s |
| A solid blow on the party | 0.4 | 0.12 s |
| A telling blow on the party | 0.7 | 0.18 s |
| A hero is staggered | 0.8 | 0.25 s |
| A hero falls | 1.0 | 0.50 s |
| A hard landing | 0.5 | 0.15 s |
| A hero's telling blow lands on a creature | 0.3 | 0.08 s |

One runs at a time: a stronger one replaces a weaker, and a weaker one
asked for during a stronger is dropped. Lengths are on the interface clock.

**34. A hero staggered.** The stagger cue (`hero.stagger`) plays at the
hero's slot, the view kicks (rule 32) and the controller shakes (rule 33).
The plate reels; that is the HUD's rule 17, and it is this cue's visible
equal. With interface motion off the plate cannot reel, so the HUD draws a
still sign in its place: an iron cleat across the plate's upper edge for
`plate_reel_time`. That sign is asked for here and is added to the HUD's
rule 17. A stagger inside the plate's `knock_gap` begins no reel and no
cleat; the cue and the hurt picture still tell it (HUD rule 17; ruling R83).

**35. The bands.** When a hero's health band becomes Hurt, one short cue
plays at the slot (`hero.band_hurt`). When it becomes Grave, a different
and graver one plays (`hero.band_grave`, a Tell). The plate's bitten edge
is the visible equal of both.

- Each sounds on entering the band, once. Neither is repeated while the
  hero stays in it, and neither sounds again for a blow on that hero. Sound
  asked whether the Grave cue repeats at each blow: it does not. The cry
  and the plate say that the hero was struck; a cue that came back at every
  blow would be the warning loop Sound's rule 20 rules out.
- A hero who leaves a band and enters it again within `band_cue_gap`, 4 s,
  does not sound it again.
- A hero who goes from Whole to Grave in one blow sounds only the Grave
  cue.

**36. A hero falls.** The heaviest moment in a fight. In one frame:

- `hero.fall` plays: Critical, and not placed, so it fills the ear. It is
  in the Interface group, like the plate's other cues. Lowering goes by a
  sound's importance and not its group (Sound's rule 19), so as a Critical
  it lowers every Action and Detail sound of the world by Sound's Critical
  depth, and no Tell; and a Critical is never refused for lack of a voice,
  in the Interface group as elsewhere (Sound's rule 18).
- The hero speaks the "fall" line. It is on the interface clock (rule 46),
  so when this is the last hero it is heard in full through the start of
  Defeat.
- The view kicks by the fall's angle and the controller shakes at full.
- The world slows (rule 48).
- The blow that did it shows its edge mark at the telling size, whatever
  its quality.
- The plate goes to its Down shape. That is the HUD's.

Two heroes who fall in one frame make one `hero.fall`, two voices, one kick
and one slowed moment. What follows when the last hero falls is Game
flow's. In the combat room it is Game flow's stand-in Defeat (its rule
11b): the world stops, and a bare screen offers "Try again" and "Quit".
"Try again" builds the party anew, as at launch, and announces no "hero
raised", so no rise cue or line plays behind the loading screen (ruling
R69). After the combat room it is the Defeat of 15 Rest shrines, defeat and
return, which replaces the stand-in when it is written.

**37. Rising, mending, and a raised attribute.**

- A hero raised from Down: `hero.rise` at the slot, and the hero's "rise"
  line. It climbs in pitch where the fall drops, and is short. It must
  never be taken for a fall. Both are heard when the hero is raised from
  a menu while the world is stopped: `hero.rise` is an Interface sound, and
  the rise line is on the interface clock (rule 46). The health that the
  raise itself gives plays no `hero.heal`: the rise cue and line are its
  sound.
- Health gained: `hero.heal`, soft, at most once in 0.5 s for a hero.
- An attribute raised: `hero.attr_raised`, a small bright cue. It is listed
  here, though it is no part of a fight, so that every sound of a hero's
  state is in one list. The HUD's message is its visible equal.

**38. A hard landing.** A strike with the reason `fall` (Hits, rule 23),
known by the reason word that "strike resolved" carries (ruling R24), on a
hero, plays
`party.land_hard`, tips the view forward, shakes the controller and draws
cries by rule 31, as a solid strike on each hero it hurt (formula 5). It has no side, so it puts no mark on the edge.
This is for heroes only (ruling R67). A creature that falls is struck with
the reason `fall` too (Creature behaviour, rule 37), and it is harm with
no blow: it makes no landing sound, no kick, no shake and no cry, and,
since it is not a blow (rule 29), no hit effect or hit sound of rule 23
and no chip of rule 28. What is heard of it is what rule 39 gives the
creature by its own rules: its hurt sound if the harm takes it into Hurt,
its death sound if it dies. What is seen is its own body landing, and the
roster's poses.
A return to safe ground that costs health is a strike with the reason
`return` (Hits, rule 23): it plays no landing and has no sound of its own
(ruling R48).

#### Creatures' tells and voices

**39. What is heard of a creature.** Creature behaviour fixed the poses and
when each is taken. This rule gives each of them its sound, so that a
creature can be fought when it is not in view.

| It | Is heard as | Importance | Visible equal |
|---|---|---|---|
| Stands unaware | `<kind>.idle`, now and then | Detail | The rest pose |
| Grows wary | `<kind>.wary`, a questioning sound | Action | The held wary pose |
| Begins to hunt | `<kind>.hunt`, its cry | Tell | The fighting pose |
| Begins an act | `<kind>.<act>.windup`, built by rule 11, exactly as long as the tell | Tell | The wind-up pose |
| Locks its aim | `tell.lock`, the knock inside the wind-up | Tell | The locked pose |
| Releases | `<kind>.<act>.release` | Action | The release pose and the trace (rule 40) |
| Releases and meets nothing | `<kind>.<act>.whiff` in place of the release sound | Action | The longer open pose |
| Is open | `<kind>.open`: a sag, a groan, a gasp | Tell | The open pose |
| Reels | `<kind>.reel`; the wind-up sound stops | Action | The reeling pose |
| Is Hurt (the roster's state) | `<kind>.hurt`, once, on entering | Action | The hurt offset |
| Is Failing | `<kind>.failing`, a laboured breath, looping quietly | Detail | The deeper offset |
| Gives up | `<kind>.giveup` | Detail | It turns away |
| Dies | `<kind>.death` | Action | The fall |

- Every one is placed at the creature and is in the Effects group.
- **The open part is heard.** Creature behaviour called it "the reward";
  it is a Tell here so that a player facing another way knows when to
  strike. The open sound must not resemble any wind-up.
- The lock knock is one sound for every kind, lowered in pitch by rank
  (formula 7), so that it is learned once.
- At most `tell_sounds_max`, 4, wind-up sounds play at once; Creature
  behaviour's `tells_at_once` keeps the number of tells below that. The
  nearest are kept.
- The failing breath is a loop, and Sound's rule 20 forbids warning loops.
  It is not a warning to the party: it is the state of the creature, at
  Detail, quiet enough to sit under a tell, and it stops when the creature
  dies or mends.
- A waiting creature makes no sound that could be taken for a tell.

**40. What a creature's release leaves in the world.**

- **A reach.** Creature behaviour: "A reach leaves a trace of its true range
  and angle on the ground or in the air for no more than 150 ms." The trace
  is a fan of `fan_cards`, 5, cards of dust thrown up along the outer edge
  of the stroke, at its true reach and across its true angle, for
  `trace_time`. The true angle is twice the act's half-angle (Hits' rule
  7): `plod_smash`, half-angle 50°, is 100° across. The cards are spaced
  evenly along the outer edge, the first and last at its two ends. It is drawn whether or not the blow lands. This is how a
  reach is learned by being missed.
- **A shot.** A made thing with thickness (a stone, for the `sling`), which
  throws a moving shadow only if its smallest width is `shadow_min` or more
  (rule 7), with the flight sound of rule 15. Spent, it drops and lies
  for `stuck_time`, under the same limit as arrows.
- **A burst round the creature** (the `stamp`). A ring of `ring_pieces`,
  12, dust cards spaced evenly at the burst's true radius, in the frame it
  goes off, for `trace_time`.
- A lunge leaves nothing. The body moving is the sign.

These three are the only things this system draws on the ground for a
creature.

**41. Rank is heard.** The roster shows rank by size. Here it is heard:

- Each kind's own sounds are made to suit its size.
- The sounds every kind shares (`tell.lock`, `tell.crest`, the hit sounds)
  are lowered in pitch by rank (formula 7).
- A creature of rank `heavy_rank`, 3, or above adds `death.heavy`, the
  weight of the fall, to its death sound.

#### Conditions

**42. A condition on a creature.** Nothing floats over it (rule 6). A
condition is shown in three places.

- **On its body.** Each kind of condition names how a creature wears it.

  | Condition | A creature shows it by |
  |---|---|
  | Poisoned | A drip: `cond_fx_pieces`, 3, pale drops fall from its head as it is laid and every `cond_fx_period`, 1.5 s, after, on the world clock, for as long as it lasts, and darken the ground where they land for 2 s. Only this timer drips: a tick adds no drop and does not restart it |
  | Hobbled | A limp: a held offset on its walk, as the roster's hurt states are offsets. It is also plainly slower |
  | Dazed | Creature behaviour's dazed pose, swaying. Nothing more |
  | A later kind | A pose, an offset or a fall of small pieces; at most 8 pieces to a creature at once, as Conditions set |

- **On the read.** While the player looks at the creature, the HUD's read
  tag carries the marks of its conditions after its name and its word: at
  most `marks_shown`, 2, and a tally, as on a hero's plate. Conditions'
  marks are used unchanged. This is asked of the HUD and added to its rule
  30.
- **By ear, when it is laid.** `cond.lay.body` or `cond.lay.mind`, with the
  condition's own short sound (`cond.poisoned`, `cond.hobbled`,
  `cond.dazed`) over it, placed at the creature.

The limp is one more held offset for each kind that walks. It is asked of
the roster.

**43. A condition not laid.** Conditions announces why.

| Why | On a creature | On a hero |
|---|---|---|
| `slipped` | Nothing. The glancing blow has already said it | Nothing |
| `immune` | The flat pale puff of rule 23 at the creature, and `cond.refuse`, dull and short | `cond.refuse.hero`, and a message from the HUD |
| `steadied` | The same puff, and `cond.steadied`, short and firm. The read tag carries a "steadied" pin while the creature is looked at and is still steadied | `cond.steadied.hero`, and a message from the HUD |
| `modifier refused` | Nothing | Nothing. It means Heroes and party would not take one of the condition's modifiers (Conditions, rule 5 and rule 11; ruling R47): a full bearer or a fault in data, not something the player did. It is noted for the team and not shown |

The two messages are asked of the HUD and added to its rule 29. Conditions
asked for a steadied mark "on the plate or above the creature for
`bar_rest`"; a hero's plate carries no such mark, because the hero menus
show how long a hero is still steadied and the plate has two places for
marks, kept for what the hero bears.

**44. A tick, and an end.** A condition's tick plays `cond.tick` (on a hero,
`cond.tick.hero`), softer than any blow. On a creature it adds nothing to
be seen: the drip of rule 42 keeps its own timer. On a hero the tube falls,
which is the HUD's. A tick draws no cry, no knock, no kick and
no edge mark. When a condition ends, `cond.end` plays and whatever showed it
is removed in that frame.

**45. A condition on a hero.** The plate's mark and the message are the
HUD's. This system plays the laying cue and the condition's own sound at
the hero's slot, under their hero names (`cond.lay.body.hero`,
`cond.dazed.hero` and so on, rule 46). They are in the Interface group and
the laying cue is a Tell, as Conditions asked. No condition puts anything over the picture:
Conditions decided that, and it is kept.

#### The sounds

**46. The list of sounds.** Sound playback and mix plays sounds by name and
"system 31 owns which event makes which sound, at which importance". This
is that list. A sound of a hero's act is in Effects; the cues that speak
for a hero's plate are in Interface, so that a player may set them apart
from the noise of the world. Limits are `max_instances` and `min_gap`;
where none is given, Sound's defaults hold: `default_max_instances`, 4, and
`default_min_gap`, 0.05 s, with no pitch or level spread (Sound's rules 2
and 16; ruling R58).

| Name | Group | Importance | Placed | Limits | Visible equal | Rule |
|---|---|---|---|---|---|---|
| `act.<look>.windup`, 7 | Effects | Action | Slot | 1 to a hero; `min_gap` 0 | | 13 |
| `act.crest` | Effects | Action | Slot | 1 to a hero; `min_gap` 0 | | 11 |
| `act.<look>.release`, 7 | Effects | Action | Slot | `min_gap` 0 | | 14 to 16, 20 |
| `act.whiff.light`, `act.whiff.heavy` | Effects | Action | Slot | `min_gap` 0 | | 17 |
| `act.fizzle` | Effects | Action | Slot | `min_gap` 0 | | 18 |
| `act.break` | Interface | Tell | Slot | `min_gap` 0 | The plate's broken shape | 19 |
| `hero.ready.1` to `hero.ready.4` | Interface | Tell | Slot | 1 each | The plate's ready shape | 21 |
| `ward.blow` | Effects | Action | Slot | 0.06 s | | 20 |
| `ward.lower` | Effects | Detail | Slot | | | 20 |
| `shot.flight.arrow`, `shot.flight.stone` | Effects | Detail | Placed, moving, a loop | 4 | | 15, 40 |
| `shot.spent.arrow`, `shot.spent.stone` | Effects | Detail | Placed | 4; 0.05 s | | 15, 40 |
| `burst.fire` | Effects | Action | Placed | 2 | | 16 |
| `hit.glancing`, `hit.solid`, `hit.telling` | Effects | Action | Placed | 2 each; 0.06 s | | 23 |
| `hit.turned` | Effects | Action | Placed | 2; 0.06 s | | 23 |
| `hit.immune` | Effects | Tell | Placed | 1; 0.3 s | The pale puff | 23 |
| `stuff.scale`, `.rag`, `.moss`, `.mud`, `.grit` | Effects | Detail | Placed | 2 each | | 23, 24 |
| `party.blow.glancing`, `.solid`, `.telling` | Effects | Action | Placed | 3; 0.06 s | | 30 |
| `party.blow.behind` | Effects | Tell | Placed | 1; 0.3 s | The barbed edge mark | 30 |
| `party.land_hard` | Effects | Action | Party | 1 | | 38 |
| `voice.<set>.hurt` | Voices | Action | Slot | Rule 31 | | 31 |
| `voice.<set>.fall` | Voices | Tell | Slot | | The plate's Down shape | 36 |
| `voice.<set>.rise` | Voices | Action | Slot | | | 37 |
| `hero.stagger` | Interface | Tell | Slot | `min_gap` 0 | The plate's reel, or the cleat; inside `knock_gap`, the hurt picture (HUD rules 11 and 17; ruling R83) | 34 |
| `hero.band_hurt` | Interface | Action | Slot | `band_cue_gap` to a hero; `min_gap` 0 | | 35 |
| `hero.band_grave` | Interface | Tell | Slot | `band_cue_gap` to a hero; `min_gap` 0 | The plate's bitten edge | 35 |
| `hero.fall` | Interface | Critical | Flat | 0.5 s to a hero; `min_gap` 0 | The plate's Down shape | 36 |
| `hero.rise` | Interface | Tell | Slot | `min_gap` 0 | The plate, standing again | 37 |
| `hero.heal` | Interface | Detail | Slot | 0.5 s to a hero; `min_gap` 0 | | 37 |
| `hero.attr_raised` | Interface | Action | Slot | `min_gap` 0 | | 37 |
| `<kind>.idle`, `.wary`, `.hunt`, `.open`, `.reel`, `.hurt`, `.failing`, `.giveup`, `.death` | Effects | Rule 39 | Placed | `.failing`: 2 in all | Rule 39 | 39 |
| `<kind>.<act>.windup`, `.release`, `.whiff` | Effects | Tell, Action, Action | Placed | Wind-ups: `tell_sounds_max` in all | The wind-up pose | 39 |
| `tell.lock` | Effects | Tell | Placed | 2; 0.05 s | The locked pose | 39 |
| `tell.crest` | Effects | Tell | Placed | `tell_sounds_max` in all | The wind-up pose | 11, 39 |
| `death.heavy` | Effects | Action | Placed | 1; 0.2 s | | 41 |
| `cond.lay.body`, `cond.lay.mind` | Effects | Action | Placed | 0.1 s | | 42 |
| `cond.poisoned`, `cond.hobbled`, `cond.dazed` | Effects | Detail | Placed | | | 42 |
| `cond.tick`, `cond.end` | Effects | Detail | Placed | 0.2 s to a bearer | | 44 |
| `cond.refuse`, `cond.steadied` | Effects | Action | Placed | 0.3 s | | 43 |
| `cond.<name>.hero`: one for each of the nine `cond.*` names above, for a hero | Interface | As the creature's, except that `cond.lay.body.hero` and `cond.lay.mind.hero` are Tell | Slot | As the creature's | The laying cues: the plate's mark | 43 to 45 |

- **A creature's footsteps.** Figures (the presentation of creatures and
  townspeople, ADR-0014) knows each frame's footfalls; this system asks
  Sound to play each, with the step for the kind of ground that the party's
  footfall uses (Party movement and camera, Visual/Audio Requirements),
  placed at the creature. They add no name to this list.
- Every Tell and the one Critical names its visible equal, as Sound's rule
  21 requires. Each also carries a caption key, `sound.<name>`, in the
  `sound.` group of Interface foundation's rule 32, for 42 Accessibility
  options to use (ruling R93).
- **How the names are counted.** One definition per name. A name with a
  part in angle brackets stands for one name for each value in the first
  room: `<look>` 7 heroes' looks, `<set>` 4 voice sets, `<kind>` 4 kinds,
  `<act>` 7 creatures' acts. A wind-up name holds its look's onset and body
  in one take, stopped when the crest begins (Sound's rule 1a); the two
  crests are names of their own. A sound that serves both a creature and a
  hero is two names, `cond.<name>` and `cond.<name>.hero`, over the same
  recordings. So the first room has **142 definitions**.
- **The Critical and Tell names, 34.** Critical: `hero.fall`. Tell:
  `act.break`; `hero.ready.1` to `.4`; `hit.immune`; `party.blow.behind`;
  `voice.<set>.fall` (4); `hero.stagger`; `hero.band_grave`; `hero.rise`;
  `<kind>.hunt` (4); `<kind>.open` (4); `<kind>.<act>.windup` (7);
  `tell.lock`; `tell.crest`; `cond.lay.body.hero`; `cond.lay.mind.hero`.
- **Limits per hero, per bearer or across names** ("1 to a hero", "0.5 s
  to a hero", "0.2 s to a bearer", "in all") are not fields of a Sound definition. This system
  keeps them before it asks: a request that would break one is not made.
  The definition carries Sound's defaults for those fields, with one
  exception. A gap in Sound counts by name, not by hero, so it must not be
  what limits a cue that every hero is promised (ruling R70). So every name
  that sounds for one hero at that hero's slot and is limited for each hero
  states `min_gap` 0: `act.<look>.windup`, `act.crest`, `act.break`,
  `hero.stagger`, `hero.band_hurt`, `hero.band_grave`, `hero.rise`,
  `hero.heal` and `hero.fall`. So do four names that sound for one hero at
  that hero's slot with no limit of their own, since two heroes may sound
  the same one in one frame: `act.<look>.release`, `act.whiff.light`,
  `act.whiff.heavy`, `act.fizzle` and `hero.attr_raised` (the closing check
  of 2026-12-12, carrying ruling R70 to them). Each keeps Sound's
  `default_max_instances`, 4, one for each hero. Two heroes' crests asked
  for in one frame both sound, two heroes of one look releasing in one
  frame are both heard, and so are the last two heroes' falls within
  0.5 s. The 0.5 s on `hero.fall` is a limit for one hero, kept here.
- Lowering follows a sound's importance, not its group (Sound's rule 19).
  So an Interface cue of Tell or above lowers the world's Action and Detail
  sounds by its importance (`hero.fall`, Critical, by 10 dB at the starting
  depths; each Interface Tell by the Tell depth), and no Interface sound is
  ever lowered.
- **`follows_world_speed`** (Sound's rule 2) is yes on the four wind-up
  names, `act.<look>.windup`, `act.crest`, `<kind>.<act>.windup` and
  `tell.crest`, and no on every other name here. No sound here is bent by a
  slowed world (Sound's rule 8), except these, which keep pace with the
  world so a crest lands on its release (rules 11 and 48).
- **The heroes' voice lines state the interface clock.** The definitions
  `voice.<set>.hurt`, `voice.<set>.fall` and `voice.<set>.rise` name the
  interface clock in place of their group's world clock, as Sound's rule 2
  allows. So the last hero's fall line is heard through the start of Defeat
  (rule 36), and a rise line asked for while a menu is open is lawful (rule
  37). Every other sound in the Voices group stays on the world clock.
- **Which definitions take `pitch` and `from`.** Sound's rule 1a lets a
  request set them only on a definition that says it takes them; the
  default is no (ruling R59). These say yes to `pitch`: `hero.ready.1` to
  `.4` (rule 12), `tell.lock`, `tell.crest` and the hit sounds `hit.*`
  (rank, formula 7). These say yes to `from`: the wind-up names
  `act.<look>.windup` and `<kind>.<act>.windup`, and the two crests,
  `act.crest` and `tell.crest` (rule 11). Every other name here takes
  neither.
- Nothing in the game waits for any of these to end.

#### Limits, options and time

**47. Budgets.** These are *proposals* for the technical artist.

- At most `fx_piece_max`, 96, thrown pieces are alive, and at most
  `hit_fx_max`, 12, hit effects.
- When a new effect would pass a limit, the oldest pieces of the lowest
  thing in rule 8's budget list are removed first. A creature's trace, the ring of
  an aimed burst and an edge mark are never removed for room. A soft card
  that is alive is removed only after every piece of its own blow (ruling
  R100).
- All of this system's drawing is at most `fx_frame_ms`, 1.0 ms, in a frame
  on the machine the game is tuned for.

**48. Slowed moments.** This system is the only one that asks Game flow to
slow the world (its rule 7), and it asks in three cases only.

| Case | World speed | For, on the interface clock |
|---|---|---|
| A hero falls | `fall_slow`: 0.25 | 0.40 s |
| A creature dies whose standing to the party was Dangerous or Not today | `kill_slow`: 0.35 | 0.30 s |
| A hero's telling blow lands on a creature in its open part | `open_slow`: 0.50 | 0.10 s |

- A villain has no standing (the roster's rule 16), so its death is not a
  case here. A villain's moment is 17 Villain encounters', not yet
  written.
- A slowed moment asked for in a frame begins with the next frame's world
  step, and its length (formula 8) counts from there (ADR-0004 Decision 5).
- No slowed moment begins within `slow_gap`, 3.0 s, of the end of the last,
  except a hero's fall, which always may. Formula 8 gives what this costs.
- Under the option `slowed_moments`, On or Off, On at the start. Off, the
  world is never slowed by this system.
- Running wind-up sounds are slowed with the world, so that each crest
  still lands on its release (rule 11). No other sound is bent. Sound asked
  whether any slow moment wants its sounds bent: only these do.
- A slowed world slows every creature's tell with it, and every hero's
  wind-up, so on the world clock nothing is gained or lost against a tell.
  This is Game flow's rule; it is said here because it is why slowing is
  allowed at all. What the slow does change is the wall clock: an event
  comes later in real time, and a press made during the moment lands at an
  earlier point of the world's time than it would have (rule 2).

Game flow asked whether a system should be limited in how often it may
slow the world. `slow_gap` is that limit, and it is kept here.

**49. Bright effects.** A bright effect is one drawn brighter than the scene
round it: the fire of a burst, the sparks of a turned blow, and whatever a
later spell adds. The streak of a swing and a puff of dust are not bright.
The pieces of rule 23 other than a turned blow's sparks, the soft cards and
the pale puff are never bright, whatever throws them, a burst's blow
included. They have no dim form: they are drawn alike beside a full effect
and a dim one, and under the option Dimmed. A soft card is see-through: at
its thickest it covers no more than `soft_card_cover`, 0.5, of what lies
behind it, so at least half shows and a tell behind it still reads.
(Ruling R100.)

- There is no flash of the whole picture, ever.
- At most `flash_max`, three, bright effects begin in any one second
  (Interface foundation's figure, and the art bible's). One that would be
  the fourth is drawn in its **dim form**: the same shape and size, no
  brighter than the scene round it, taken as that scene is without the
  effect's own light (formula 9).
- A bright effect that would cover more than `bright_cover_max`, 25%, of
  the picture is drawn in its dim form.
- Under the option `bright_effects`, Full or Dimmed, Full at the start.
  Dimmed, every bright effect is drawn in its dim form. This is the art
  bible's "setting that reduces flashes".
- A look that carries a light (rule 10a) is a bright effect, and its light
  goes with it: up to its `light_strength` beside a full carrier, up to
  `light_dim_share`, 0.3, of it beside a dim one (formula 9a). The light
  is no beginning of its own and has no cover of its own. "No flash of the
  whole picture" is about what is drawn over the picture; what a light
  does to the place is held by its strength, the count of beginnings and
  the option. A light comes on in one frame only with a burst drawn at
  full, and is one beginning with it; beside a dim burst and under Dimmed
  it rises over `light_rise`. The light the party carries does not
  flicker of its own accord and is not judged here. (Ruling R78, as
  amended by ruling R100.)
- A bright effect whose card lies over any part of a creature whose tell
  has begun and not yet ended, as seen from the eye, is drawn in its dim
  form for as long as it does. A bright card never hides a tell. This is
  judged in each frame, on top of formula 9 (ruling R79). Its light goes
  dim and full with it, at the pace of `light_fade` and `light_rise`
  (formula 9a). The return to full is not a beginning.

**50. The options.** Four belong to this system. Settings stores them.

| Option | Choices | At the start | Does |
|---|---|---|---|
| `harm_numbers` | Off, On | Off | Rule 28 |
| `view_kick` | On, Off | On | Rule 32 |
| `slowed_moments` | On, Off | On | Rule 48 |
| `bright_effects` | Full, Dimmed | Full | Rule 49 |

Three options of other systems act here: interface motion (the edge mark's
punch, rule 29, and the cleat, rule 34), vibration (rule 33) and the levels
of the sound groups.

**51. Clocks, stopping and modes.**

- On the world clock: pieces, arcs, fans, rings, bursts, the drip of a
  condition, where a shot is drawn, the fade-out of a card or piece
  (`fx_fade_out`, rule 7), and the lights of rule 10a with their fades.
  They slow when the world slows.
- On the interface clock: the edge mark, the chips of rule 28, the view
  kick and vibration. They do not slow.
- While the world is stopped under a panel, what is on the world clock
  stands still and stays drawn. Edge marks and chips are removed, since the
  HUD is not whole.
- Under a sheet or in a staged mode nothing of this system is drawn.
- On a change of area everything of this system is removed and its sounds
  are stopped.

**52. The account of a blow.** Hits keeps the last `account_keep` blows so
that a player can find out why something did nothing. This system owns the
words; 32 Hero menus and the system menu own the pages they are read on.

- Each blow is one line in the reading face: who struck, with what, whom,
  how cleanly, and what came of it. "Corm's hew struck the Mossback: a
  telling blow. It reeled." "The Needlejaw bit Tobin: a glancing blow."
  "Tobin's fire did not touch the Fordbeast: it cannot be dazed."
- A line carries no figure unless `harm_numbers` is On.
- The newest is first. A line names the reason for a blow that did nothing:
  glancing, turned by armour, immune, steadied, out of reach.
- It is reached while the world is stopped, in at most two steps: from the
  system menu, and from a hero's page with only that hero's blows.
- Until those pages exist, a plain panel off the system menu holds it.

**53. The developer's overlays.** In a developer's build only, this system
can draw over creatures what Creature behaviour asked for: each creature's
state of mind, its act and how far through it, its reach and its sight;
and, in a list, each blow with its figures and each announcement Sound
made. None of it is in a release build, and none of it is counted against
rule 6.

**54. What is saved.** Nothing. The four options are Settings'. An effect in
the air when the game is saved is not there when it is loaded.

**Lenses.** `game-designer`: the wind-up sound is the centre, because
Pillar 4's test is timing without watching the interface; every other
choice gives way to it (rules 8 and 11), and slowing is kept rare so that
it never becomes the rhythm (rule 48). `ux-designer`: one question per
sign, with the edge mark answering "which way do I turn" and nothing else;
every Tell has a still, visible equal (rule 4); the options that guard
comfort are four and plain (rule 50). `art-director`: effects are pieces of
the struck thing, never light or colour laid over it (a look of fire or
magic may light the place round it, rule 10a, and is never the only sign); no blood, no wash, no
marks over creatures; cards have soft edges that blend into the picture,
and nothing fades in (rule 7; ruling R79). `technical-artist`: fixed piece
counts and one budget (rule 47), cards blended smoothly (see-through for
dust, spray and smoke, added light for fire, sparks and magic) and no trail
that smears, a
wind-up sound assembled from three parts so that no recording is stretched
(rule 11). `sound-designer`: one list (rule 46) with every Tell's visible
equal named; one lock knock and two crests, so that three gestures carry
the timing for every act in the game.

### States and Transitions

The system as a whole follows the HUD and Game flow.

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Showing | The world is running and the HUD is whole | The world is stopped; a sheet or a staged mode begins; the area changes | Everything in the rules above |
| Held | The world is stopped under a panel | The world runs again (to Showing); a sheet or staged mode (to Away) | What is on the world clock stands still and stays drawn. Edge marks and chips are removed. No new effect begins |
| Away | A sheet, a staged mode, or a change of area | The world runs again and the HUD is whole | Nothing is drawn. On a change of area everything is removed and its sounds stopped |

**A wind-up sound** (one for each act in its wind-up, a hero's or a
creature's):

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Silent | The start; the sound has ended or been cut | "Act began" | Nothing |
| Onset | "Act began" | `onset_used` has passed (formula 1) | The look's onset plays, at the slot or at the creature |
| Body | The onset has ended and time is left before the crest | The crest's time comes | The rising body plays. A creature's lock knock sounds over it when the lock is announced |
| Crest | `crest_lead` before the release | The release | The swell plays; its peak lands on the release |
| Cut | The act is broken; its maker reels, falls or dies; the area changes | At once (to Silent) | The sound stops within `steal_fade`. A hero's break cue plays |

**An edge mark** (up to `edge_max`):

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Absent | The start; the hold has run out; the HUD is no longer whole | A blow lands on a hero while the HUD is whole | Nothing |
| Standing | A blow lands | `edge_hold` has passed on the interface clock; or it is the oldest when a fifth is needed | Drawn whole at its place, size and form. A new blow within `edge_merge` on its side replaces it with the larger size and starts the hold again |

**The view kick** (one):

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Still | The start; a kick has come back | A cause of rule 32 with an angle above 0, and `view_kick` On | The view is as Party movement gives it |
| Out | A kick begins | `kick_out` has passed | The view's offset goes from where it is to the kick's angle |
| Back | The view has reached the angle | `kick_back` has passed (to Still); or a larger kick begins (to Out) | The offset returns to 0 |

**The slowed moment** (one):

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Free | The start; `slow_gap` has passed since the last ended | A case of rule 48, and `slowed_moments` On | Nothing is asked of Game flow |
| Slowed | A case of rule 48 | Its length has passed on the interface clock | Game flow has been asked for the case's speed and length |
| Resting | A slowed moment has ended | `slow_gap` has passed (to Free); or a hero falls (to Slowed) | A dying creature or a telling blow asks for nothing |

**The ring of an aimed burst** (one for each such act in its wind-up):

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Absent | The start | An aimed burst begins its wind-up | Nothing |
| Following | The wind-up began | The act is released, broken or fizzles | The ring lies where the burst would fall now, at its true radius |
| Flaring | The act is released and goes off | `burst_time` has passed | Each piece flares; the burst fills the radius |
| Dropped | The act fizzles | `piece_life` has passed | The pieces lie grey where they were |

**A thrown piece**: Flying (it was thrown), then Lying (it has come to rest),
then removed, `piece_life` after it was thrown or sooner under rule 47.

**A soft card**: Drifting (it was thrown), then removed, `soft_card_life`
after it was thrown or sooner under rule 47. It never lies (ruling R100).

**A hero's cry**: Free, or Quiet for `cry_gap` after that hero last cried.
**A hero's band cue**: Free, or Quiet for `band_cue_gap` after that cue
last sounded for that hero.

**The bright count**: the number of frames in the last second in which a
bright effect began at full. Below `flash_max`, the next is full; at it,
the next is dim.

### Interactions with Other Systems

Systems marked * are not yet designed; what is said of them is what this
document needs from them.

| System | Sends in | Takes out | Rule |
|---|---|---|---|
| 8 Hero actions | Its rule 28: act began (hero, slot, act, wind-up length), released (fizzled, whiff), broken, hero ready. Each hero's hand state, asked when a blow lands, to know a blow taken on the shield (rule 20). Each act's `look`. A strike's reach and angle. Where an aimed burst would fall, each frame | The list of hero looks (rule 9) | 9, 11 to 22 |
| 9 Hits, damage and defence | "Strike resolved" (for each receiver: quality, harm, went down, staggered, pushed, immune, turned; the place and the source; the strike's reason word, such as `fall` or `return`), "whiff", "staggered". Where each shot is, each frame; when it is spent and on what. A burst going off. Harm from a fall, known by the reason `fall`. The last `account_keep` blows | The wording of the account. Nothing that changes an outcome | 23 to 34, 38, 52 |
| 10 Conditions | Laid, not laid (and why), tick, ended; the family and kind | How a creature wears each kind. The sounds | 42 to 45 |
| 12 Creature behaviour | Its rule 39: mind changed, cried, act began (`look`, tell length), aim locked, released (whiff), broken, open began and ended, gave up. A release's reach and angle | The list of creature looks (rule 10). The developer's overlay | 10, 11, 39, 40, 53 |
| 13 Creature roster and threat reading | Hurt state changed; creature died; rank; standing to the party; the kind's `stuff` | Two asks: a `stuff` word on each kind, and a limp offset for each kind that walks | 24, 27, 41, 42, 48 |
| 7 Heroes and party | Band changed; hero fell; hero raised; health gained; attribute raised; each hero's slot and voice set; the party's size | Nothing | 12, 31, 35 to 37 |
| 30 HUD | Whether the HUD is whole. `marks_shown` and `plate_reel_time` | Four asks: a row for the edge marks; the cleat; marks on the read; two messages (rules 29, 34, 42, 43) | 29, 34, 42, 43 |
| 36 Sound playback and mix | Nothing | Every definition of rule 46 and each request to play. What is heard is Sound's to decide | 46 |
| 6 Game flow | The two clocks; the mode | Requests to slow the world | 48, 51 |
| 1 Input and bindings | Nothing | Requests for vibration | 33 |
| 2 Party movement and camera | The view; a source's bearing from it | The kick, as an offset laid on top of the view | 32 |
| 5 Interaction * | Nothing | Nothing. It aims from the view without the kick | 32 |
| 28 Settings * | The four stored options | The options and their defaults | 50 |
| 29 Interface foundation | The edge frame; the kit's vellum, ink and text sizes; interface motion; `flash_max` | Nothing | 28, 29, 49 |
| 4 Period rendering * | How many moving lights the picture can afford, and how they are drawn, within what the rendering decision record measures (ruling R77); how far toward the eye a look's light stands, which is the rendering record's figure (`light_stand_off`); and, when it is written, the rule for the carried light in sun (proposed; ruling R100) | The pieces, cards and traces to draw; cards have soft edges that blend into the picture, are read with filtering and fade out over `fx_fade_out` (rule 7; ruling R79); a soft card is see-through, so that at its thickest at least half of what lies behind it shows (rule 49; ruling R100); a shadow only for a thing at least `shadow_min` wide (ruling R80); the lights of rule 10a, at most `fx_lights_max`, one to a carrier, casting no shadow | 7, 10a, 49 |
| 11 Spells and schools * | Each spell's `look`, and the stuff of its ring and burst. The light the party carries (a torch spell), always drawn while it is lit and outside `fx_lights_max` (ruling R77), lit and put out over no less than `light_rise` (ruling R78). When it is lit is the player's; in sun its strength follows the party's sun share (rule 10a; proposed, ruling R100) | The looks it may name, and the fields of a look's light, `light_start_share` among them (ruling R100) | 9, 10a, 16 |
| 32 Hero menus * | Nothing | The account's lines, for a hero's page | 52 |
| 42 Accessibility options * | Nothing | A caption key for every Tell and Critical sound; the four options; the rule that every Tell has a visible equal | 4, 46, 50 |

Three joins need saying plainly.

- **With the HUD, on a blow.** One blow on a hero makes five things. The
  plate's knock and the hurt picture are the HUD's. The edge mark, the
  sound of the blow, the cry and the kick are this system's. Both read the
  same announcement and neither waits for the other.
- **With Hits, on time.** Hits proposed how long each blow's moment lasts
  (80, 120 and 200 ms). Those are lengths of pictures. No rule in Hits,
  Hero actions or Creature behaviour waits for one of them. Hits proposed
  them on the interface clock; they are on the world clock here, because
  the flinch and the thrown pieces are things in the world (rule 51).
- **With Sound, on what is heard.** This system asks; Sound decides, by
  importance, distance and its voice budget. So what the ear gets first is
  set by the importance each sound is given in rule 46, and by nothing else
  (rule 8). A sound lowers others by its importance wherever it is played,
  the Interface group included (Sound's rule 19), so the plate's cues stay
  in Interface and still lower the fight's noise when they are Tell or
  above. The Interface group has `interface_voices`, 6, of its own (raised
  from 4 at this document's request), enough for four heroes ready in one
  frame with a band cue and a condition cue (Open Questions).

## Formulas

Ten formulas. None of them touches health, time or aim: each places, sizes
or limits something shown or heard.

### 1. The parts of a wind-up sound

The wind-up sound formula is defined as:

`crest_span = crest_lead / pitch`
`crest_at = max(0, windup − crest_span)`
`onset_used = min(onset_len, crest_at)`
`body_len = crest_at − onset_used`
`crest_from = max(0, crest_lead − windup × pitch)`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| windup | float | 0.1–10 s | Hero actions, Creature behaviour | The length of the act's wind-up, or of the creature's tell |
| onset_len | float | 0.04–0.15 s | this document | The length of a look's onset. Starting value 0.08 |
| crest_lead | float | 0.08–0.25 s | this document | How long the crest lasts as recorded, and so how long before the release it begins at pitch 1. Starting value 0.12 |
| pitch | float | 0.5–1.0 | formula 7; 1 for a hero | The pitch the crest is asked at: `rank_pitch` for a creature's crest, 1 for a hero's |
| crest_span | float | 0.08–0.5 s | calculated | How long the crest lasts when it is played at `pitch` |
| crest_at | float | 0–10 s | calculated | When the crest begins, counted from the act's start |
| onset_used | float | 0–`onset_len` | calculated | How much of the onset is played |
| body_len | float | 0–10 s | calculated | How long the body plays |
| crest_from | float | 0–`crest_lead` | calculated | How far into the recorded crest it is entered, when the act is shorter than `crest_span` |

**Output Range:** the three parts always add up to `windup`, and the crest's
peak is always at `windup`.

**Example:** `hew`, 1.1 s: the crest begins at 0.98 s, the onset is 0.08 s
and the body 0.90 s.

Boundaries worked: `cut`, 0.45 s: 0.08, 0.25, crest at 0.33. `stand_over`,
0.25 s: 0.08, 0.05, crest at 0.13. `plod_smash`, tell 1.2 s, of the Mossback, rank 3, so pitch
0.88: the crest lasts 0.136 s, so 0.08, 0.984, crest at 1.064. `dart_bite`, 0.5 s: 0.08, 0.30, crest at 0.38. An act of
0.15 s: onset 0.03, no body, crest at 0.03. An act of 0.10 s: no onset, no
body, and the crest is entered 0.02 s in. A tell of 0.15 s at pitch 0.6: no
onset, no body, and the crest is entered 0.03 s in (0.12 − 0.15 × 0.6), so
that what is left of it, 0.09 s as recorded, lasts 0.15 s.

### 2. A hero's side

The slot offset formula is defined as:

`slot_offset = (slot − (party_size + 1) / 2) × slot_step`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| slot | int | 1–4 | Heroes and party | The hero's slot; 1 is the leftmost plate |
| party_size | int | 1–4 | Heroes and party | How many heroes are in the party |
| slot_step | float | 0.15–0.5 m | this document | The distance between neighbours' sides. Starting value 0.3 |
| slot_offset | float | −0.75 to 0.75 m | calculated | Where the hero's arc or shot starts, to the left (below 0) or right of the view's middle |

**Output Range:** −0.45 to 0.45 m at the starting value.

**Example:** four heroes: −0.45, −0.15, 0.15 and 0.45 m.

Boundaries worked: three heroes: −0.3, 0 and 0.3. One hero: 0. The sign of
`slot_offset` is also "the side of the hero who was struck" in rule 29: a
hero at 0 puts a mark on both sides.

A drawn arrow (rule 15) starts `slot_offset` to the side of the true path
and `shot_drop` below it, and is brought onto the path in a straight blend:

`join_share = max(0, 1 − flown / shot_join)`

where `flown` (0 m and up) is how far Hits has moved the shot from its start
and `shot_join` is 3.0 m (1.0 to 6.0 m). The arrow is drawn at the true
position plus `join_share` times both offsets. Example: slot 1 of four, at
1.5 m flown, the arrow is 0.225 m left of and 0.125 m below the true path;
at 3.0 m and beyond it is on the path. A shot that ends before 3.0 m is
drawn at its true end in its last frame, whatever `join_share` is.

### 3. Where an edge mark stands

The edge mark formula is defined as:

`edge_y = edge_run_top + (canvas_h − edge_run_foot − edge_run_top) × |bearing| / 180`
`side = the struck heroes' sides if |bearing| ≤ ahead_dead or |bearing| ≥ 180 − ahead_dead; otherwise right if bearing > 0, left if bearing < 0`
`barbed = |bearing| > behind_angle`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| bearing | float | −180 to 180° | Party movement, Hits | The direction of the one who struck, from the view: 0 is straight ahead, positive is to the right |
| canvas_h | float | 360–480 units | Interface foundation, formulas 2 and 3 | The height of the canvas, which is the height of the edge frame. 360 on a 16:9 screen. Not Interface foundation's `frame_h`, the sheet frame's height, which is always 360 (ruling R91) |
| edge_run_top | float | 132–180 units | this document | The head of the run, below the frame's head. Starting value 140 |
| edge_run_foot | float | 40–80 units | this document | The foot of the run, above the frame's foot. Starting value 44 |
| behind_angle | float | 100–150° | this document | Past this the mark is barbed. Starting value 120 |
| ahead_dead | float | 2–15° | this document | Within this of straight ahead or behind, both ends counted, the side is the struck hero's. Starting value 5 |
| slot_offset | float | −0.75 to 0.75 m | formula 2 | A struck hero's side: left below 0, right above 0, both at 0. A blow on several heroes takes each one's side, one mark to a side |
| edge_y | float | 132–440 units | calculated | The height of the mark's middle, down from the frame's head |

**Output Range:** from `edge_run_top` to `canvas_h − edge_run_foot`: 132 to
440 over the knobs' ranges. On a 16:9 screen at the starting values, 140 to
316.

**Example:** a blow from 90° to the right, on a 16:9 screen: `edge_y` is
140 + 176 × 0.5 = 228, on the right edge, plain.

Boundaries worked: 0°: 140 (and the side is the struck hero's, rule 29).
2° on Aldith, slot 1: 142, on the left, her side, though the source is to
the right. 5°: still the struck hero's side; 6°: the source's. 30°: 169. 120°: 257, the last plain mark. 121°: barbed. 150°: 287. 180°:
316 (side as for 0°). On a 16:10 screen, 400 high: the run is 140 to 356
and 90° stands at 248.

### 4. The figure on a chip

The chip formula is defined as:

`chip_value = the sum of harm over every hit on one creature in one frame`
`chip_look = the look that goes with the cleanest of those hits`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| harm | int | 0–9,999 | Hits | The health one hit took |
| chip_value | int | 1–9,999 | calculated | The figure shown. No chip is shown for 0 |
| chip_look | one of three | bracketed, plain, title | calculated | Rule 28. Glancing: the reading face, the figure in round brackets. Solid: the reading face. Telling: the title face. A condition's tick is bracketed |

**Output Range:** 1 to 9,999; a chip holds four figures.

**Example:** Corm's `hew` (telling, 31) and Aldith's `cut` (solid, 9) land on
one Mossback in one frame: one chip, "40", in the title face.

Boundaries worked: a blow turned by armour for 0: no chip. A tick of
poison for 2: "(2)", in the reading face. A glancing 3 alone: "(3)". A
glancing 3 and a solid 9 in one frame: "12", plain, the look of the cleaner
hit.

### 5. Who cries out

The cries formula is defined as:

`hurt_cries = max(0, cries_per_blow − fallers)`
`criers = the first hurt_cries heroes of H`

where H is every hero in the strike who lost health, was struck solidly or
tellingly, did not fall, and has not cried within `cry_gap`; a hard landing
is a strike, and solid, for each hero who lost health to it (rule 38). H
is ordered by health lost, most first, and by slot, lowest first, where two
lost the same.

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| cries_per_blow | int | 1–4 | this document | The most voices one strike draws. Starting value 2 |
| fallers | int | 0–4 | Heroes and party | Heroes this strike took to Down. Each speaks the "fall" line |
| cry_gap | float | 0.5–3 s | this document | The least time between one hero's cries. Starting value 1.2 |
| hurt_cries | int | 0–4 | calculated | How many "hurt" lines are spoken |

**Output Range:** 0 to `cries_per_blow` "hurt" lines; "fall" lines are not
limited.

**Example:** `loom_stamp` falls on all four for 24, 24, 26 and 22. Tobin,
slot 4, falls. One hurt cry is left, and Wenna, slot 3, lost the most: she
cries and Tobin speaks his fall.

Boundaries worked: all four lose 24 and none falls: Aldith and Corm, slots
1 and 2. Three fall: three fall lines and no hurt cry. A glancing blow on
one hero: no cry. Wenna cried 0.8 s ago: she is passed over and the next
in order cries.

### 6. The view kick

The kick formula is defined as:

`kick = min(kick_max, the largest kick_deg among this frame's causes)`
`a new kick replaces a running one if kick > offset_now`
`kick_units = tan(kick) / tan(view_fov / 2) × canvas_h / 2`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| kick_deg | float | 0–4° | this document | The angle for each cause (rule 32's table) |
| kick_max | float | 1–5° | this document | No kick is larger. Starting value 3.0 |
| offset_now | float | 0–`kick_max` | calculated | How far the view is off at this moment |
| view_fov | float | 50–75° | Party movement | The angle the picture's height spans. 60 at the start |
| canvas_h | float | 360–480 units | Interface foundation, formulas 2 and 3 | The height of the canvas, which is the height of the edge frame (ruling R91) |
| kick_units | float | 0–45 units | calculated | How far the picture's middle moves at the kick's peak. The view turns, so the shift follows the tangent of the angle (ruling R99) |

The offset goes from `offset_now` to `kick` in a straight line over
`kick_out`, and back to 0 in a straight line over `kick_back`.

**Output Range:** 0 to `kick_max`, at most 5° and about 45 units over the
knobs' ranges; at the starting values, 0 to 3° and 0 to about 16 units.

**Example:** a solid blow: 0.6°, which is about 3.3 units, 6.5 pixels on a
screen of 720 lines, out in 0.03 s and back in 0.15 s.

Boundaries worked: telling: 6.5 units. A stagger: 10.9. A fall: 16.3, which
is about 33 pixels at 720 lines. With the field of view at 50°, a fall moves
20.2 units; at 75°, 12.3. A solid blow and a stagger in one frame: 2.0°, not
2.6°. A solid blow 0.1 s after a stagger, with the view still 0.9° off:
0.6 is not above 0.9, so nothing changes.

### 7. Rank in the ear

The rank pitch formula is defined as:

`rank_pitch = max(rank_pitch_min, 1 − rank_pitch_step × (rank − 1))`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| rank | int | 1–10 | Creature roster | The creature's rank |
| rank_pitch_step | float | 0.03–0.1 | this document | How much lower each rank sounds. Starting value 0.06 |
| rank_pitch_min | float | 0.5–0.8 | this document | The lowest a shared sound is played. Starting value 0.6 |
| rank_pitch | float | 0.5–1.0 | calculated | The pitch at which a shared sound is asked for; 1 is as recorded |

**Output Range:** `rank_pitch_min` to 1.0: 0.5 to 1.0 over the knobs'
ranges, 0.6 to 1.0 at the starting values.

**Example:** the Mossback, rank 3: 0.88, a little over two semitones down.

Boundaries worked: rank 1: 1.00. Rank 2: 0.94. Rank 5, the Fordbeast: 0.76,
nearly five semitones down. Rank 8 and above: 0.60.

`rank_pitch` is asked for as the request's `pitch` (Sound's rule 1a): a
multiplier of playback speed, 0.5 to 2.0, on the definitions that take it
(rule 46), with Sound's random pitch spread applied on top.
The two crests are defined with a pitch spread of 0 (formula 1).

### 8. What slowing costs

The slowing formula is defined as:

`time_lost = slow_length × (1 − slow_speed)`
`slowed_share_max = slow_length_max / (slow_length_max + slow_gap)`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| slow_length | float | 0.05–1.0 s | this document | The length of a slowed moment, on the interface clock |
| slow_speed | float | 0.1–0.9 | this document | The world's speed during it |
| slow_gap | float | 1–10 s | this document | The least time from the end of one to the start of the next. Starting value 3.0 |
| slow_length_max | float | 0.05–1.0 s | calculated | The longest moment that `slow_gap` governs: the kill's, 0.30 |
| time_lost | float | 0–0.9 s | calculated | How far the world falls behind the wall clock in one moment |
| slowed_share_max | float | 0–0.5 | calculated | The largest share of play that kills and telling blows can slow. Falls are left out: they are bounded by how often a hero can be felled and raised, not by `slow_gap` |

**Output Range:** `time_lost` 0.05 to 0.30 s at the starting values;
`slowed_share_max` 9%.

**Example:** a kill that mattered: 0.30 s at 0.35: the world loses 0.195 s.

Boundaries worked: a fall: 0.40 × 0.75 = 0.30 s. A telling blow on an open
creature: 0.10 × 0.50 = 0.05 s. The worst case, a kill every 3.3 s for as
long as the fight lasts: 0.30 / 3.30 = 9% of the time is slowed. Every
length is under Game flow's `slow_max_duration`, 1.0 s. A fall during a
kill's moment: Game flow runs the slower of the two speeds, and this
system's gap then counts from the later end.

### 9. Whether a bright effect is drawn at full

The bright formula is defined as:

`full = bright_effects is Full and bright_frames < flash_max and cover ≤ bright_cover_max`
`cover = min(1, π × r² / (pic_h × pic_w))`, where `pic_h = 2 × d × tan(view_fov / 2)` and `pic_w = pic_h × aspect`; `cover = 1` when `d ≤ r`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| bright_frames | int | 0–60 | calculated | The number of frames in the last 1.0 s of the interface clock in which a bright effect began at full |
| flash_max | int | 1–3 | Interface foundation | The most that may begin in a second. 3 |
| r | float | 0–20 m | the effect's data | The effect's largest radius: for a burst, its true radius |
| d | float | 0–100 m | calculated | The distance from the view to the effect's middle as it begins |
| view_fov | float | 50–75° | Party movement | The angle the picture's height spans. 60 at the start |
| aspect | float | 1.25–2.4 | the window | The picture's width over its height. 16:9 is 1.78 |
| cover | float | 0–1 | calculated | The share of the picture the effect would cover at its largest: a disc of radius `r` facing the view at distance `d`, over the picture's area at that distance |
| bright_cover_max | float | 0.1–0.4 | this document | Above this share an effect is dim. Starting value 0.25 |
| full | yes or no | | calculated | Otherwise the effect is drawn in its dim form |

Bright effects that begin in one frame count as one beginning, and all of
them are drawn alike.

**Output Range:** yes or no.

**Example:** sparks at 0, 0.2 and 0.5 s are full. A burst of fire at 0.8 s
is the fourth in the second and is dim. One at 1.05 s finds two beginnings
in the second before it and is full.

Boundaries worked: `kindle`, radius 2.5 m (a disc of 19.6 m², which
overstates a burst lying on the ground), at `view_fov` 60° and 16:9, where
the picture at distance d is 2.37 d²: at 16 m it covers 3.2% of the
picture; at 7 m, 16.9%; at 6 m, 23.0%, and is full; at 5 m, 33.1%, and is
dim. So a burst nearer than about 5.75 m never flares at full. At 2.5 m or
nearer the cover is 1. With the option Dimmed, nothing is full.

A look and the light it carries are one beginning.

Formula 9 judges only what is drawn brighter than the scene. The pieces of
rule 23 other than a turned blow's sparks, the soft cards and the pale puff
are not judged, and count toward neither `bright_frames` nor `cover`
(ruling R100).

Formula 9 judges an effect once, as it begins. Rule 49's case of a tell is
judged in each frame on top of it: an effect judged full is drawn in its dim
form in every frame in which its card lies over a creature whose tell has
begun and not yet ended, as seen from the eye (ruling R79).

### 9a. A light's strength

The light formula is defined as:

`light_peak = light_strength` when the carrier is drawn at full, else `light_dim_share × light_strength`; it is worked as the carrier begins, from the form the carrier is drawn in that frame (formula 9, then rule 49's case of a tell on top of it), and again in each frame in which rule 49's case of a tell changes the carrier's form
`light_want = light_peak` while the carrier lasts and the light is among the `fx_lights_max` nearest the eye of the lights whose carriers last and whose `light_peak` is above 0 (rule 10a), else `0`
`light_now` starts at `light_start_share × light_peak` in the frame its carrier begins, when the carrier is drawn at full in that frame (formula 9, then rule 49's case of a tell on top of it) and the light takes a place in that frame (the next line); otherwise it starts at 0. It then moves toward `light_want` each frame: up by at most `light_peak × min(dt / light_rise, 0.5)`, down by at most `light_from × min(dt / light_fade, 0.5)`
A light whose `light_now` is 0 starts or rises only in a frame that began with fewer than `fx_lights_max` lights above 0, and only as many start or rise in that frame as places are free, nearest the eye first

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| light_strength | float | 0.5–1.5 | the look's data | Strength at the carrier, as a share of full sunlight on the same surface |
| light_dim_share | float | 0–0.5 | this document | The share of its strength a dim carrier's light reaches. 0.3 |
| light_rise | float | 0.05–0.2 s | this document | The time a light takes to come on from 0. 0.1 |
| light_start_share | float | 0–1 | the look's data | The share of its peak a light has in the frame its carrier begins. 1.0 for the burst of fire; 0 for a look that flies. Used only when the carrier is drawn at full in the frame it begins and the light has a place in that frame: the light of a carrier drawn dim from its first frame, and a light that had to wait for a place, start at 0 (ruling R100) |
| light_fade | float | 0.2–0.4 s | the look's data | The time it takes to go out from its peak |
| dt | float | 0–0.2 s | the clock the carrier runs on | The frame's length on that clock; 0 while that clock is held, so a held light stays as it is |
| light_peak | float | 0–1.5 | calculated | The most the light reaches. Worked as the carrier begins, from the form the carrier is drawn in that frame (formula 9, then rule 49's case of a tell on top of it), and again in each frame in which rule 49's case of a tell changes the carrier's form; a change of the option is followed only by the carriers that begin after it |
| light_want | float | 0–1.5 | calculated | Where the strength is heading |
| light_from | float | 0–1.5 | calculated | The strength the light had in the frame it began to fall: the frame in which `light_want` first lay below `light_now` after not lying below it. So a light reaches its new level, or goes out, within `light_fade`, whether its carrier ended, it lost its place or a tell dimmed it (ruling R91) |
| light_now | float | 0–1.5 | calculated | The strength the light is drawn at this frame. It starts at `light_start_share × light_peak`, or at 0, as the third line above gives |

**Output Range:** 0 to 1.5. A light is removed when `light_now` reaches 0
after its carrier has ended. A light whose `light_peak` is 0 as its carrier
begins is not drawn; one whose peak falls to 0 while it is lit (rule 49's
case of a tell, with `light_dim_share` 0) goes out over `light_fade` and
gives up its place when it is out.

**Example:** `kindle`'s burst at full, `light_strength` 1.0,
`light_start_share` 1.0: 1.0 in the frame the burst begins. The burst
ends: 0.5 at 0.15 s after, gone at 0.3 s. At 10 frames a second it is 1.0
in its first frame all the same. With `light_start_share` 0.5 it is 0.5
as the burst begins and 1.0 from 0.05 s. With `light_start_share` 0 it is
0 as the burst begins, 0.5 at 0.05 s and 1.0 from 0.1 s, and at 10 frames
a second 0, 0.5 and 1.0 in its first three frames; a light that had to
wait for a place rises so from the frame it gets one. A light that loses
its place among the `fx_lights_max` falls the same way and keeps its place
until it is out; the nearer light that waited begins its rise in the frame
after. A light that is wanted again before it is out rises again from
where it is. The same burst drawn dim from its first frame (the fourth
beginning in a second, nearer than about 5.75 m, with its card over a
creature in its tell, or under the option Dimmed) is 0 as the burst begins
and 0.3 from 0.1 s, and reaches no more.

### 10. A share of the piece budget

The share formula is defined as:

`given = max(1, floor(asked × min(1, room / asked_total)))`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| asked | int | 1–15 | rule 23 | The pieces one hit effect asks for: its `burst_pieces`, and one more for a telling blow's soft card |
| asked_total | int | 3–200 | calculated | The pieces all of this frame's hit effects ask for |
| room | int | 0–96 | calculated | `fx_piece_max` less the pieces alive, after rule 47 has removed what it may |
| given | int | 1–15 | calculated | The pieces that effect throws |

**Output Range:** 1 to `asked`: 1 to 15 over `burst_pieces`' ranges (a
telling blow's 14 pieces and its card of dust).

**Example:** a sweep lands tellingly on four creatures while 80 pieces are
alive and none may be removed: room is 16, forty-four are asked for (ten
pieces and a card each), and each effect throws 4: three pieces and its
card, which is the last thing cut (rule 26; ruling R100).

Boundaries worked: room for all: each throws what it asked. Room 2, four
glancing hits asking 3 each: each throws 1, which is 4, and the two oldest
pieces alive are removed to make it. No hit effect is ever left out.

### Yardstick: the smallest things at the smallest window

At 720 lines a unit of the edge frame is 2 pixels.

| Thing | Size | On a screen of 720 lines |
|---|---|---|
| The edge mark for a glancing blow | 10 by 8 units | 20 by 16 pixels |
| The edge mark for a telling blow | 24 by 8 units | 48 by 16 pixels |
| The kick of a solid blow | 3.3 units | 6.5 pixels |
| A thrown piece 0.05 m across, at 8 m | 0.36° | 4 pixels |
| The same piece at 2 m | 1.43° | 17 pixels |
| A creature's fan of dust at a reach of 2.2 m, half-angle 50°, 100° across | 3.4 m wide | Across about half the picture (6.2 m wide) from 3 m |

A piece is made no smaller than `piece_size_min`, 0.05 m, so that it is at
least 4 pixels at the far end of fighting distance.

## Edge Cases

**Acts and their sounds**

- **If an act has no wind-up at all**: no wind-up sound is made. The release
  sound plays in the frame of the press.
- **If a wind-up's length changes while it runs**: the crest is moved to the
  new release time (rule 11). The body plays for as long as that leaves.
- **If a hero falls while winding up**: Hero actions announces the act
  broken with the cause "hero down". The wind-up sound stops and the fall
  plays (rule 36). The break cue is not played; the fall has said it.
- **If two heroes release in one frame**: two release sounds, each at its
  slot, and two arcs, each from its side. Neither is dropped.
- **If all four heroes become ready in one frame**: four ready cues sound
  together, at four pitches.
- **If an act names a look that is not in rule 9 or 10**: the act's
  definition is refused when it is loaded, and the fault names the act. No
  fallback look is used in play.
- **If the place an aimed burst would fall is behind a wall or out of
  view**: the ring lies there all the same and is hidden as any thing in
  the world would be. Nothing is drawn through a wall to show it.
- **If the ring lies under a creature**: it lies on the ground under it.
  Rule 6 is about what is hung on a creature; the ring belongs to a place.
- **If an arc would pass through a wall or a creature**: it is drawn at the
  strike's true reach and is hidden by whatever stands in front of it.
- **If a shot leaves the world or is spent where nothing is**: it is removed
  with no sound.
- **If the thing a spent shot stuck in moves or is removed** (a door, a
  crate): the shot is removed with it.
- **If a shot strikes something before it has flown `shot_join`** (a
  creature at arm's length, a wall at the party's back): in its last frame
  it is drawn at its true end, not at its blended place, so it sticks or
  breaks where Hits says it struck (rule 15, formula 2).
- **If a hero's act is released while the world is slowed**: its wind-up
  sound was slowed with the world and crests on the release (rule 11); the
  release sound plays at its own speed; the arc runs on the world clock, so
  it lasts longer on the wall clock.
- **If a slowed moment begins or ends inside a wind-up's crest**: the crest
  changes speed in that frame and goes on from where it is. Nothing is
  skipped or restarted.

**Blows on creatures**

- **If the creature struck is out of view**: no pieces are thrown and the
  budget is not charged. Every sound is still asked for.
- **If three heroes strike one creature in one frame**: three hit effects
  at their own places on it, one hit sound (the cleanest), one chip.
- **If a blow takes no health and was neither turned nor immune**: the
  glancing row of rule 23, and no chip.
- **If a blow kills**: the hit effect of its quality plays in the same
  frame as the roster's fall begins. The pieces fly as the body drops.
- **If a creature is struck while its last hit effect's moment has not
  ended**: a second effect begins. Moments do not queue and do not merge.
- **If a kind names no `stuff`**: its record is refused when it is loaded.

**Blows on the party**

- **If the one who struck is gone by the time the blow lands** (a stone in
  flight after its slinger died): the bearing is taken from where the blow
  came from, which Hits gives.
- **If a strike has no source at all** (a fall, a condition's tick, a
  return to safe ground): it is a direct strike and not a blow (rule 29),
  so it makes no edge mark and none of the other signs of a blow. If a
  hero falls from it, the view tips forward (rule 32). What a trap's strike
  shows is decided in the traps' document.
- **If the party turns while a mark stands**: the mark stays where it was
  put. It says where the blow came from when it landed; it does not follow
  the source round the edge.
- **If five blows land from five directions inside `edge_hold`**: four
  marks stand; the oldest is removed for the fifth.
- **If two blows from one side land within `edge_merge` of each other**: one
  mark, the larger size, with its hold started again. A plain mark and a
  hollow one merge to a plain one; barbed is kept if either was barbed.
- **If `view_kick` is Off**: no kick for any cause. The edge mark, the
  sounds and vibration are unchanged.
- **If a larger kick begins while one is coming back**: the view goes out
  from where it is (formula 6). It never jumps.
- **If the world is stopped while a kick is under way**: the kick finishes
  on the interface clock. The view is never left off its line.
- **If a blow lands on a hero in the frame a panel opens**: Game flow
  changes mode at the start of the next frame, so the blow is shown and
  heard in full; the mark is then removed with the HUD.
- **If the controller is unplugged while it shakes**: that is Input's. This
  system asks again for nothing.

**Bands, falls and rising**

- **If a hero falls to a condition's tick**: `hero.fall`, the fall line, the
  kick tipped forward, the slowed moment and the vibration. No edge mark.
- **If the last hero falls**: the fall plays as any other. What Game flow
  does next may take the world away in the following frame; the sound
  already asked for plays on, as Sound's rules allow.
- **If a hero is raised and falls again at once**: each fall plays in
  full. A fall is never held back by a gap: `hero.fall` has a `min_gap` of
  0 in Sound (rule 46; ruling R70), so no other fall holds it back. Its one
  limit, 0.5 s for the same hero, is kept by this system; only if that hero
  fell again within 0.5 s of its last fall would the second make no
  `hero.fall` of its own, the fall line and the rest of rule 36 still
  following.
- **If a hero's band rises** (Grave to Hurt by healing): no band cue.
  `hero.heal` plays.
- **If a hero's band changes with no blow** (the health limit changed): the
  band cue plays as for any entry, under `band_cue_gap`.
- **If two heroes enter Grave in one frame**: two cues at two slots.

**Slowed moments**

- **If two cases fall in one frame** (a telling blow on an open creature
  kills it, and it was Dangerous): one moment, the slower and longer of
  the two.
- **If `slowed_moments` is turned Off during a slowed moment**: that moment
  runs out, at most 0.4 s, and no other begins.
- **If a hero falls while the system is Resting**: the world slows. A fall
  is the one case `slow_gap` does not hold back.
- **If another system were to ask Game flow to slow the world**: none does.
  If one is added later, Game flow's "slowest wins" settles it and this
  system's gap still counts only its own moments.

**Conditions**

- **If a creature bears three conditions**: each shows in its own way at
  once (it drips, limps and sways). The read carries two marks and a tally.
- **If a creature that drips is out of view**: no drops are drawn. The tick
  is still heard.
- **If a condition is laid on a hero and on a creature in one frame**: two
  laying cues, one in each group, at the slot and at the creature.
- **If the same condition is laid again on a hero and replaces the old
  dose**: no laying cue plays, since the laying cue is for "laid" only
  (rules 42 and 45; ruling R31); the HUD's message says "replaced".

**Limits and time**

- **If a long frame swallows an effect's whole life** (an arc of 0.15 s in
  a frame of 0.2 s): it is drawn for that one frame. Whatever begins is
  seen at least once.
- **If the budget is full of pieces lying on the ground**: the oldest are
  removed first, before any piece in the air.
- **If the area changes while effects are alive**: all are removed and their
  sounds stopped (rule 51).
- **If the game is loaded from a save**: nothing of this system is there.
  A creature that still bears poison starts its drip again in the first
  frame the world runs, as at a laying: 3 drops then, and every 1.5 s after.
- **If there is no sound device, or every level is at 0**: every picture is
  as it was. Nothing waits on a sound (Sound's rule 22).
- **If `harm_numbers` or `bright_effects` is changed in the middle of a
  fight**: it holds from the next blow or the next bright effect.
- **If the window is narrower or wider than 16:9**: the edge marks stand on
  the edge frame's own left and right edges, wherever those are, and their
  run is measured from its head and its foot (formula 3).
- **If a burst's light must wait for a place**: the fire is drawn whole and
  its light starts at 0 when a place falls free, rising over `light_rise`
  (formula 9a). The fire is seen before its light; that is accepted, since
  a light is never the only sign.
- **If a burst begins over a creature in its tell**: it is drawn dim from
  its first frame, and its light starts at 0 and rises over `light_rise`
  to `light_dim_share` of its strength (rule 49, formula 9a; ruling R100).
- **If formula 10 gives a telling blow fewer than it asked**: its soft
  card is counted as one piece of the blow and is the last thing cut,
  because it is the telling blow's sign. Cut to 4 it throws 3 pieces and
  the card; cut to 1, the card alone (rule 26; ruling R100).

## Dependencies

| System | Direction | Nature |
|---|---|---|
| 8 Hero actions | This depends on it | Hard. Every sound and trace of a hero's act is driven by its rule 28. It reads this document's list of looks |
| 9 Hits, damage and defence | This depends on it | Hard. Hit effects, edge marks, cries and kicks are driven by "strike resolved", "whiff" and "staggered"; shots are drawn where it puts them |
| 12 Creature behaviour | This depends on it | Hard. Creature sounds and traces are driven by its rule 39. It reads this document's list of looks |
| 13 Creature roster and threat reading | This depends on it | Hard. Rank, standing, hurt states and death. It is asked for a `stuff` word and a limp offset on each kind |
| 7 Heroes and party | This depends on it | Hard. Bands, falls and rising; slots and voice sets |
| 10 Conditions | This depends on it | Hard for rules 42 to 45. Without it no condition is shown or heard |
| 36 Sound playback and mix | This depends on it | Hard. It plays every sound this document defines, and decides what is heard |
| 30 HUD | Each depends on the other | This depends on it, hard, for the edge mark (a place on its frame, and whether it is whole). The HUD is asked for four additions. It depends on this, soft: its tick takes its slot's note from `ready_steps` (its rule 38; ruling R73); without it the tick has one pitch |
| 29 Interface foundation | This depends on it | Hard for the edge frame, the chip's vellum and lettering, interface motion and `flash_max` |
| 6 Game flow | This depends on it | Soft. The two clocks and the mode; the slowed moment. Without slowing the rest stands |
| 2 Party movement and camera | This depends on it | Soft. The view, the bearing of a source, and a place to lay the kick |
| 1 Input and bindings | This depends on it | Soft. Vibration only |
| 28 Settings | This depends on it | Soft. Stores four options; this system works on their defaults without it |
| 4 Period rendering | This depends on it | Hard, when it is designed: it draws the pieces and cards. Provisional, not yet written: it also settles how many moving lights the picture can afford (`fx_lights_max`, rule 10a; ruling R77); where a look's light stands (`light_stand_off`, the rendering record's) and, proposed, the rule for the carried light in sun (ruling R100) |
| 11 Spells and schools | It depends on this | Soft. Each spell names a look and the stuff of its ring and burst, and a look of fire or magic carries a light (rule 10a). Provisional, not yet written: the light the party carries (a torch spell) is its own, one more light outside `fx_lights_max` (ruling R77). When it is lit is the player's; proposed: in sun its strength follows the party's sun share (rule 10a; ruling R100) |
| 32 Hero menus | It depends on this | Soft. A hero's page shows that hero's lines of the account |
| 42 Accessibility options | It depends on this | Hard. It builds on the four options, the caption keys and the rule that every Tell has a visible equal |

The index lists these (row 31): 8, 9, 13, 30 and 36, which it gave first;
the eight this document found, 7, 10, 12 and 29, and 1, 2, 6 and 28 as
soft; and 4 Period rendering, when it is designed. Row 42 lists this
system. The index's own question, whether this system depends on Input for
vibration and on Game flow for slowing, is answered yes to both, softly.

Both directions are stated. Hero actions, Hits, Conditions, Creature
behaviour, the roster, Heroes and party, Party movement, Game flow, Input,
Sound, the HUD and Interface foundation each name this system in their own
documents; where one asked a question of it, the answer is marked there
with this document's rule. Settings, Period rendering, Spells and schools,
Hero menus and Accessibility options are not designed yet; what this
document needs of each is in the Interactions table. Of the three that
depend on this system, row 42 of the index lists it; rows 11 and 32 do not
yet, and are left to the next mapping pass.

## Tuning Knobs

Every figure is a first value for the combat room to correct. All are held
in data, none in code.

**Timing by ear**

| Knob | Starting value | Safe range | Too high | Too low |
|---|---|---|---|---|
| `onset_len` | 0.08 s | 0.04–0.15 s | Short acts lose their body, and looks blur together at the start | The look cannot be told from its first instant |
| `crest_lead` | 0.12 s | 0.08–0.25 s | The swell starts so early that it stops marking "now" | Too short to hear as a gesture; releases surprise |
| `sound_start_ms` | 50 ms | 0–50 ms | Past 50 the press and the sound come apart. It is Input's target and may not exceed it | No harm |
| `slot_step` | 0.3 m | 0.15–0.5 m | Arcs start outside what a body could reach | Four heroes' arcs start in one place and cannot be told apart |
| `ready_steps` | 0, 3, 7, 10 semitones | Any four that sound well together, at least 2 apart | Wide spreads turn four cues into four unrelated sounds | Under 2 apart, neighbours cannot be told |

**What an act leaves**

| Knob | Starting value | Safe range | Too high | Too low |
|---|---|---|---|---|
| `trace_time` | 0.15 s | 0.08–0.15 s | Not allowed: Creature behaviour caps a trace at 150 ms | Under 0.08 s a reach cannot be learned from it |
| `fan_cards` | 5 | 3–7 | Dust hides the creature's open pose | The fan does not read as an edge |
| `shot_drop` | 0.25 m | 0.1–0.5 m | Arrows seem to come from the knees | Arrows start in the middle of the picture and hide their target |
| `shot_join` | 3.0 m | 1.0–6.0 m | The drawn arrow stays off its true path for longer, and a near miss close by can be read wrongly | The arrow swerves visibly onto the path just after it leaves the hero's side |
| `stuck_time`, `stuck_max` | 20 s, 12 | 5–60 s, 4–24 | A battlefield bristling with arrows; cost | Spent shots blink out as they land |
| `ring_pieces` | 12 | 8–20 | Reads as a drawn circle | The radius cannot be judged |
| `ring_drop` | 3 m | 1–6 m | The ring drops far below a ledge and misleads | Over broken ground the ring keeps jumping into the air |
| `burst_cards`, `burst_time` | 8, 0.35 s | 4–12, 0.2–0.6 s | A wall of fire that hides the result | The spell seems to do nothing |
| `fx_fade_out` | 0.12 s | 0–0.3 s (at 0 a card or piece vanishes in one frame) | Cards linger, short things spend their whole time fading, and a swing's streak starts to smear | No harm; things blink out as before |

**A blow on a creature**

| Knob | Starting value | Safe range | Too high | Too low |
|---|---|---|---|---|
| `burst_pieces` (glancing, solid, telling, turned) | 3, 6, 10, 4 | 1–5, 3–9, 6–14, 2–6 | Confetti; the three qualities stop being told apart by eye | A solid blow looks like a miss |
| `burst_cone` | 50° | 30–80° | Pieces fly everywhere and say nothing of direction | A thin jet, like a leak |
| `piece_life` | 0.6 s | 0.3–1.5 s | Litter; the budget fills | Pieces vanish in the air |
| `soft_card_life` | 0.3 s | 0.2–0.6 s, and never above `piece_life` | Dust hangs over the creature after the blow has passed | The card spends its whole life fading and is never seen at full: at 0.12 s, with `fx_fade_out` 0.12 s, the look test's card did not read (ruling R100) |
| `soft_card_cover` | 0.5 | 0.3–0.5 | A tell behind the card is lost | The card does not read |
| `piece_size_min` | 0.05 m | 0.03–0.1 m | Chips the size of fists | Invisible at 8 m (yardstick) |
| `shadow_min` | 0.15 m | 0.1–0.3 m (raise it if a shadow of a thing this wide cannot be seen at 5 m, AC-09a) | Small stones and thin creature parts lose their shadows | Thin things throw shadows too faint to see under the wide soft edge, which read as smudges; cost |
| `num_time`, `num_rise`, `num_max` | 0.7 s, 10 units, 6 | 0.4–1.2 s, 4–20, 3–10 | Chips pile up over the creature | Cannot be read |

**A blow on the party**

| Knob | Starting value | Safe range | Too high | Too low |
|---|---|---|---|---|
| `edge_len` (glancing, solid, telling) | 10, 16, 24 units | 6–14, 12–20, 18–32 | Marks reach toward the middle of the picture | Glancing cannot be seen; the three cannot be told apart |
| `edge_hold` | 0.6 s | 0.4–1.2 s | Old marks stand while new blows land; the edge is always busy | Gone before the eye gets there |
| `edge_punch` | 3 units | 0–6 | The mark seems to stab | No harm; 0 is the still form |
| `edge_merge` | 12 units | 8–24 | Blows from different directions collapse into one mark | One attacker makes a stack of marks |
| `edge_max` | 4 | 2–6 | A fence of iron down the edges | A second attacker is not shown |
| `edge_run_top`, `edge_run_foot` | 140, 44 units | 132–180, 40–80 | The run is too short to tell front from behind | Marks stand over the messages, the map or the keys |
| `ahead_dead` | 5° | 2–15° | A blow plainly from one side is marked by who was struck | A creature dead ahead flickers the mark from side to side |
| `behind_angle` | 120° | 100–150° | Only a blow from straight behind is barbed | A blow from the flank is called "behind" |
| `cries_per_blow` | 2 | 1–4 | A chorus at every stamp | A blow on all four sounds like a blow on one |
| `cry_gap` | 1.2 s | 0.5–3 s | A hero being beaten goes silent | The same cry over and over |
| `band_cue_gap` | 4 s | 2–10 s | A hero who dips into Grave twice is told once | Health hovering at the line rings the cue again and again |
| `kick_deg` (solid, telling, stagger, fall, landing) | 0.6, 1.2, 2.0, 3.0, 1.5° | 0–1, 0.5–2, 1–3, 2–4, 0.5–2.5 | Aiming becomes a guess; queasy | A blow has no weight in the picture |
| `kick_out`, `kick_back` | 0.03 s, 0.15 s | 0.016–0.06 s, 0.08–0.3 s | Reads as a sway, not a blow | A flicker |
| `kick_max` | 3.0° | 1–5° | As `kick_deg` | Falls and staggers look alike |
| Vibration (rule 33's table) | 0.2 to 1.0; 0.08 to 0.5 s | Strength 0–1; length up to 0.5 s | Numb hands; nothing stands out | Cannot be felt |

**Creatures and conditions**

| Knob | Starting value | Safe range | Too high | Too low |
|---|---|---|---|---|
| `tell_sounds_max` | 4 | 2–6 | A crowd's wind-ups turn to noise | A creature's tell is silent while another's plays |
| `heavy_rank` | 3 | 2–5 | Only giants fall heavily | Everything falls heavily and nothing does |
| `rank_pitch_step`, `rank_pitch_min` | 0.06, 0.6 | 0.03–0.1, 0.5–0.8 | Large creatures' shared sounds turn to mud | Rank cannot be heard |
| `cond_fx_pieces`, `cond_fx_period` | 3, 1.5 s | 1–4, 1–3 s | A poisoned creature looks like a fountain | The drip is missed |

**Limits**

| Knob | Starting value | Safe range | Too high | Too low |
|---|---|---|---|---|
| `fx_piece_max` | 96 | 48–192 | Cost | Blows on a crowd throw one piece each |
| `hit_fx_max` | 12 | 6–24 | Cost | Effects are cut off mid-air in a crowd |
| `fx_frame_ms` | 1.0 ms | A *proposal* for the technical director | Cost | Nothing can be drawn |
| `fall_slow` | Speed 0.25 for 0.40 s | 0.1–0.5; 0.2–0.6 s | The fight stops for every fall | A fall passes like any blow |
| `kill_slow` | Speed 0.35 for 0.30 s | 0.2–0.6; 0.15–0.5 s | Every hard fight ends in treacle | No weight on the kill |
| `open_slow` | Speed 0.50 for 0.10 s | 0.3–0.8; 0.05–0.15 s | The other three hands' timing is upset | Cannot be felt; remove it instead |
| `slow_gap` | 3.0 s | 1–10 s | Slowing is so rare it reads as a fault | Slowing becomes the rhythm of the fight |
| `bright_cover_max` | 0.25 | 0.1–0.4 | A near burst floods the picture | Every burst is dim |
| `fx_lights_max` | 6 | 0–7 (a first value: 4 Period rendering settles what the picture affords, rule 10a. At most 7, so that with the light the party carries the sum is never above the eight lights the rendering path gives one piece of the world; ruling R89) | Cost; a crowd of fire lights the whole place and the lights stop meaning anything | Fewer fires light their place; at 0 none does, and the game must read the same, since a light is never the only sign |
| `light_rise` | 0.1 s | 0.05–0.2 s | A light that goes with a carrier drawn dim or under Dimmed, waited for a place, returns after a tell or flies with a shot swells late and trails its carrier | Such a light snaps on; a dim burst, which is not counted, then reads as a flash |
| `light_start_share` | 1.0 for the fire burst; 0 for a look that flies | 0–1 | At 1.0 the light of a burst drawn at full is whole in the burst's first frame: in sun that is a flash, and it is counted as one beginning (rule 49). It never acts on a burst drawn dim | The fire is drawn before it lights anything and reads as a card laid on the picture; at 0 the look test measured no light in a hit's first frame (ruling R100) |
| `carried_light_ease` (proposed, with rule 10a's carried light in sun) | 0.35 s | 0.25–0.6 s | The light lags the party: it still burns a step or two out into the sun, and is slow to come back in a doorway | A step is seen on the walls at a doorway; at a mover's 0.15 s the look test measured one |
| `light_dim_share` | 0.3 | 0–0.5 (set it by eye in the darkest place the combat room has) | The option Dimmed changes little, and a near burst still floods its place with light | A dim burst lights nothing; at 0 its light is not drawn |
| The fire burst's light: `light_reach`, `light_strength`, `light_fade` | 6 m, 1.0, 0.3 s | 4–8 m, 0.5–1.5, 0.2–0.4 s | The burst lights far past its radius, outshines the sun and lingers after it, and reads as a glow | The burst's light is not seen, or blinks out |

**What must hold between them**

- `trace_time` ≤ 0.15 s, Creature behaviour's cap.
- `onset_len` + `crest_lead` ≤ the shortest wind-up of the eight first acts
  (`stand_over`, 0.25 s) and ≤ `tell_min` (0.4 s), so that every first act
  and every creature's act has an onset and a whole crest. Today 0.20. A
  later act may be as short as Hero actions' `wind_up_min`, 0.15 s; formula
  1 then cuts its onset short, and its crest still lands.
- `edge_run_top` ≥ `edge_margin` + `msg_stack_max` + 4 (132) and ≥
  `edge_margin` + `map_slot` + 4 (84). `edge_run_foot` ≥ `edge_margin` +
  the height of a corner key's tag, 18 (the HUD's rule 34), + 4 (30). Today
  140 and 44.
- `kick_out` + `kick_back` < `edge_hold`: the view is still again before
  the mark goes. Today 0.18 against 0.6.
- Every slowed length ≤ Game flow's `slow_max_duration` (1.0 s).
- `slowed_share_max` (formula 8) ≤ 0.10. Today 0.09. Falls are outside
  this bound, and that is accepted: each is a rare, heavy moment.
- `fx_piece_max` ≥ 4 × (the top of `burst_pieces` for telling + 1): a
  sweep that lands tellingly on four throws in full when nothing else is
  alive, at any telling value in range. Today 96 against 60.
- `cond_fx_period` ≤ the shortest tick of any condition that drips (3 s),
  so that a dripping creature drips at least once between two ticks.
- `tell_sounds_max` ≥ `tells_at_once` (2).
- `behind_angle` > 90°.
- The three `edge_len` values differ by at least 4 units, and the three
  `burst_pieces` for a clean hit by at least 2.
- `soft_card_life` ≤ `piece_life`, and `soft_card_life` ≥ 2 × `fx_fade_out`,
  so that a soft card is whole for at least half its life. Today 0.3
  against 0.6 and against 0.24.

**Knobs owned elsewhere that act here**

| Knob | Owner | Effect here |
|---|---|---|
| `tells_at_once`, 2, and `tell_min`, 0.4 s | Creature behaviour | How many wind-up sounds there are to hear, and the shortest of them |
| `steal_fade`, `slot_pan`, `interface_voices` | Sound playback and mix | How a cut sound ends; how far apart the slots sound; how many of the plate's cues can sound at once |
| `slow_max_duration`, 1.0 s | Game flow | The longest slowed moment |
| `view_fov`, 60° | Party movement | How far a kick moves the picture (formula 6) |
| `flash_max`, 3, and interface motion | Interface foundation | The bright limit; whether the edge mark punches |
| `marks_shown`, 2; `plate_reel_time`, 0.3 s | HUD | Marks on the read; how long the cleat lies |
| `account_keep`, 32 | Hits, damage and defence | How many blows the account holds |
| `bar_rest`, 6.0 s | Conditions | How long the "steadied" pin shows on the read |

## Visual/Audio Requirements

The rules above say what each event makes. This table is the same thing in
one place, in the order of weight (rule 8).

| Event | Seen | Heard | Priority |
|---|---|---|---|
| A creature begins an act | Its wind-up pose (12) | Its wind-up sound, as long as the tell; the darker crest at the end | Highest |
| A creature's aim locks | Its locked pose (12) | The lock knock | Highest |
| A hero falls | The plate's Down shape (30); the view kicks; the world slows; the blow's edge mark at full size | `hero.fall`; the hero's fall line | Highest |
| A creature is open | Its open pose (12) | Its open sound | Highest |
| A blow lands on a hero | The edge mark on the blow's side; the view kicks; the plate knocks (30) | The blow, placed at its source; a cry; from behind, one more cue | High |
| A hero is staggered | The plate reels, or the cleat (30); the larger kick | The stagger cue | High |
| A hero's band becomes Hurt or Grave | The plate's bitten edge (30) | The band's cue, once | High |
| A hero is ready | The plate's ready shape (30) | That slot's ready cue | High |
| A hero's act is broken | The plate's broken shape (30); the ring removed | The wind-up stops; the break cue | High |
| A hero's act begins | The plate fills (30); the ring, for an aimed burst | The wind-up sound at the slot | Medium |
| A hero's act is released | The arc, the arrow, or the burst | The release sound at the slot | Medium |
| A blow lands on a creature | Flinch (12); pieces of its stuff by quality | The hit sound and the stuff's sound | Medium |
| A blow is turned by armour | Sparks and grit; no flinch | A hard knock | Medium |
| A blow has no effect | A flat pale puff that drops | One hollow note | Medium |
| A whiff | The arc, and nothing after; a spent shot sticks or breaks where it struck | The sound of cut air for a reach, by its look (rule 9); a burst that meets nothing plays only its `burst.fire`; a spent shot plays only its `shot.spent.*` sound | Medium |
| A creature releases | Its release pose (12); the fan of dust, the stone, or the ring of dust | Its release sound, or its whiff | Medium |
| A creature reels, is hurt, is failing, dies | Its poses and its fall (12, 13) | Its own sounds; the heavy fall from rank 3 | Medium |
| A kill that mattered | The roster's fall; the world slows | The death sound | Medium |
| A condition is laid | On a creature: its drip, limp or sway. On a hero: the plate's mark (30) | The laying cue and the condition's own sound | Medium |
| A condition is not laid | Immune or steadied: the pale puff, or a message (30) | A dull cue, or a firm one | Low |
| A condition ticks or ends | The tube falls (30); at the end, the sign is removed | A soft tick; a short release | Low |
| A shot in flight, a shot spent | The made thing, with a shadow only if it is at least `shadow_min` wide (rule 7); it sticks, drops or breaks | A quiet flight sound; a small knock | Low |
| A hero rises, mends, gains an attribute | The plate (30) | Its cue | Low |
| A look of fire or magic is in the world | Its light on the place round it, following it and going out over `light_fade` (rule 10a); never the only sign | Nothing of its own | Low |

**Style, in one place.** Nothing by colour alone; no red for harm. No wash,
flash or tint over the picture. Nothing drawn on or over a creature.
Effects are pieces of the struck thing's own stuff, a few of them. Cards
have soft edges that blend into the picture; solid pieces have thickness.
No blood. No halo on or round a creature and no bloom over the picture. A
look of fire or magic may light the place round it, with no shadow, at most
`fx_lights_max` at once (rule 10a). Nothing fades in, eases in or smears;
a card or piece may fade out over `fx_fade_out` (rule 7). Only things at
least `shadow_min` wide throw a shadow. A bright effect is rare, bounded,
has a dim form and never hides a tell (rule 49). The
edge mark is iron and is interface: it appears, stands and is gone.

**What must be made** for the first room (four heroes, four kinds).

| Kind of thing | Count | Notes |
|---|---|---|
| Sound definitions | 142 names | Rule 46: 34 of them Tell or above, each with a visible equal and a caption key |
| Recordings for heroes' acts | 15 for wind-ups (7 onsets, 7 bodies, 1 crest), 7 releases, 2 whiffs, 1 fizzle, 1 break, 1 ready cue played at four pitches, 2 shield sounds | Bodies are made to be cut at any length |
| Recordings for shots and the burst | 2 flight loops, 2 spent, 1 burst of fire | |
| Recordings for blows | 3 hit sounds, 1 turned, 1 hollow note, 5 stuff sounds; 3 blows on the party, 1 from behind, 1 hard landing | Each with takes |
| Recordings for a hero's state | 7 cues; 3 lines in each of 4 voice sets, the "hurt" line in at least 3 takes | The fall cue is the heaviest sound in the game |
| Recordings for creatures | 9 for each kind (36); an onset, a body, a release and a whiff for each of 7 acts (28); 1 lock knock, 1 crest, 1 heavy fall | The roster already counts the cry of pain, the failing breath and the death sound |
| Recordings for conditions | 9 | Two laying cues, three kinds, tick, end, refuse, steadied |
| Streak cards for arcs | 4 sets | Light, heavy, wide, staff |
| Made things that fly | An arrow and its two broken halves; a sling stone | With thickness. The arrow and its halves throw no shadow; the stone throws one only if it is at least `shadow_min` across (rule 7) |
| The ring and the burst | An ember in three forms (lying, flared, dead); fire cards for the burst; a dim form of the burst | |
| Pieces | 2 shapes for each of 5 stuffs (10 small solids); 3 soft cards (dust, damp dust, spray; `scale` throws the `rag` card as it is), with soft edges, see-through so that at the thickest no more than `soft_card_cover`, 0.5, of what lies behind is covered (rule 49; ruling R100), read with filtering (rule 7); the pale puff; a dim form of the sparks | The pale puff must not look like dust |
| For conditions on a creature | A drop and the dark spot it leaves | The limp is the roster's: one more held offset for each kind that walks |
| The edge mark | 4 forms (plain, barbed, hollow, barbed and hollow) at 3 sizes | A piece for Interface foundation's kit |
| The chip for a figure | 1 | Vellum, from the kit |

That is about 150 recordings before takes, 4 sets of cards, 4 flying
things, some 20 small pieces and cards, and 2 interface pieces.

> **📌 Asset Spec**: Visual/Audio requirements are defined. After the art
> bible is approved, run
> `/asset-spec system:combat-presentation-and-feedback` to produce
> per-asset visual descriptions, dimensions and generation prompts from
> this section. The sound list goes to `/team-audio` as it stands.

## Game Feel

This system is where the fight's feel is made. The figures below are first
values for the combat room.

### Feel Reference

The plain, heavy, legible hit of *King's Field* and *Vagrant Story*: a
sound you could fight by and one or two things flying. The creak, the
pause and the slam of a great creature's blow in *Shadow of the Colossus*:
weight told by how long the warning is, not by how much is on screen.

Not the reference: numbers fountaining off a monster, hit-stop on every
strike, a red vignette when hurt, or the camera shake of a modern action
game. Each of those shouts over the thing this game asks the player to
listen for.

### Input Responsiveness

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|---|---|---|---|
| A press of `attack` or `quick_spell` to the onset of the wind-up sound | 50 | 3 | Input's target; `sound_start_ms`. The plate's first fill is the HUD's, under the same figure |
| The release to its sound and the first card of its arc | 16 | 1 | In the frame Hero actions announces it |
| "Strike resolved" to the hit effect and the hit sound asked | 16 | 1 | The flinch is Creature behaviour's, in the same frame |
| A blow on a hero to the edge mark standing and the kick under way | 16 | 1 | The mark is whole in its first frame |
| A creature's tell beginning to its wind-up sound asked | 16 | 1 | The sound device's own delay is Sound's |
| The view turning to the ring lying in its new place | 16 | 1 | The ring never trails the view |
| A change of an option to its effect | The next event | | Nothing in the air is redrawn |

### Animation Feel Targets

Frames are at 60 to the second.

| Animation | Startup Frames | Active Frames | Recovery Frames | Feel Goal | Notes |
|---|---|---|---|---|---|
| The arc of a swing | 0 | 9 | 0 | A stroke already made | Cards arrive in order over the first 4 or 5 frames, each whole; they fade out over `fx_fade_out` and all are gone at frame 9 |
| A creature's fan of dust | 0 | 9 | 0 | The edge of where it reached | Whole in its first frame |
| Thrown pieces | 0 | About 20 in the air | To frame 36, lying | They are heavy: they fall fast and stop | No bounce worth the name |
| A telling blow's soft card | 0 | 18 | 0 | A puff knocked loose, gone before the next blow | Whole in its first frame; it fades over its last 7 frames (`soft_card_life`, `fx_fade_out`; ruling R100) |
| The burst of fire | 0 | 21 | 0 | A cough of flame, not a glow | Ring pieces flare for 2 frames. Drawn at full, its light is whole in its first frame; drawn dim, its light rises over 6 frames (rule 10a; ruling R100) |
| The edge mark | 0 | 36 | 0 | Iron driven into the frame | With motion on, 6 frames of punch at the start |
| The view kick | 2 out | 0 | 9 back | A jolt, not a sway | Straight lines out and back; no overshoot |
| The chip | 0 | 42 | 0 | A note pinned up and taken down | Rises 10 units over its life |
| The crest of a wind-up sound | 7 before the release | | | "Now" | Its peak is the release frame |

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|---|---|---|---|
| A glancing blow on a creature | 80 | 3 pieces to the side; a scrape | No |
| A solid blow on a creature | 120 | Flinch; 6 pieces; a thud | No |
| A telling blow on a creature | 200 | The larger flinch; 10 pieces and dust; a deep sound with a tail. On an open creature the world runs at half speed for 100 ms | `slowed_moments` |
| A blow turned by armour | 80 | Sparks and grit; a hard knock | `bright_effects` |
| A blow with no effect | 120 | A pale puff that drops; the hollow note | No |
| A solid or telling blow on the party | 180, and the mark stands 600 | The edge mark; a kick of 0.6° or 1.2°; the blow's sound; a cry; a shake of the controller | `view_kick`; vibration |
| A hero staggered | 300 | The plate reels; a kick of 2.0°; the stagger cue | `view_kick`; interface motion |
| A hero falls | 400 | `hero.fall` over a lowered mix; the fall line; a kick of 3.0°; the world at a quarter speed | `view_kick`; `slowed_moments` |
| A kill that mattered | 300 | The death sound with the heavy fall; the world at about a third speed | `slowed_moments` |
| A burst of fire | 350 | The ring flares; up to 8 cards fill the radius | `bright_effects` |

### Weight and Responsiveness Profile

- **Weight**: carried by sound first and by the length of the warning
  second. A heavy act has a long, low wind-up and a release with a tail; a
  light one is short and dry. The picture adds a few pieces that fall fast.
- **Player control**: never taken. The kick moves the picture and not the
  aim; a slowed moment lasts at most 0.4 s and slows both sides alike.
- **Snap quality**: everything is whole in its first frame. There is no
  easing in anywhere in this system. A card or piece may fade out over
  `fx_fade_out`, inside its own time (rule 7).
- **Acceleration model**: none. The only thing that moves on a curve is
  what the world's gravity moves.
- **Failure texture**: every way an act can come to nothing has its own
  sign, and they are five different signs. A whiff is cut air and then
  nothing. A glancing blow is a scrape and three chips to the side. A
  turned blow is a knock and sparks. A blow with no effect is one hollow
  note and a puff that drops. A broken act is a snap and a fall in pitch
  before anything was thrown. A tester who says "it just didn't work" has
  found a fault in this system.

### Feel Acceptance Criteria

These are judged in the combat room, by people, and are not automated.

- [ ] After about 15 minutes, at least 4 of 5 testers release Corm's `hew`
  inside a creature's open part in 6 tries out of 10 while looking at the
  creature and not at the plates. Where they look is noted by an observer.
  This is the concept's own test.
- [ ] With the creature out of view, at least 4 of 5 testers can say, by
  ear alone, that it has begun an act, when its aim locked and when it
  became open.
- [ ] With the plates covered, at least 4 of 5 testers can say which hero's
  act is winding up, from its sound (its look and its side together, rule
  12).
- [ ] With the sound off, at least 4 of 5 testers can say which way a blow
  came from, and who was struck, after a single blow.
- [ ] Shown single blows at 4 m with the sound off, testers tell glancing,
  solid and telling apart at least 8 times in 10.
- [ ] Each of the five failures above is named correctly by at least 4 of 5
  testers the second time they meet it. Nobody says "it just didn't work".
- [ ] Nobody reports the kick or a slowed moment as making them lose their
  aim or their place. If 2 of 5 testers turn `view_kick` off unasked, its
  starting value becomes Off.
- [ ] A hero's fall is named by every tester as the heaviest moment of the
  fight, and nobody mistakes a rise for a fall.

## UI Requirements

This system puts two pieces on the picture, four rows on the options
screen and one list on a page. It takes no input of its own.

| What | Where | Rules |
|---|---|---|
| The edge mark | The left and right edges of the edge frame, in the run of rule 29. A passing piece; a row in the HUD's table of pieces | 29 |
| The chip with a figure | In the world's picture, at the place of a blow, drawn as interface. Only with `harm_numbers` On | 28 |
| Four options | The options screen, under a heading of their own, "The fight". Each row has a name and one line that says what it does | 50 |
| The account of a blow | A page off the system menu, and a hero's page in the hero menus | 52 |

**Words.** Every word is a text key.

- `ui.options.harm_numbers`, `.view_kick`, `.slowed_moments` and
  `.bright_effects`, each with a `.desc`. First wording: "Figures for
  harm", "The view is jolted by a blow", "The world slows at great
  moments", "Bright effects: full or dimmed".
- `ui.account.*`: the sentence shapes of rule 52 and one short reason for
  each way a blow can come to nothing (`glancing`, `turned`, `immune`,
  `steadied`, `out_of_reach`).
- `sound.<name>` for each of the 34 sounds that are Tell or above, for
  42 Accessibility options. First wording is plain and names the source:
  "The Mossback draws back", "Corm is ready", "Struck from behind".
- A line of the account is set in the reading face at the player's text
  size and may wrap.

**What it guards for the player.**

- Nothing is told by colour, by sound or by movement alone (rule 4).
- No flash of the whole picture; at most three bright effects begin in a
  second; one option dims them all (rule 49).
- The view's kick and the slowed moment can each be turned off (rule 50).
- With interface motion off, nothing of this system's interface moves.
- Vibration follows Input's on or off and strength, and carries no meaning
  that is not also seen and heard.

> **📌 UX Flag — Combat presentation and feedback**: this system has UI
> requirements. In Phase 4 (Pre-Production), run `/ux-design` for the
> account of a blow and for the four option rows **before** writing epics,
> and carry the edge mark into `design/ux/hud.md` with the HUD's own
> pieces. Stories that reference UI should cite `design/ux/[screen].md`,
> not this document directly.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|---|---|---|---|
| What a hero's act announces, and each act's `look` | `design/gdd/hero-actions.md` | Rule 28; the `look` field of rule 6; the eight first acts and their lengths; its Visual/Audio table | Data dependency |
| What a blow did | `design/gdd/hits-damage-and-defence.md` | "Strike resolved", "whiff" and "staggered"; quality; where a shot is; fall harm | Data dependency |
| How long each blow's moment lasts | `design/gdd/hits-damage-and-defence.md` | The impact moments it proposed, taken up in rule 23 | Rule dependency |
| The account of a blow | `design/gdd/hits-damage-and-defence.md` | Rule 25; `account_keep` | Ownership handoff |
| What a condition did | `design/gdd/conditions.md` | Laid, not laid, tick, ended; the families; `bar_rest`; the marks | Data dependency |
| A creature's conditions "as marks above the creature" | `design/gdd/conditions.md` | Its Visual/Audio table | Rule dependency: changed by rule 42 |
| What a creature announces | `design/gdd/creature-behaviour.md` | Rule 39; `tells_at_once`; `tell_min`; the 150 ms cap on a trace; the poses it lists | Data dependency |
| Nothing on or over a creature | `design/gdd/creature-roster-and-threat-reading.md` | Its Visual/Audio rule; rank; standing; the hurt states; the death fall | Rule dependency |
| A hero's bands, fall and rise | `design/gdd/heroes-and-party.md` | The health band; slots; voice sets | Data dependency |
| A place on the picture, and four additions | `design/gdd/hud.md` | Rule 4's table; rules 8, 17, 29, 30 and 36; `marks_shown`; `plate_reel_time` | Ownership handoff |
| How a sound is defined and played | `design/gdd/sound-playback-and-mix.md` | Groups, importance and placement; rules 8, 16, 17, 20, 21 and 22; `steal_fade` | Rule dependency |
| Slowing the world | `design/gdd/game-flow.md` | Rule 7; the two clocks; `slow_max_duration` | Rule dependency |
| Vibration, and the 50 ms target | `design/gdd/input-and-bindings.md` | Rule 20; the response target for `attack` and `quick_spell` | Rule dependency |
| The view | `design/gdd/party-movement-and-camera.md` | Rule 19; `view_fov`; "any shake of the view is system 31's" | Ownership handoff |
| The edge frame, the kit, motion and flashes | `design/gdd/interface-foundation.md` | The edge frame; the kit's vellum and text sizes; interface motion; `flash_max` | Rule dependency |
| Poses, feedback and effects | `design/art/art-bible.md` | Section 5's poses; "no combat grade, no red wash and no markers in the world"; the Effects line; the amendment of 2026-12-10 | Rule dependency |
| The pillars and the combat room's test | `design/gdd/game-concept.md` | Pillars 2, 4 and 5; the go/no-go on timing against tells | Rule dependency |
| What the picture can afford of moving lights | `docs/architecture/adr-0002-rendering-path.md` | What it measures; one sun in every place and at most eight lights without shadows (its Decision 4). 4 Period rendering settles `fx_lights_max` within it (rule 10a; ruling R77) | Rule dependency |

## Acceptance Criteria

Each criterion names its rule and its type. **Logic** and **Integration**
are automated, with the other systems' announcements played in by hand and
what this system asks of Sound, Game flow, Input and the drawing layer
caught and read. **Visual** and **UI** need a retained screenshot in
`production/qa/evidence/` and a lead's sign-off.

- [ ] **AC-01** (rule 1, Integration) **GIVEN** a whole fight in the combat
  room **WHEN** every request to slow the world and every request for
  vibration is recorded **THEN** each one was made by this system.
- [ ] **AC-02** (rule 2, Integration) **GIVEN** `slowed_moments` Off and
  one fight played from the same inputs twice, the second time with this
  system switched off (the On case is AC-78)
  **WHEN** Hits' record of every blow is compared **THEN** the two records
  are the same, blow for blow.
- [ ] **AC-03** (rule 3, Integration) **GIVEN** "strike resolved" for a
  solid blow in a frame **WHEN** that frame is drawn **THEN** six pieces
  exist at full size in it and the hit sound was asked for in it.
- [ ] **AC-04** (rule 4, Logic) **GIVEN** the list of rule 46 **WHEN** each
  definition of importance Tell or above is read **THEN** their names are
  exactly the 34 rule 46 lists (one Critical, 33 Tell), and each names a
  visible equal and a caption key.
- [ ] **AC-05** (rule 4, Visual) **GIVEN** one picture of each sign in rule
  4's table, turned to grey **WHEN** a lead looks at them **THEN** each
  still says what it says in colour.
- [ ] **AC-06** (rule 5, Visual) **GIVEN** each of the eight first acts
  **WHEN** it is wound up and released **THEN** no hand, weapon, body or
  shadow of the party is in any frame.
- [ ] **AC-07** (rule 6, Integration) **GIVEN** a release build with
  `harm_numbers` Off and a creature that is hurt, poisoned, hobbled, dazed
  and looked at **WHEN** what this system draws is listed **THEN** no
  interface piece, bar, ring, number, mark or outline is placed from that
  creature's position.
- [ ] **AC-08** (rule 7, Visual; ruling R79) **GIVEN** each effect of
  rules 14 to 16, 23 and 40 **WHEN** pictures of it are taken frame by
  frame **THEN** its cards have soft edges that blend into the picture, and
  no edge is dithered; each card and piece is at full strength in the frame
  it begins; each is gone within `fx_fade_out` of the end of its time; a
  solid piece seen edge-on has thickness; a soft card of rule 24, at its
  thickest, covers no more than `soft_card_cover`, 0.5, of what lies
  behind it, so at least half shows (rule 49; ruling R100); and no halo is
  drawn on or round a creature and no bloom over the picture.
- [ ] **AC-09** (rule 7, Logic; ruling R80) **GIVEN** an arrow 0.7 m long
  and 0.02 m thick, a stone 0.2 m across and a chip 0.05 m across **WHEN**
  each is made **THEN** the stone throws a shadow, and the arrow and the
  chip, whose smallest widths are under `shadow_min`, do not.
- [ ] **AC-09a** (rule 7, Visual; ruling R80) **GIVEN** the shadow's
  softness as chosen in the rendering decision record and a thing exactly
  `shadow_min` wide, on sunlit ground **WHEN** a picture is taken from 5 m
  and retained **THEN** its shadow can be seen in it. If it cannot,
  `shadow_min` is raised until it can.
- [ ] **AC-10** (rule 8, Integration) **GIVEN** the piece budget full with
  pieces lying on the ground, drops of a poison drip in the air and pieces
  of a blow on a creature in the air **WHEN** a new hit effect needs room
  **THEN** the lying pieces are removed first, then the drops, then the
  pieces of the blow, the oldest first within each; and rule 46's table
  gives every sound the importance rule 8's ear order names for it (the
  Critical and Tell names are AC-04's list).
- [ ] **AC-11** (rule 9, Logic) **GIVEN** the eight first acts **WHEN** each
  one's `look` is read **THEN** it is the one rule 9 names for it.
- [ ] **AC-12** (rule 10, Logic) **GIVEN** the four first kinds **WHEN**
  their seven acts' looks are read **THEN** each is in rule 10's table and
  no kind has two acts with one look.
- [ ] **AC-13** (rules 9 and 10, Logic) **GIVEN** an act whose `look` is
  "lunge", which is in neither table **WHEN** it is loaded **THEN** it is
  refused and the fault names the act.
- [ ] **AC-14** (rule 11, formula 1, Logic) **GIVEN** wind-ups of 1.1,
  0.45, 0.25, 0.15 and 0.10 s **WHEN** each sound is put together **THEN**
  onset, body and the crest's start are 0.08, 0.90, 0.98; 0.08, 0.25,
  0.33; 0.08, 0.05, 0.13; 0.03, 0, 0.03; and 0, 0, 0 with the crest
  entered 0.02 s in. **AND GIVEN** a wind-up of 1.2 s at pitch 0.88 and one
  of 0.15 s at pitch 0.6 **THEN** they are 0.08, 0.984, 1.064 (to the
  nearest millisecond) and 0, 0, 0 with the crest entered 0.03 s in.
- [ ] **AC-15** (rule 11, Integration) **GIVEN** `plod_smash` with a tell
  of 1.2 s **WHEN** it plays through and its lock is announced **THEN**
  `tell.lock` is asked for in the lock's frame, the creature's crest (the
  Mossback's, rank 3, asked at pitch 0.88) begins at 1.064 s, to the nearest
  frame, and the release sound is asked for at 1.2 s.
- [ ] **AC-16** (rule 11, Integration) **GIVEN** a hero's wind-up of 1.1 s
  broken at 0.6 s **WHEN** the break is announced **THEN** the wind-up
  sound is stopped in that frame and no crest is ever asked for.
- [ ] **AC-17** (rule 11, Logic) **GIVEN** a wind-up of 1.0 s that at 0.5 s
  becomes 1.4 s, and another that at 0.5 s becomes 0.55 s **WHEN** each is
  put together again **THEN** the first crest begins at 1.28 s and the
  second is skipped.
- [ ] **AC-18** (rule 12, formula 2, Logic) **GIVEN** parties of four,
  three and one **WHEN** each hero's side is worked out **THEN** it is
  −0.45, −0.15, 0.15, 0.45; −0.3, 0, 0.3; and 0 m.
- [ ] **AC-19** (rule 12, Integration) **GIVEN** Wenna in slot 3 of four
  **WHEN** she looses an arrow **THEN** her sounds are asked for with Slot
  placement and slot 3, and the arrow starts 0.15 m right of the view's
  middle and 0.25 m below it.
- [ ] **AC-20** (rules 12 and 21, Integration) **GIVEN** Aldith and Tobin
  become ready in one frame **WHEN** the cues are asked for **THEN** both
  are, at slots 1 and 4, ten semitones apart.
- [ ] **AC-21** (rule 13, Integration) **GIVEN** Corm is ready **WHEN**
  `attack` is pressed **THEN** `act.swing_heavy.windup` is asked for at
  slot 2 in the frame the press is announced (the 50 ms itself is Input's
  target and is measured there), and this system draws nothing in the world.
- [ ] **AC-22** (rule 14, Integration) **GIVEN** `sweep` is released
  **WHEN** its arc is drawn **THEN** it has 5 cards, every card lies at the
  strike's reach inside the strike's angle, the last has appeared by 0.075
  s and none is left after 0.15 s, whether or not the blow landed.
- [ ] **AC-23** (rule 15, Integration) **GIVEN** thirteen arrows spent
  against a wall inside 20 s, and one against a creature **WHEN** each is
  spent **THEN** twelve are stuck and the first is gone; the one that
  struck the creature became two pieces and nothing is fixed to the
  creature.
- [ ] **AC-24** (rule 16, Integration) **GIVEN** Tobin winds up `kindle`
  while the view turns **WHEN** each frame is drawn **THEN** twelve ring
  pieces lie on a circle of 2.5 m round the place Hero actions gives for
  that frame, and they are removed in the frame of the release.
- [ ] **AC-25** (rule 16, Visual) **GIVEN** the ring on the ground and the
  burst going off **WHEN** pictures are taken **THEN** the ring reads as
  scattered embers and not as a drawn circle, and the burst as a few cards
  of fire that fill the ring.
- [ ] **AC-26** (rules 9, 16 and 17, Integration) One act of each look.
  **GIVEN** `hew` (`swing_heavy`) released at nothing **WHEN** Hits
  announces the whiff **THEN** `act.whiff.heavy` is asked for, no hit sound
  is, and the arc was drawn. **GIVEN** `cut` (`swing_light`), `sweep`
  (`swing_wide`) and `rap` (`staff`) each released at nothing **WHEN** Hits
  announces each whiff **THEN** `act.whiff.light`, `act.whiff.heavy` and
  `act.whiff.light` are asked for, one each, and no hit sound. **GIVEN**
  `loose` (`bow`) released and its arrow spent against a wall **WHEN** Hits
  announces the whiff **THEN** `shot.spent.arrow` is asked for and no
  `act.whiff.*` sound is. **GIVEN** `kindle` (`cast`) released so that it
  goes off on empty ground **WHEN** it goes off **THEN** `burst.fire` is
  asked for once in the frame of the release, and when Hits announces that
  it met nothing no `act.whiff.*` sound and no second sound is asked for;
  **GIVEN** `kindle` released so that its burst meets a creature **THEN**
  `burst.fire` is asked for in the same way. **GIVEN** `stand_over`
  (`ward`) set and held with no blow on the party **WHEN** the hold ends
  **THEN** no `act.whiff.*` sound has been asked for.
- [ ] **AC-27** (rule 18, Integration) **GIVEN** `kindle` fizzles **WHEN**
  it is released **THEN** `act.fizzle` is asked for at slot 4, the ring
  pieces lie grey for `piece_life`, no burst is drawn and the bright count
  is unchanged.
- [ ] **AC-28** (rule 19, Integration) **GIVEN** a wind-up broken by a
  blow, and another broken because the hero fell **WHEN** each is
  announced **THEN** the first asks for `act.break` and the second does
  not; neither draws an arc.
- [ ] **AC-29** (rule 20, Integration) **GIVEN** `stand_over` held for its
  1.5 s with one blow taken on it **WHEN** the sounds asked for are listed
  **THEN** they are the wind-up, the set, `ward.blow` once and
  `ward.lower`, with no loop; and the blow's edge mark is hollow although
  the covering hero lost at least 1 health (rule 29: hollow means taken on
  the shield or turned by armour, not that no health was lost).
- [ ] **AC-30** (rule 22, Integration) **GIVEN** the hero who is up
  changes, a press is refused and a hold steps down **WHEN** this system's
  requests are listed **THEN** there are none.
- [ ] **AC-31** (rules 23 and 24, Integration; ruling R100) **GIVEN** one
  blow of each kind on a
  Mossback: glancing, solid, telling, turned, without effect **WHEN** each
  is resolved **THEN** the pieces thrown are 3, 6, 10 and a card of dust,
  4 of `grit`, and none with the pale puff; and the sounds are
  `hit.glancing`, `hit.solid`, `hit.telling`, `hit.turned` and
  `hit.immune`, the first three with `stuff.moss`. The card is removed
  `soft_card_life`, 0.3 s, after it was thrown, and is at full strength
  until `soft_card_life` less `fx_fade_out`, 0.18 s, and each piece is
  removed `piece_life`, 0.6 s, after it was thrown. **GIVEN** the same
  five blows (a) at 1 m with no bright effect near, (b) at 7 m beside a
  burst judged full, (c) at 5 m beside a burst judged dim, (d) at 7 m
  under the option Dimmed **THEN** in every case the number and kind
  thrown are as above; only the turned blow's sparks may be drawn in
  their dim form. **GIVEN** a solid and a telling blow on a Needlejaw
  **THEN** the solid blow throws 6 pieces and no card, and the telling
  blow 10 pieces and one card of dry dust, the `rag` card.
- [ ] **AC-32** (rule 23, Visual) **GIVEN** pictures of a glancing, a solid
  and a telling blow on each of the four kinds at 4 m **WHEN** a lead looks
  at them **THEN** the three can be told apart on every kind.
- [ ] **AC-33** (rule 24, Logic) **GIVEN** the four first kinds **WHEN**
  each one's `stuff` is read **THEN** it is `scale`, `rag`, `moss` and
  `mud`; and a kind with none is refused when loaded.
- [ ] **AC-34** (rule 24, Visual) **GIVEN** a telling blow on each kind
  **WHEN** a picture is taken **THEN** what flies is that kind's stuff and
  nothing in the picture reads as blood.
- [ ] **AC-35** (rule 25, Integration) **GIVEN** a solid blow from due
  south of a creature **WHEN** its pieces are thrown **THEN** each starts
  at the blow's place and leaves within 25° of due north; a glancing
  blow's leave within 25° of east or west.
- [ ] **AC-36** (rule 26, formula 10, Logic; ruling R100) **GIVEN** room
  for 16 pieces and four effects asking 10 each; and room for 2 and four
  asking 3 each **WHEN** shares are given **THEN** each gets 4; and each
  gets 1, with the two oldest pieces alive removed. **GIVEN** room for 16
  and four telling blows, each asking 10 pieces and its soft card
  **THEN** 44 are asked for and each throws 4: three pieces and its card,
  the card being counted as one piece and cut last.
- [ ] **AC-37** (rule 26, Integration) **GIVEN** a sweep that lands on four
  creatures, tellingly on one **WHEN** it is resolved **THEN** four hit
  effects begin, each at its creature, and in that frame exactly one hit
  sound is asked for, `hit.telling`, at the creature struck tellingly, with
  that creature's `stuff.*`; and a strike on all four heroes, tellingly on
  one and solidly on three, asks for `party.blow.telling` alone.
- [ ] **AC-38** (rules 27 and 41, Integration) **GIVEN** a Mossback that
  reels in mid-tell and then dies, and a Needlejaw that dies **WHEN** each
  is announced **THEN** the Mossback's wind-up sound stops and
  `plodder.reel` is asked for; its death asks for `plodder.death` and
  `death.heavy`; the Needlejaw's asks for `darter.death` alone.
- [ ] **AC-39** (rule 28, formula 4, Logic) **GIVEN** `harm_numbers` On and
  a telling 31 and a solid 9 on one creature in one frame; a turned blow
  for 0; a tick for 2 **WHEN** chips are made **THEN** they are "40" in the
  title face; none; and "(2)" in the reading face. **GIVEN** a glancing 3
  alone **THEN** "(3)" in the reading face; a solid 9 alone **THEN** "9" in
  the reading face; a glancing 3 and a solid 9 on one creature in one frame
  **THEN** "12" in the reading face with no brackets (rulings R93 and R94).
- [ ] **AC-40** (rule 28, UI) **GIVEN** `harm_numbers` On, then Off **WHEN**
  a creature is struck seven times in half a second, and a hero once
  **THEN** with it On six chips show, in ink on vellum, and none for the
  hero; with it Off none shows at all.
- [ ] **AC-41** (rule 29, formula 3, Logic) **GIVEN** a 16:9 frame and
  blows from 30°, 90°, 120°, 121° and 150° to the right, and 90° to the
  left **WHEN** each mark is placed **THEN** the heights are 169, 228, 257,
  258 and 287 on the right edge, the last two barbed, and 228 on the left
  edge; and on a frame 400 high, 90° stands at 248.
- [ ] **AC-42** (rule 29, Logic) **GIVEN** a blow from 2° on Aldith in slot
  1 of four, one from 178° on Tobin in slot 4, one from 0° on all four,
  and harm from a fall **WHEN** marks are placed **THEN** they stand on the
  left at 142; on the right at 314, barbed; one on each side at 140; and
  nowhere.
- [ ] **AC-43** (rule 29, UI) **GIVEN** plain, barbed, hollow and barbed
  hollow marks at the three sizes, with the message stack full at each of
  the three text sizes, the map drawn and both corners' keys shown
  **WHEN** a picture is taken **THEN** every mark is dark iron and not
  red, none touches a message, the map or a key, and none is within the
  clear middle; **GIVEN** the largest text size and a single message of
  six lines, which ends at 156 (the HUD's rule 6) **WHEN** a blow from
  straight ahead lands on the slot 1 hero **THEN** the mark at 140 on the
  left edge is drawn over the slip and is whole (ruling R95).
- [ ] **AC-44** (rule 29, Integration) **GIVEN** blows on the party
  **WHEN** the world is slowed, two land 8 units apart on one side, five
  land far apart, interface motion is off, and a panel opens **THEN** a
  mark stands 0.6 s of the interface clock; the two make one mark of the
  larger size; four stand and the first is gone; no mark moves; and all
  are removed with the HUD.
- [ ] **AC-45** (rule 30, Integration) **GIVEN** a solid blow from 40° and
  one from 150°, and one taken on the shield **WHEN** each lands **THEN**
  `party.blow.solid` is asked for at the striker's place; the second adds
  `party.blow.behind`; the third asks for `ward.blow` and no blow sound;
  and a shielded blow from 150° asks for `ward.blow` and
  `party.blow.behind`.
- [ ] **AC-46** (rule 31, formula 5, Logic) **GIVEN** a strike on all four
  for 24, 24, 26 and 22 in which Tobin falls; one for 24 each with no
  fall; one in which three fall; and a glancing blow **WHEN** the criers
  are chosen **THEN** they are Wenna, with Tobin's fall line; Aldith and
  Corm; nobody, with three fall lines; and nobody.
- [ ] **AC-47** (rule 31, Logic) **GIVEN** Wenna cried 0.8 s ago **WHEN** a
  strike hurts her most and Corm next **THEN** Corm cries and she does not.
- [ ] **AC-48** (rule 32, formula 6, Logic) **GIVEN** a solid blow; a solid
  blow and a stagger in one frame; a solid blow while the view is still
  0.9° off; and a cause of 4° **WHEN** each kick is worked out **THEN** it
  is 0.6°, or about 3.3 units; 2.0°; no change; and 3.0°.
- [ ] **AC-49** (rule 32, Integration) **GIVEN** `kindle` released at the
  peak of a 3.0° kick, and the same release with `view_kick` Off **WHEN**
  where it falls is read **THEN** the two places are the same, the body's
  facing never changed, and with the option Off the view's offset was 0
  throughout.
- [ ] **AC-50** (rule 33, Integration) **GIVEN** a telling blow on the
  party and, 0.05 s later, a glancing one, then a fall **WHEN** the
  requests to Input are listed **THEN** 0.7 for 0.18 s is asked, the
  glancing one's 0.2 is not, and 1.0 for 0.5 s replaces what is running.
- [ ] **AC-51** (rule 34, Integration) **GIVEN** a hero staggered with no
  act in hand **WHEN** it is announced **THEN** `hero.stagger` is asked for
  at the slot and the view kicks 2.0°; the cleat with motion off is the
  HUD's criterion. A stagger inside the plate's `knock_gap` asks for the
  cue all the same (ruling R83; the HUD's AC-78).
- [ ] **AC-52** (rule 35, Integration) **GIVEN** a hero who goes Whole to
  Hurt, is struck twice more in Hurt, goes to Grave, is struck in Grave,
  is mended to Hurt and falls back to Grave 2 s later; and another who
  goes Whole to Grave in one blow **WHEN** the cues are listed **THEN**
  the first makes `hero.band_hurt` once and `hero.band_grave` once; the
  second makes `hero.band_grave` alone.
- [ ] **AC-53** (rule 36, Integration) **GIVEN** a glancing blow fells
  Tobin, and another strike fells two heroes in one frame **WHEN** each
  is announced **THEN** in that frame `hero.fall` is asked for once, Flat
  and Critical; each fallen hero's fall line is asked for; the view kicks
  3.0°; Game flow is asked for 0.25 for 0.40 s; Input for 1.0 for 0.5 s;
  and the blow's edge mark is 24 long.
- [ ] **AC-54** (rule 37, Integration) **GIVEN** a hero is raised from
  Down (the raise giving health), then, more than 0.5 s later, mended
  three times in 0.4 s, then gains an attribute **WHEN** the cues are
  listed **THEN** they are `hero.rise` and the rise line, with no
  `hero.heal` for the health the raise gave; `hero.heal` once for the three
  mendings; and `hero.attr_raised`.
- [ ] **AC-55** (rule 38, Integration) **GIVEN** a fall that costs the
  party health **WHEN** it lands **THEN** `party.land_hard` is asked for,
  the view tips forward 1.5°, and no edge mark is made; and when it costs
  the four 5, 9, 9 and 3, Corm and Wenna cry, slots 2 and 3. **GIVEN** a
  return to safe ground that costs the party health (a strike with the
  reason `return`) **WHEN** "strike resolved" is announced **THEN** no
  `party.land_hard` is asked for and the view does not tip.
- [ ] **AC-56** (rule 39, Integration) **GIVEN** a Mossback played through
  unaware, wary, hunting, a whole `plod_smash` that misses, open, hurt,
  failing, giving up **WHEN** the sounds are listed **THEN** each row of
  rule 39's table was asked for once, at the creature's place, at the
  importance given; the whiff replaced the release; and the failing loop
  stopped when the state ended.
- [ ] **AC-57** (rule 39, Integration) **GIVEN** six creatures made to
  begin tells in one frame **WHEN** their wind-up sounds are asked for
  **THEN** at most four play, and they are the four nearest.
- [ ] **AC-58** (rule 40, Integration) **GIVEN** `plod_smash` released at
  nothing, `sling_shot` released, and `loom_stamp` going off **WHEN** each
  is drawn **THEN** a fan of 5 dust cards lies along an arc 2.2 m out,
  half-angle 50° (100° across, 3.4 m from end to end), the cards 25° apart
  with one at each end, for no more than 0.15 s; a stone is drawn where
  Hits puts it, with a shadow only if it is at least `shadow_min` across; and a ring of 12 dust cards lies at the burst's radius.
- [ ] **AC-59** (rule 41, formula 7, Logic) **GIVEN** ranks 1, 2, 3, 5 and
  8 **WHEN** the shared sounds' pitch is worked out **THEN** it is 1.00,
  0.94, 0.88, 0.76 and 0.60.
- [ ] **AC-60** (rule 42, Integration) **GIVEN** a Mossback that is
  poisoned, hobbled and dazed **WHEN** 3.0 s pass from the laying, the
  first poison tick falling at 3.0 s **THEN** drops fall from its head at
  0.0, 1.5 and 3.0 s, 3 each and 9 in all, the tick adding none; its limp
  offset and its dazed
  pose were asked for, `cond.lay.body` and `cond.lay.mind` were asked for
  at its place in the Effects group, and nothing is drawn above it.
- [ ] **AC-61** (rule 43, Integration) **GIVEN** a condition that slips,
  one refused as `immune` and one as `steadied`, each on a creature and on
  a hero **WHEN** each is announced **THEN** the first makes nothing; the
  second the pale puff and `cond.refuse` on the creature, and
  `cond.refuse.hero` with a request for the HUD's message on the hero; the
  third the same with `cond.steadied` and `cond.steadied.hero`.
- [ ] **AC-62** (rule 44, Integration) **GIVEN** poison ticks on a hero and
  then ends **WHEN** each is announced **THEN** `cond.tick.hero` is asked
  for and no cry, kick, vibration or edge mark is made; at the end
  `cond.end.hero` is asked for.
- [ ] **AC-63** (rule 45, Integration) **GIVEN** Dazed is laid on Corm
  **WHEN** it is announced **THEN** `cond.lay.mind.hero` and
  `cond.dazed.hero` are asked for in the Interface group at slot 2, the
  first as a Tell, and nothing is drawn over the picture.
- [ ] **AC-64** (rule 46, Logic) **GIVEN** the first room's sound data
  **WHEN** it is checked against rule 46 **THEN** its names are
  exactly rule 46's table expanded by the counting rule there, 142
  definitions, checked by comparing the two lists; each has a group, an
  importance and a placement as the table gives them; and each `cond.*`
  name has a `.hero` twin in the Interface group over the same recordings.
- [ ] **AC-65** (rule 47, Integration) **GIVEN** 96 pieces alive, some
  lying, while a creature's fan and a hero's ring are drawn **WHEN** a new
  hit effect begins **THEN** lying pieces are removed before flying ones,
  the oldest first, and the fan, the ring and any edge mark are untouched.
- [ ] **AC-66** (rule 48, formula 8, Logic) **GIVEN** the three slowed
  moments' figures **WHEN** the cost is worked out **THEN** the world
  loses 0.30, 0.195 and 0.05 s, and the largest slowed share is 9%.
- [ ] **AC-67** (rule 48, Integration) **GIVEN** a Dangerous creature dies,
  a second dies 1 s after the first moment ends, and a hero falls 1 s
  after that **WHEN** the requests to Game flow are listed **THEN** there
  are two: 0.35 for 0.30 s and 0.25 for 0.40 s; every sound in them other
  than a running wind-up sound played at its own speed and pitch; and with
  `slowed_moments` Off there are none.
- [ ] **AC-68** (rule 48, Integration) **GIVEN** a telling blow on an open
  creature, one on a guarded creature, and a solid one on an open creature
  **WHEN** each lands with the system Free **THEN** only the first asks
  for 0.50 for 0.10 s.
- [ ] **AC-69** (rule 49, formula 9, Logic) **GIVEN** bright effects
  beginning at 0, 0.2, 0.5, 0.8 and 1.05 s; a burst of 2.5 m at 16, 7, 6
  and 5 m, each begun more than 1.0 s after any other bright effect so that
  it is judged with `bright_frames` 0, at `view_fov` 60° on a 16:9
  picture, cover worked by formula 9;
  and the option Dimmed **WHEN** each is judged **THEN** the first three
  are full, the fourth dim, the fifth full; the bursts' cover is 0.032,
  0.169, 0.230 and 0.331, so they are full, full, full and dim; and with
  Dimmed all are dim. A burst that begins with its light counts as one
  beginning, not two (ruling R78). **GIVEN** a telling blow dealt by a
  burst that is drawn dim **THEN** its pieces and its soft card are drawn
  as beside a full burst, and neither `bright_frames` nor the burst's
  `cover` counts them (ruling R100).
- [ ] **AC-70** (rule 49, Visual) **GIVEN** a burst of fire at full and in
  its dim form, and sparks the same **WHEN** pictures are taken **THEN**
  the dim form has the same shape and size and is no brighter than the
  scene round it, taken as that scene is without the effect's own light;
  and no frame of a recorded fight is a flash of the whole
  picture.
- [ ] **AC-71** (rule 50, UI) **GIVEN** a new game **WHEN** the options
  screen is opened **THEN** the four options are there under their own
  heading, each with its line, set to Off, On, On and Full.
- [ ] **AC-72** (rule 51, Integration) **GIVEN** an arc, a thrown piece and
  an edge mark alive **WHEN** the world is slowed to half; then a panel
  opens; then the area changes **THEN** the arc lasts 0.3 s of the wall
  clock and the mark 0.6 s; under the panel the arc and the piece stand
  still and are drawn, and the mark is gone; after the change nothing is
  left and every sound of this system has been stopped.
- [ ] **AC-73** (rule 52, UI) **GIVEN** a fight in which a telling blow
  made a Mossback reel, a Needlejaw's bite glanced off Tobin, and a daze
  was refused by a Fordbeast **WHEN** the account is opened from the
  system menu **THEN** it is reached in two steps, the newest line is
  first, each line names who, with what, whom, how cleanly and what came
  of it, the refusal gives its reason, and no line carries a figure while
  `harm_numbers` is Off.
- [ ] **AC-74** (rule 53, Integration) **GIVEN** a release build **WHEN**
  every developer's overlay is asked for **THEN** none is drawn.
- [ ] **AC-75** (rule 54, Integration) **GIVEN** a save made while pieces
  fly and an edge mark stands **WHEN** it is loaded **THEN** none of them
  is there, and the four options are as the player left them.
- [ ] **AC-76** (Tuning Knobs, Logic) **GIVEN** the data file **WHEN**
  "What must hold between them" is checked **THEN** every line holds, and
  a file in which `trace_time` is 0.2 s or `edge_run_top` is 120 is
  refused.
- [ ] **AC-77** (rules 11 and 48, Integration) **GIVEN** a Mossback's
  `plod_smash` (tell 1.2 s) and Corm's `hew` (1.1 s) both begun at world
  time 0, and Aldith, with no act in hand, falling at world time 0.7 s,
  with `slowed_moments` On **WHEN** the sounds are played through
  **THEN** the world runs at 0.25 for 0.40 s of the interface clock; both
  wind-up sounds play at 0.25 of their speed in that time and at full
  speed after it; each crest's peak falls in the frame its release is
  announced; and `hero.fall` and the fall line play at their own speed.
- [ ] **AC-78** (rules 2 and 48, Integration) **GIVEN** one fight played
  from the same inputs twice, each input keyed to the world clock, with
  `slowed_moments` On, the second time with this system's pictures and
  sounds switched off but its requests to slow still made **WHEN** Hits'
  record of every blow is compared **THEN** the two records are the same,
  blow for blow, at the same world times.
- [ ] **AC-79** (rule 15, formula 2, Logic) **GIVEN** `shot_join` 3.0 m,
  `shot_drop` 0.25 m and an arrow loosed by the hero in slot 1 of four
  **WHEN** the shot has flown 0, 1.5, 3.0 and 10 m **THEN** the arrow is
  drawn 0.45 m left of and 0.25 m below the true position; 0.225 m left and
  0.125 m below; on the true position; and on the true position. **GIVEN**
  an arrow spent against a wall 1.2 m away **WHEN** its last frame is drawn
  **THEN** it is drawn at the true point where it struck.
- [ ] **AC-80** (rules 31, 36 and 46, Integration) **GIVEN** the combat room
  with one hero standing **WHEN** a blow puts that hero Down and Game
  flow's stand-in Defeat (its rule 11b) begins in the next frame **THEN**
  that hero's `voice.<set>.fall` line is heard in full, from start to end,
  while the world clock is stopped, and is not held. Evidence: the logged
  place of the line each frame.
- [ ] **AC-81** (rule 46, Logic) **GIVEN** the sound definitions of this
  document **WHEN** they are read **THEN** `follows_world_speed` is yes on
  every `act.<look>.windup`, on `act.crest`, on every `<kind>.<act>.windup`
  and on `tell.crest`, and no on every other name; and every
  `voice.<set>.hurt`, `voice.<set>.fall` and `voice.<set>.rise` states the
  interface clock. **GIVEN** a menu open over a stopped world **WHEN** a
  hero is raised from it **THEN** `hero.rise` and the rise line are both
  asked for and neither is refused.
- [ ] **AC-82** (rule 47 and Input Responsiveness, Logic, counted on any
  machine) **GIVEN** a recorded fight of 600 frames in which a sweep lands
  on four creatures in each of ten frames, with bursts and shots between
  **WHEN** the record is read frame by frame **THEN** thrown pieces alive
  never pass `fx_piece_max`, 96, hit effects never pass `hit_fx_max`, 12;
  the release sound and the first card of its arc are asked for in the
  frame Hero actions announces the release; the hit effect and the hit
  sound are asked for in the frame of "strike resolved"; and the edge mark
  is whole in the frame of the blow on a hero.
- [ ] **AC-83** (rule 47 and Input Responsiveness, Integration,
  performance, ADVISORY until the reference machine is named in the
  Milestone 1 architecture record (performance budget), ruling R14)
  **GIVEN** the scene of AC-82 **THEN** this system's drawing averages no
  more than `fx_frame_ms`, 1.0 ms, a frame, and the time from a press of
  `attack` to the onset of the wind-up sound leaving the game is no more
  than 50 ms, on the reference machine.
- [ ] **AC-84** (rule 38, Integration) **GIVEN** a Mossback pushed off a
  ledge, which lands and is struck with the reason `fall` for harm that
  takes it into Hurt, and `harm_numbers` On **WHEN** "strike resolved" is
  announced **THEN** no `party.land_hard`, no view kick, no vibration, no
  cry, no edge mark, no hit effect or hit sound and no chip is asked for,
  and `plodder.hurt` is asked for once, at the creature. **GIVEN** the same
  fall on Corm **THEN** `party.land_hard` is asked for and the view tips
  forward 1.5°.
- [ ] **AC-85** (rule 46, Integration) **GIVEN** Aldith's and Corm's
  wind-ups whose crests are asked for in one frame **WHEN** the requests
  reach Sound **THEN** both `act.crest` requests play, one at each slot,
  and neither is dropped by a gap. **GIVEN** the last two Standing heroes
  falling 0.3 s apart **THEN** `hero.fall` is asked for and plays for each.
  **GIVEN** the sound data **THEN** `act.<look>.windup`, `act.crest`,
  `act.break`, `hero.stagger`, `hero.band_hurt`, `hero.band_grave`,
  `hero.rise`, `hero.heal`, `hero.fall`, `act.<look>.release`,
  `act.whiff.light`, `act.whiff.heavy`, `act.fizzle` and `hero.attr_raised`
  each state `min_gap` 0 and have a `max_instances` of at least 4.
- [ ] **AC-86** (rule 10a, Integration; ruling R100) **GIVEN** `kindle`
  released so that its burst goes off at 7 m, judged full by formula 9,
  with `bright_effects` Full and a place free **WHEN** the lights drawn
  are listed each frame **THEN** one light is drawn for the burst,
  however many creatures it strikes, with the look's colour and reach; it
  stands on the line from the burst's centre toward the eye, at the
  rendering record's `light_stand_off` from the centre (0.45 m to start;
  `docs/architecture/adr-0002-rendering-path.md`), or at half the way to
  the eye where that is less, or short of a body, wall or floor the line
  meets sooner, and inside none of them; its
  strength is the look's from the frame the burst begins
  (`light_start_share` 1.0) for as long as the burst lasts, and it casts
  no shadow; when the burst ends the light's strength falls to 0 over
  `light_fade`, 0.3 s, and is then gone; an arrow in flight has no light.
- [ ] **AC-87** (rule 10a, formula 9a, Integration) **GIVEN**
  `fx_lights_max` lights drawn at their peaks and one more asked for,
  nearer the eye than the farthest of them **WHEN** the frames that follow
  are drawn **THEN** in no frame do more than `fx_lights_max` lights have
  a strength above 0; the farthest goes out over its `light_fade` and is
  never removed at full strength in one frame; the newcomer's strength is
  0 until the frame after the farthest is out, and then rises over
  `light_rise`; and the light the party carries, if there is one, is
  drawn and not counted. (That last clause cannot be tested until a
  stand-in for the party's light exists: 11 Spells and schools owns it and
  has not written it.)
- [ ] **AC-88** (rule 10a, Visual, ADVISORY, by eye) **GIVEN** the combat
  room with `fx_lights_max` set to 0 **WHEN** a fight is played through
  and every tell, hit and condition of rules 11 to 45 is met at least once
  **THEN** each is still told, by its picture and its sound, as with the
  lights on. Evidence: a retained picture of a burst with and without its
  light.
- [ ] **AC-89** (rules 10a and 49, formula 9a, Logic; rulings R78 and
  R100) **GIVEN** a `kindle` burst drawn at full, `light_strength` 1.0,
  `light_start_share` 1.0, `light_rise` 0.1 s, `light_fade` 0.3 s, at 60
  frames a second, with a place free **WHEN** the light's strength is
  listed each frame **THEN** it is 1.0 in the frame the burst begins and
  for as long as the burst lasts; after the burst ends it is 0.5 after
  0.15 s and gone at 0.3 s. **GIVEN** the same burst with
  `light_start_share` 0.5 **THEN** its light is 0.5 in the frame the burst
  begins and 1.0 from 0.05 s; with `light_start_share` 0 it is 0 in that
  frame, 0.5 after 0.05 s and 1.0 from 0.1 s, and rises by no more than a
  sixth of its peak in any frame. **GIVEN** the first burst drawn dim from
  its first frame (the fourth beginning in a second; or at 5 m; or under
  the option Dimmed) **THEN** its light is 0 in the frame the burst
  begins, rises by no more than a sixth of its peak in any frame, is 0.3
  from 0.1 s and reaches no more. With `light_dim_share` 0 no light is
  drawn for a dim burst. **GIVEN** the light the party carries, if there
  is one,
  and the option Dimmed **THEN** that light is drawn as under Full. (This
  clause cannot be tested until a stand-in for the party's light exists,
  as in AC-87.) **GIVEN** the first burst at 10 frames a second **THEN**
  its light is 1.0 in its first frame; with `light_start_share` 0 it is
  0, 0.5 and 1.0 in its first three frames. **GIVEN** the option switched
  from Full to Dimmed while that burst lasts **THEN** its light keeps its
  peak of 1.0, and a burst that begins after the switch reaches 0.3.
- [ ] **AC-90** (rule 23, Logic; ruling R72) **GIVEN** two strikes in one
  frame on one creature, the first of which fells it **WHEN** Hits
  announces the second with that creature in its list at harm taken 0 and
  no quality **THEN** nothing is made for that receiver: no flinch, no
  piece, no puff and no sound, and `hit.immune` is not asked for.
- [ ] **AC-91** (rule 49, formulas 9 and 9a, Logic; rulings R79 and R100) **GIVEN** a creature
  whose tell begins at 0 s and ends at 1.0 s, and a burst of fire judged
  full by formula 9 whose card lies between the eye and part of that
  creature from 0.4 s to 1.4 s **WHEN** each frame is drawn **THEN** the
  burst is at full from its start to 0.4 s, in its dim form in every frame
  from 0.4 s while the tell lasts, and at full again from 1.0 s; its
  light's `light_want` is `light_dim_share` × `light_strength` in the dim
  frames and `light_strength` before and after, and the return to full
  adds nothing to rule 49's count of beginnings; a bright effect that does
  not lie over the creature stays full throughout. With `light_strength`
  1.0, `light_dim_share` 0.3 and `light_fade` 0.3 s, the light's strength
  is 1.0 at 0.4 s and 0.3 from 0.61 s (it falls 0.7 at 1.0 / 0.3 a second);
  with `light_dim_share` 0 it is out by 0.7 s and holds no place after.
  **GIVEN** the same burst beginning at 0.5 s with its card over that
  creature from its first frame **THEN** its light is 0 in the frame it
  begins and 0.3 from 0.1 s after (formula 9a; ruling R100). **GIVEN**
  the tell's end at 1.0 s **THEN** the light rises by no more than a
  sixth of its peak in any frame at 60 frames a second and is 1.0 again
  within six frames.
- [ ] **AC-92** (rule 10a, Integration; ruling R100; proposed, waiting for
  the owner's eye) **GIVEN** the light the party carries, lit, and the
  party walking from ground whose baked sun share is 0 to ground whose
  baked sun share is 1 and back, and then set down from ground of share 1
  onto ground of share 0 (a `stuck` return) **WHEN** that light's strength is listed
  each frame **THEN** it is its whole strength in full shade, 0 in full
  sun and its strength times one less the party's sun share between;
  while the party walks, at 60 frames a second it changes by no more than
  0.05 of its whole strength between two frames (an ease of
  `carried_light_ease`, 0.35 s, covers 0.047 of the gap in a frame); when
  the party is set down on ground of
  another share it takes that share whole in that frame;
  nothing lights it or puts it out but the player; and a `kindle` burst's
  light in the same frames is as AC-86 and AC-89 give it. (This cannot be
  tested until a stand-in for the party's light exists, as in AC-87. 4
  Period rendering takes the criterion over when it is written.)

**What the `qa-lead` lens found.** Eighty of the criteria can be
automated, because this system only answers announcements: a test plays
one in and reads what was asked for. That needs four things to be caught
in tests: requests to Sound, to Game flow and to Input, and the list of
what is to be drawn. One of the eighty, AC-92, and one clause each of
AC-87 and AC-89 wait for a stand-in for the party's light. The thirteen
Visual and UI criteria need retained pictures. What no criterion here can show is whether a release can be
timed by ear; that is the Feel Acceptance Criteria, with people, in the
combat room.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first nine are the owner's: each is a decision taken here
without asking, as the owner's standing instruction allows.

| Question | Owner | Deadline | Resolution |
|---|---|---|---|
| The party has no hands, weapon, body or shadow in the picture (rule 5). Is that right, or should a weapon swing at the foot of the view? | The owner | Before the combat room is built | Open. Decided here as none |
| No blood: a struck creature throws off scales, rags, moss or mud (rule 24). Is that the game's tone? | The owner, with the art director | Before the first creature's pieces are made | Open. Decided here as none |
| The view kicks when the party is struck, on at the start (rule 32). Wanted? | The owner | The combat room | Open. The room's testers may turn the starting value Off (Feel Acceptance Criteria) |
| The world slows for a hero's fall, a kill that mattered and a telling blow on an open creature (rule 48). Wanted, and all three? | The owner | The combat room | Open |
| Figures for harm are an option, off at the start (rule 28). The party games this one looks back to showed none on the creature. Keep the option at all? | The owner | Before the options screen is designed | Open |
| The mark for a blow's side is iron, on the left or right edge, with no red and no wash (rule 29). No picture of it exists | The owner | Before `/ux-design` for the HUD: a picture with the HUD's own | Open |
| A creature's conditions show on its body and on the read tag, not as marks above it (rules 6 and 42). This changes what Conditions asked for | The owner | Before the first condition is built | Open. Decided here; Conditions' row is marked |
| The Grave cue sounds once on entering Grave and never again for a blow (rule 35) | The owner, with the audio director | The combat room | Open. Decided here |
| Heroes cry out when hurt, at most two to a blow (rule 31). Do the heroes have voices at all, and how much do they say? | The owner | Before voice sets are cast | Open |
| With the sound off, or for a player who cannot hear, a hero's wind-up is read on the plate alone (rules 4 and 5). Player Fantasy says the fight must not live in the plates. Is the plate enough, or does a hero's wind-up need a sign out in the world? | `ux-designer`, with 42 Accessibility options | The combat room, played once with the sound off | Open |
| No arc, piece, card, ring or edge mark of this document has been drawn or built. Do thrown pieces and soft-edged cards (ruling R79) look like a 1999 showpiece, or like too little? | `art-director` | The combat room's first creature; sooner in a look-test pass if one is made | Open |
| About 150 recordings for four heroes and four kinds (Visual/Audio Requirements). Is that the right size for the first build, and which can be shared or left for later? | `audio-director`, `producer` | Before `/team-audio` plans the first recordings | Open |
| Can a wind-up's body be made to be cut at any length and still sound like one rising gesture (rule 11)? | `sound-designer` | Before any wind-up is recorded | Open. If not, each act gets its own recording at its own length |
| The plate's cues are put in the Interface group, which has 4 voices; one frame can want 6 (Interactions). Raise `interface_voices`, or move the cues to Effects? | `audio-director` | Before the sound data is written | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the cues stay in Interface (they lower others by importance, Sound's rule 19) and Sound is asked to raise `interface_voices` to 6. Answered 2026-12-12: Sound raised `interface_voices` from 4 to 6 at this document's request (its Tuning Knobs and Open Questions) |
| Is one crest for all heroes and one for all creatures enough, or do the two blur in a crowd? | `sound-designer` | The combat room | Open |
| Does hearing the open part make every fight too easy to read (rule 39)? | `game-designer` | The combat room | Open |
| Is `open_slow`, 0.10 s, felt at all? If not it should go | `game-designer` | The combat room | Open |
| Should an edge mark follow its source round the edge while it stands, or stay where the blow came from (Edge Cases)? | `ux-designer` | The combat room | Open. Decided here as staying |
| For up to 0.18 s the picture's middle is off the true aim by a kick's angle (rule 32). Is it noticed? | `ux-designer` | The combat room | Open |
| Does the pale puff read as "nothing happened" and not as dust (rule 23)? | `art-director` | When the pieces are made | Open |
| The art bible has no line on blood, on the two edges a card may have, or on the edge mark as a kit piece | `art-director` | The next amendment of the art bible | Open |
| Can a limp be a held offset on a low-poly figure in few key poses (rule 42)? The roster asks the same of its hurt states | `technical-artist` | Before the first kind is rigged | Open |
| Are 96 pieces, and 1.0 ms in a frame, right for the machine the game is tuned for (rule 47)? | `technical-artist`, `technical-director` | The architecture pass | Open. Both are proposals |
| Hard edge or dithered edge for cards, and does either cost more in Period rendering's picture? | Coordinating agent | — | Decided 2026-12-12 at the phase gate (ruling R79); it stands until the owner overrules it: neither. Cards have soft edges that blend into the picture (see-through for dust, spray and smoke, added light for fire, sparks and magic), period-sized pictures read with filtering, full strength in their first frame and a fade-out over `fx_fade_out`, 0.12 s. A bright card over a creature in its tell is drawn dim (rule 49). What the blending costs is 4 Period rendering's to measure (rule 7; AC-08, AC-91) |
| Which things throw a shadow (rule 7)? | Coordinating agent | — | Decided 2026-12-12 at the phase gate (ruling R80); it stands until the owner overrules it: a thing whose smallest width is under `shadow_min`, 0.15 m, throws none, so an arrow in flight has none; no blob is drawn under a shot (AC-09, AC-09a) |
| Where exactly is the account read, and what else is on that page (rule 52)? | 32 Hero menus | When it is designed | Open. Until then, a plain panel off the system menu |
| Captions and marks for sounds: this system gives a caption key for 34 sounds and a visible equal for each. What is shown, and where? | 42 Accessibility options | When it is designed | Open |
| What does each spell's ring and burst look like, beyond fire (rule 16)? | 11 Spells and schools | When it is designed | Open |
| Does a wind-up sound keep pace with a slowed world (rules 11, 48)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Yes: a running wind-up sound, a hero's or a creature's, plays at the world's speed during the moment so its crest lands on the release; every other sound keeps its speed |
| Does rule 8's list order the ear (rule 8)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: No: it orders the drawing budget; the ear goes by rule 46's importance alone |
| How are sound definitions counted (rule 46)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: One per name, patterns expanded over the first room; a sound for creature and hero is two names, `cond.<name>` and `cond.<name>.hero`: 142 definitions, 34 Tell or above |
| How wide is a creature's fan (rule 40)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Twice the act's half-angle; `fan_cards` spaced evenly with one at each end; the stamp's ring uses `ring_pieces` cards |
| How is a bright effect's cover measured (formula 9)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: A disc of the effect's largest radius at its middle's distance, over the picture's area at that distance; a `kindle` burst at 6 m is now full, and the line falls at about 5.75 m |
| What drives the poison drip (rules 42, 44)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Its own timer only, every `cond_fx_period` from the laying; a tick adds no drop |
| How many hit sounds does a frame make (rules 26, 30)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: One hit sound per frame, of the cleanest hit; one blow sound per strike on the party, of its cleanest quality |
| Does a hard landing draw cries (rules 31, 38)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Yes: it counts as a solid strike on each hero it hurt |
| Do slowed moments break rule 2? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: They are its one exception: they move events on the wall clock only; AC-02 runs with them Off and AC-78 covers them On |
| Which side for a blow near straight ahead or behind (formula 3)? | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: The struck heroes' sides when the bearing is within `ahead_dead` of straight ahead or straight behind, both ends included |
| How does a crest lowered in pitch keep its peak on the release (rule 11, formula 1; raised by Sound's rule 1a)? | Agent team | — | Decided 2026-12-12 when the cross-document changes were applied, by the agent team; the owner may overrule: It begins `crest_lead / pitch` before the release, and the two crests carry no pitch spread |
| Which sounds keep pace with a slowed world, and by what field (rule 46)? | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R25); it stands until the owner overrules it: `follows_world_speed` (Sound's rule 2) is yes on `act.<look>.windup`, `act.crest`, `<kind>.<act>.windup` and `tell.crest`, and no elsewhere |
| What does a hollow edge mark mean (rule 29)? | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R27); it stands until the owner overrules it: taken on the shield, or turned by armour; "and cost no health" is dropped, since outside immunity a landed blow always costs at least 1 (Hits, rule 19) |
| On which clock are the heroes' voice lines (rules 31, 36, 37, 46)? | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R29); it stands until the owner overrules it: the `voice.<set>.*` definitions state the interface clock, so the last hero's fall line is heard in full as Defeat begins and a rise line asked for under a menu is lawful |
| How does the drawn arrow meet the true path (rule 15, formula 2)? | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R33); it stands until the owner overrules it: it leaves from the hero's side and is blended in a straight line onto the true path over the first `shot_join`, 3.0 m, of flight; a shot that ends sooner is drawn at its true end in its last frame |
| Does a spent shot play the whiff cue (rule 17)? | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R34); it stands until the owner overrules it: no; the whiff cue is for a reach or a burst that met nothing, and a spent shot plays only `shot.spent.*`. Narrowed by ruling R65 (below): a burst that meets nothing plays no whiff cue |
| What follows the last hero's fall in the combat room (rule 36)? | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R36); it stands until the owner overrules it: Game flow's stand-in Defeat (its rule 11b), until 15 Rest shrines, defeat and return adds its own |
| Smaller points (rules 29, 30, 32, 46, 48; formula 8) | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: `edge_max` counts both sides; a shielded blow from behind still adds `party.blow.behind`; the kick yaws for a flank blow and pitches near ahead or behind; per-hero limits are kept by this system before it asks; a villain's death is not a slowed case; falls are outside the slowed-share bound |
| Which whiff sound does each look make, and when is `burst.fire` asked for (rules 9, 16, 17)? | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R65); it stands until the owner overrules it: rule 9's table names each look's whiff: `act.whiff.light` for `swing_light` and `staff`, `act.whiff.heavy` for `swing_heavy` and `swing_wide`, none for `bow`, `cast` and `ward`. A burst asks for `burst.fire` at its release whether or not it meets anything, and a burst that meets nothing adds no second sound. Ruling R34 stands for the rest: a spent shot plays only `shot.spent.*` (AC-26) |
| Which harm plays the hard landing (rule 38)? | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R48); it stands until the owner overrules it: a strike with the reason `fall` only; a return to safe ground is a strike with the reason `return`, plays no landing and keeps no sound of its own (AC-55) |
| Sound's defaults for a definition's limits (rule 46) | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R58); it stands until the owner overrules it: a row of rule 46 that leaves its limits blank has Sound's `default_max_instances`, 4, and `default_min_gap`, 0.05 s, and no spread. A definition takes `pitch` or `from` only where it says so (ruling R59); rule 46 marks those that do |
| What is a blow (rules 29 to 33)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R66); it stands until the owner overrules it: a blow is a hit of a reach, shot or burst strike (reason words `blow`, `shot`, `blast`) with harm above 0, as ruling R49 gives it. Rules 29 to 33 are for blows only; a direct strike gets none of them (`fall` has rule 38, `return` nothing of its own, `poison` the condition's tick). The edge case for a strike with no source no longer calls a fall or a condition a blow. What a trap's strike shows is decided in the traps' document |
| Does a replaced condition on a hero play the laying cue (Edge Cases)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R31 applied to the edge case); it stands until the owner overrules it: no; the laying cue plays on "laid" only (rules 42 and 45), and the HUD's message says "replaced" |
| What does a creature's fall show (rule 38)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R67); it stands until the owner overrules it: the hard landing, the forward tip and the cries of rule 38 are for a hero struck with the reason `fall` only. A creature's fall is harm with no blow: no landing, kick, shake, cry, hit effect, hit sound or chip; its hurt and death sounds by rule 39 (AC-84) |
| What limits a cue every hero is promised (rule 46)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R70); it stands until the owner overrules it: a gap in Sound counts by name, so every name this system limits per hero states `min_gap` 0 and keeps Sound's `max_instances` of 4; the limit per hero is this system's own. The 0.5 s on `hero.fall` is a limit for one hero, and a fall is never held back by a gap (AC-85) |
| Does "Try again" play rise cues (rules 36, 37)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R69); it stands until the owner overrules it: no; "Try again" builds the party anew and announces no "hero raised", so rule 37 needs no guard for it. A hero raised from Down plays the rise cue and line and no `hero.heal` for the health of that raise (AC-54) |
| Lights that move (rule 10a) | The owner | — | Ruled by the owner on 2026-12-12: "Torch spell / player light is needed. Spells and projectiles need to be able to cast dynamic light." And: "Perhaps spell light and torch light doesnt need to cast shadows if that's too computer heavy, but just cast light. You decide what's feasible and if it will look fitting". Carried here by ruling R77: a look may carry a light that follows its carrier, casts no shadow and is never the only sign of anything; at most `fx_lights_max`, 6, are drawn, the nearest first, and one that loses its place fades over its `light_fade`; looks of fire and magic carry one, arrows and stones none; the party's own light is 11 Spells and schools' and outside `fx_lights_max`; what the picture affords is 4 Period rendering's to settle (AC-86 to AC-88) |
| Lights and the rule on bright effects (rules 10a and 49) | Coordinating agent | — | Decided 2026-12-12 at the confirmation check of the second cross-document run (ruling R78); it stands until the owner overrules it. A look that carries a light is a bright effect, and carrier and light count as one beginning; beside a dim carrier (the fourth beginning in a second, over `bright_cover_max`, or the option Dimmed) the light reaches `light_dim_share`, 0.3, of its strength; a light rises over `light_rise`, 0.1 s, and never comes on in one frame; `light_strength` is a share of full sunlight on the same surface, 1.0 for `kindle`'s burst to start; the party's own light is steady and is not judged (formula 9a; AC-69, AC-86, AC-89). And rule 23: a creature that died earlier in the frame and is touched again gets nothing, which is not the immune row (ruling R72; AC-90). Amended 2026-12-13 by ruling R100 (below): the light of a burst drawn at full starts at `light_start_share` of its peak, 1.0 for the burst of fire, in the frame the burst begins; `light_rise` stays for the light of a burst drawn dim from its first frame, for a light that waited for a place, a light returning to full after a tell, a flying shot's light, the party's light and every light under the option Dimmed |
| How many effect lights may be drawn (rule 10a)? | Coordinating agent | — | Decided 2026-12-12 at the closing check (ruling R89); it stands until the owner overrules it: `fx_lights_max` keeps 6, and its safe range is 0 to 7, so that `fx_lights_max` + 1 (the light the party carries) is never more than eight. And ruling R83: a stagger inside the HUD's `knock_gap` begins no reel and no cleat; the cue still sounds (rule 34; AC-51) |
| Does the ring of an aimed burst carry a light while it is wound up (rule 10a)? | `art-director`, with 4 Period rendering | When 4 Period rendering is designed | Open. Until then it carries none |
| What the owner's look test settled (rules 10a, 23, 24 and 49; formulas 9 and 9a) | Coordinating agent; the owner for the carried light in sun | The look test's clip, for the carried light in sun | Decided 2026-12-13 after the look test `prototypes/owners-look-spike/` (ruling R100); it stands until the owner overrules it. With `light_rise` the look test measured no light in a hit's first frame, so the light of a burst drawn at full now starts at `light_start_share`, 1.0 for the burst of fire, and `light_rise` governs every other coming on, a dim burst's included (this amends ruling R78; the stricter form was taken after the independent check of 2026-12-13). One carrier has one light, standing clear of what it lights; how far toward the eye is the rendering record's figure, `light_stand_off`. A soft card lives `soft_card_life`, 0.3 s, and `scale` gains the `rag` card, a puff of dry dust, for a telling blow only. The pieces of rule 23 other than a turned blow's sparks, the soft cards and the pale puff are never bright, have no dim form and are thrown at every distance; a soft card is see-through (`soft_card_cover`, 0.5), counts as one piece of its blow and is the last thing the budget cuts. Refused: a full first frame in the dim form, since it would be a flash that `flash_max` does not count. Proposed, waiting for the owner's eye: while the party's light is lit, its strength is multiplied by one less the party's sun share, and the game never switches it (AC-08, AC-31, AC-36, AC-69, AC-86, AC-89, AC-91, AC-92) |
