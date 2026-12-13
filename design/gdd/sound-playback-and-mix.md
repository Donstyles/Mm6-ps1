# Sound Playback and Mix

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-08
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands; Pillar 2: Danger Is the Only Gate; Pillar 5: A 1999 Showpiece
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-08. Concern (3) was corrected in Player Fantasy; concern (1) was answered 2026-12-12 by 31's rule 31 and formula 5 (at most two cries for one strike, and a hero who falls always speaks; see Open Questions); concern (2) stays in Open Questions. The owner was not asked to choose (see Overview, "How the decisions in this document were made"). The check was run by the authoring agent against the pillars, as the design skill requires. Two independent design reviews have since read the whole document (both 2026-12-12; see its review log). Concerns: (1) Edge Cases, "the four heroes are hurt in the same frame": rules 16 and 17 let a hero's cry be dropped, with the numbers left to system 31. If they are set tightly, the ear stops saying who was hit in the moment the party is in most danger, which weakens Player Fantasy's "you know whose hand it was" and Pillar 4. (2) Detailed Design, rule 25: the period limits for a single sound apply Pillar 5 to sound without an audio direction document and without the owner having heard them. (3) Player Fantasy: the moment had a sound placed "behind and to the left"; formula 4 shows two speakers cannot tell front from back.

## Summary

Sound playback and mix plays every sound in the game, places it around the
player and keeps the whole balanced. For the player it means a warning is
always heard over ordinary noise, a sound comes from where its source is, each
of the four heroes sounds from their own side, and the world falls silent the
moment it is held and goes on exactly where it was. It exists so that one
system, not every system separately, decides what is heard when many things
happen at once, and so that nothing important is ever carried by sound alone.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Game flow`

## Overview

Sound playback and mix plays every sound in the game, places it around the
player and keeps the whole of it balanced. Other systems own which sounds
exist and when they happen; they ask for a sound by name, and this system
decides whether it is heard, from where, how loud, and what must be turned
down so that it can be. It also keeps sound in step with Game flow: when the
world stops, the world's sounds stop with it and go on from the same point
when it starts again.

The system owns seven things:

- **The sound list's shape**: what every sound definition must state, as data.
- **Groups and the player's volumes**: five groups of sound and five volume
  options.
- **Importance**: five levels that decide which sound is heard when too many
  are asked for, and which sounds are turned down for which.
- **Placement**: where a sound comes from, how it fades with distance, what a
  wall does to it and which room it sounds in.
- **The clock rule**: every sound plays on one of Game flow's three clocks and
  is held while that clock is stopped.
- **The floor for the ear**: nothing important is carried by sound alone, no
  warning loops, and the output never distorts.
- **Period limits for a single sound**, the sound's counterpart of the art
  bible's rule for a single object.

It does not own which sounds a creature, a hero or a menu makes (each system
owns its own list), what the music is or when it changes (37 Music and
signature sounds), how a hero's act or a creature's tell is shown and heard
as a designed moment (31 Combat presentation and feedback), a region's
weather and background sound (45 Region atmosphere and weather), the options
screen (35 Title and system menus) or where options are stored (28 Settings).

How the decisions in this document were made. The owner's instruction of
2026-12-08, verbatim: "Stop asking so many questions man. You have free reign.
You know what I want." No choice in this document was put to the owner as a
question. Each one is the authoring agent's, reasoned from the concept, the
pillars, the art bible and the design documents written by then, and each
stands until the owner overrules it. The choices most worth the owner's ear
are listed in Open Questions.

The game needs this system early for one reason. The systems index says of it:
"Tells are heard as well as seen." A fight with four separately timed heroes
and free movement asks a great deal of the eyes; the art bible says of combat
that it works only "if every state change also has a sound". The combat room
cannot be judged without it.

Alternative considered: let each system play its own sounds directly through
the engine. Rejected, because then nothing owns the whole: twenty hits in one
frame are twenty times as loud, a creature's tell is buried under footsteps,
and each system would need its own rule for a paused world. The same reasoning
gave Game flow one owner for pausing.

This document describes behaviour only. How the engine is made to do it is for
an architecture decision record.

## Player Fantasy

The player uses this system directly, with their ears, for the whole game.
The promise: **you hear it before you see it, and you know whose hand it
was**.

The moment: the party is crossing a wood with the view on the path ahead. A
low, drawn-out sound rises from the left, where nothing is in view. The player
has heard it before and knows what it means, so they step right before
turning. The blow
lands on empty ground. Then they press attack, and the swing sounds from the
left of the four plates, where the hero who is up has their place. They never
looked down.

Two pillars carry this:

- Pillar 2 says a dangerous monster "must read as too strong before it is
  fought". Reading starts with the ear: a threat that is out of view can only
  be heard.
- Pillar 4 says each hero's attack or spell is "a separate, committed,
  timeable act with a price if mistimed". Timing by ear is faster than timing
  by eye, and four acts need four places to sound from.

The fence around it: sound is never the only carrier. The art bible says
"Information carried by sound (a signature sound, a state-change cue) needs a
visible equivalent." A player with the sound off, or who cannot hear, must
lose atmosphere and nothing else.

What this asks of the design:

- A warning sound is always heard over ordinary sounds, without the player
  touching a volume option.
- A sound in the world comes from where its source is, and a hero's sound
  comes from that hero's place among the plates.
- The same event always makes the same recognisable sound, so the ear can
  learn it.
- A sound starts in the frame of its event. A tell that is late is a lie.
- When the world is held, it is silent; when it goes on, nothing was lost.
- Nothing nags. No warning repeats on a timer.

Alternatives considered. "Four hands, four places in your ears" as the lead:
kept as the second half of the promise, because it is this system's own
contribution to Pillar 4. "Every place has a sound you would know blind":
that is Pillar 5's "signature sound", and it belongs to 37 Music and
signature sounds; this document only guarantees such a sound its room in the
mix (rule 5).

`creative-director` lens applied by the authoring agent. The candidate
framings were not put to the owner; the owner may pick another.

## Detailed Design

### Core Rules

Words used here. A **sound** is one thing heard: a blow, a cry, a loop of
running water. A **definition** is the data that describes a kind of sound. A
**source** is the thing in the game a sound belongs to: a creature, a hero, a
torch, a screen. The **listener** is the point sounds are heard from.

**1. Sounds are asked for by name.** Every sound has a definition with a name,
such as `hero.fall` or `ui.confirm`. A system asks for a sound by that name
and, where it applies, its source. No system plays a recording directly. A
request for a name that has no definition plays nothing, is reported once for
that name, and does no other harm.

**1a. What a request may carry.** Besides the name, a request carries what
its placement needs (rule 10): a source or a position for a Placed sound, a
slot for a Slot sound. It may also carry two optional values. Whether a
request may use each is set by the definition, not by who asks: a
definition says whether it takes `pitch` and whether it takes `from`, and
the default is no (rule 2). A request that sets one on a definition that
does not take it is played without it, as if it had not been set, and this
is reported once for that name. A request does not say who is asking, and
no check is made of which system asks.

- **`pitch`**: a multiplier of playback speed, from 0.5 to 2.0; 1, the
  default, is as recorded. 0.5 is an octave down, 2.0 an octave up
  (semitones = 12 × log2(`pitch`)). The sound plays slower or faster, so it
  lasts its length divided by `pitch`; the asker allows for that. The
  random pitch spread of rule 15 is applied on top. A value outside the
  range is brought to its nearest end and reported.
- **`from`**: a single sound may start this many seconds into its take, 0 by
  default. A `from` at or past the take's end is refused and reported. A
  loop ignores it.

`pitch` is a change of playback speed, as a sampler of 1999 did; it is not
a model of movement and rule 25 allows it. It is separate from world speed;
where rule 8 slows a wind-up sound, the two multiply. A system that builds one sound from parts (31's wind-up of
onset, body and crest) asks for each part in turn as its own sound, uses
`from` to enter a part late, and cuts a part short by stopping it (States
and Transitions, "Its owner stops it"). One take may hold two parts: 31's
wind-up holds onset and body in one take, stopped when the crest begins; the
crest is its own name.

**2. What a definition states.** Every definition states these things, as
data:

- its **name**;
- its **group** (rule 3);
- its **importance** (rule 5);
- its **clock**, when it differs from the group's (rule 6);
- **`follows_world_speed`**, yes or no, and no unless the definition states
  yes: whether the sound keeps pace with a slowed world (rule 8);
- its **placement** (rule 10);
- whether it is a **single sound** or a **loop**;
- its **takes**: one or more recordings of the same sound (rule 15);
- its **level**, from -24 to +6 dB, which sets its place in the mix;
- its **pitch spread** and **level spread** (rule 15);
- its **distance profile**, when it is placed (rule 11);
- whether it **carries through walls** (rule 12);
- its **limits**: `max_instances` and `min_gap` (rule 16);
- whether it **takes `pitch`** and whether it **takes `from`** from a
  request (rule 1a), each no unless the definition states yes;
- its **visible equivalent**, required for importance Tell and above
  (rule 21);
- optionally a **caption key**, a text key that names the sound in words.

Some fields may be left out, and then have a default: a missing clock is
the group's, a missing `follows_world_speed` or "takes `pitch`" or "takes
`from`" is no, a missing caption key is none, a missing pitch spread or
level spread is none (0), a missing `max_instances` is
`default_max_instances`, 4, and a missing `min_gap` is `default_min_gap`,
0.05 s (rule 16, Tuning Knobs). A definition with any other missing field,
no takes, or a value outside its range is not added. Start-up reports its name and the fault, and a request for it is
treated as rule 1 treats an unknown name.

**3. Groups.** Every sound belongs to one of five groups.

| Group | What belongs in it | Clock unless stated | Room sound (rule 14) | Counted in the voice budget (rule 18) |
|---|---|---|---|---|
| Music | Music cues. What they are is system 37's. | Interface | Never | No. System 37 states its own need. |
| Ambience | The background sound of a place, and placed loops such as water, wind and fire | World | Placed loops only | Yes |
| Effects | Everything else that happens in the world: blows, spells, steps, mechanisms, and every sound a creature makes | World | Yes | Yes |
| Voices | The heroes' voice sets, and any line spoken by a person | World (the heroes' lines state Interface; below) | Yes | Yes |
| Interface | Cues of screens, the HUD and prompts | Interface | Never | No. It has `interface_voices` of its own. |

Until system 37 states its need, the Music group has `music_voices` (2) of
its own, outside rule 18's budget: a placeholder that ADR-0012 (Decision 8)
fixed as Sound's knob.

Every sound a creature makes is in Effects, including its cries. A player who
turns Voices down because the heroes' cries wear on them must not lose a
creature's warning with it.

The heroes' voice lines (the `voice.<set>.*` definitions, Combat presentation
and feedback's rule 46) state the interface clock in their definitions, as
rule 2 allows. Every other sound of the Voices group stays on the world clock.
So the last hero's fall line is heard through the start of Defeat, and a rise
line asked for while a menu is open is lawful.

**4. The player's volumes.** The player has five volume options: Master,
Music, Effects, Voices and Interface. The Effects option governs both the
Effects and the Ambience group. Each option has steps 0 to `volume_steps`.
Step 0 is silence; the other steps follow formula 1. Master applies on top of
the other four. A change is heard at once.

**5. Importance.** Every definition has one of five levels of importance. It
decides who is heard when too many sounds are asked for (rule 18), who is
turned down for whom (rule 19) and who needs a visible equivalent (rule 21).
The system that owns a sound chooses its level.

| Level | Name | What it is for | Examples |
|---|---|---|---|
| 5 | Critical | Something has happened to the party that the player must not miss | A hero falls. The controller is lost. |
| 4 | Signature | The sound of a place's or a villain's moment (Pillar 5) | A villain's entrance. A place's own sound on arrival. |
| 3 | Tell | A warning that an act aimed at the party is coming, or that a hero's state has changed | A creature's wind-up. A hero's health band becoming Grave. |
| 2 | Action | Acts and their results | A swing, a hit, a spell, a door |
| 1 | Detail | Texture | Steps, leaves, a torch |

**6. Every sound plays on a clock.** A sound plays on one of Game flow's three
clocks: world, stage or interface. While its clock is not running the sound
is **held**: it falls silent within `hold_fade` and keeps its place. When the
clock runs again the sound goes on from that place, rising over `hold_fade`.
Nothing is restarted and nothing is skipped. A sound's waits, gaps and repeats
are counted on its clock and in no other way. So on the world clock they
stretch with a slowed world (rule 8): a `min_gap` of 0.5 s at world speed 0.2
has passed after 0.5 s of world time, which is 2.5 s of real time. There are
three clocks and no fourth way of counting.

- A sound uses its group's clock unless its definition states another.
- A sound whose source is a performer of a staged mode plays on the stage
  clock for as long as that mode is on the stack. Staged entrances (39) names
  the performers.

So a menu over a fight holds every blow and cry in the same frame, while the
menu's own cues and the music go on. In a villain's entrance the villain is
heard and the rest of the world is not.

**7. Asking while the clock is stopped.** A request for a sound whose clock is
not running is refused and reported. It is not kept for later. A request can
only arrive this way if something in the world acted while the world was
stopped, and Game flow already calls that a fault. A screen that needs a cue
over a stopped world asks for an Interface sound. The heroes' voice lines
are not refused this way: their definitions state the interface clock (rule
3), so a line asked for while the world is stopped plays.

**8. Sound does not follow world speed.** When a system slows the world for a
moment (Game flow, rule 7), sounds keep their own speed and pitch, and a
sound already playing is not held, even at speed 0. New world sounds arrive
later only because the events that ask for them do.

One exception, so that a wind-up's crest still lands on its release: a
sound on the world clock whose definition states `follows_world_speed` yes
(rule 2) follows world speed. That field, and nothing else, is the test: not
the sound's importance and not its name. Combat presentation and feedback's
rule 46 sets it to yes on the four wind-up names, so it covers every sound
that belongs to a running wind-up: a creature's tell and its crest
(`<kind>.<act>.windup` and `tell.crest`, importance Tell) and a hero's
wind-up and crest (`act.<look>.windup` and `act.crest`, importance Action).
While the world is slowed such a sound plays at its speed times world speed,
lower in pitch with it; at speed 0 it stands still where it is, with no fade,
and goes on when the speed returns. Sounds on the interface or stage clock
are not touched, whatever the field says.

Alternative considered: slow and deepen world sounds with the world. Rejected
for now. The slowed moments that exist are Combat presentation and
feedback's three (its rule 48): 0.10 s, 0.30 s and 0.40 s, the longest a
hero's fall, all under `slow_max_duration` (1.0 s). For a moment that short
the blow's own sound is the emphasis, and bending every other sound with it
is heard as a fault rather than as weight: thuds, cries and steps that drop
in pitch for under half a second sound like a stall in playback. The wind-up
sounds are slowed because their crest must still land on the release. If a
longer slow moment is ever wanted, its owner plays a sound made for it.

**9. Music under a held world.** While the level in force is Stopped, the
Music group is lowered by `held_music_cut`, and it returns when the level
changes. The cut arrives within `duck_attack` and lifts over `duck_release`,
like the lowering of rule 19. This is how a held world is heard: the world is
silent and the music steps back. It applies in every Stopped mode,
Conversation, Rest, Crossing and Notice included. The cut does not apply in the modes listed as "no world": Boot,
Loading and Title. The list is data. Everything else about music is
system 37's.

**10. Placement.** A definition states one of four placements.

| Placement | Heard from | Used for |
|---|---|---|
| Flat | Nowhere. The same in both ears. | Interface cues, music, the background sound of a place |
| Party | The middle, close | A sound the party as one body makes: its steps, a pack opening |
| Slot | The side of the hero's plate, by slot 1 to 4 (formula 2) | A hero's voice, and the sound of that hero's own act |
| Placed | A point in the world, or a source that moves | Creatures, mechanisms, water, fire, anything with a place |

The listener is the view: its position and the way it faces. When the view
moves in a staged entrance, the listener moves with it.

Slot placement is this system's part in Pillar 4. The four plates sit together
at the bottom centre, slot 1 on the left. A hero's sounds lean to that hero's
side, so the ear learns which of the four acted or was hurt.

**11. Distance.** A placed sound is at full level within its profile's `near`
distance and fades to nothing at its `far` distance (formula 3). Profiles are
data; a definition names one.

| Profile | `near` | `far` | For |
|---|---|---|---|
| Small | 1 m | 12 m | A torch, a step, a latch |
| Medium | 2 m | 30 m | Blows, cries and most tells |
| Large | 4 m | 70 m | A loud tell, a gate, a waterfall |
| Far | 10 m | 250 m | A bell, a horn, thunder, a place's own sound |

At `far` and beyond, a single sound is not started and a loop **sleeps**: it
uses no voice and wakes when the listener comes within `far` again.

A profile whose `near` or `far` is outside its range (Tuning Knobs), or
whose `far` is less than `near` + 1 m, is not added. Start-up reports it, and
a definition that names it is not added (rule 2).

**12. Walls.** A placed sound is **blocked** when no straight line runs from
its source to the listener without meeting solid, fixed parts of the world. A
closed door is solid; creatures are not. A blocked sound is lowered by
`blocked_cut`, and it lowers nothing else (rule 19). The line is tried when
the sound starts and after that no more often than every `recheck_time`,
counted on the interface clock, with at most `wall_rays_max` (8) rechecks a
frame, so a recheck can come some frames late (ADR-0012 Decision 10); a
change takes
`blocked_fade`. A definition that carries through walls skips this rule.

**13. Direction.** A placed sound leans left or right by the angle between the
way the view faces and the direction to the source (formula 4). It never
leans fully to one ear. There is no change of pitch with movement and no wait
for distance.

**14. Room sound.** Every place names one room sound from a short list held
as data. The first list is Open air (none), Wood, Stone hall, Cave and Small
room. One room sound is in force at a time: that of the place the listener is
in. It colours every sound whose group takes room sound (rule 3). When the
listener crosses into a place with another room sound, the change takes
`room_change_time`.

What a room sound is: one shared echo, as one echo unit of 1999 gave. Each
sound whose group takes room sound feeds the echo at its own heard level
(formula 6), so a far, quiet or blocked sound echoes less and a volume
option lowers a sound and its echo alike. There is no amount set per sound.
A room sound is a record of three values, held as data:

| Value | Meaning | Range |
|---|---|---|
| `wet_db` | How loud the echo is against the sound that feeds it | −30 to −6 dB, or off |
| `decay_s` | How long the echo takes to die away by 60 dB | 0.2 to 4.0 s |
| `damping` | How fast the high part of the echo dies, from 0 (bright) to 1 (dull) | 0 to 1 |

| Room sound | `wet_db` | `decay_s` | `damping` |
|---|---|---|---|
| Open air | off (no echo) | — | — |
| Wood | −20 dB | 0.6 s | 0.7 |
| Stone hall | −12 dB | 2.0 s | 0.3 |
| Cave | −10 dB | 3.0 s | 0.5 |
| Small room | −16 dB | 0.4 s | 0.5 |

These are first settings; none has been heard. On a change of room all
three values move in a straight line to the new ones over
`room_change_time`; from or to Open air, `wet_db` moves from or to −60 dB,
and `decay_s` and `damping` take the other room's values at once, since the
echo is not heard at −60 dB.
While the level in force is Stopped, the echo falls silent within
`hold_fade` and what is still ringing in it is dropped, not kept; it comes
back as the sounds that feed it do. A Voices sound on the interface clock,
such as a hero's line, still plays while the level is Stopped, but it does
not feed the echo then: the echo stays silent until the level is no longer
Stopped.

**15. Takes and spread.** When a definition has more than one take, one is
chosen at random each time, never the same one twice running. Each sound is
also shifted in pitch by a random amount within its pitch spread, on top of
any `pitch` its request carries (rule 1a), and in level within its level
spread. This randomness never touches the game's rules, and
a test can fix it.

**16. Limits per sound.** A definition may state `max_instances`, the most
sounds of that name heard at once, and `min_gap`, the shortest time on its
clock between two starts. A definition that leaves either out has the
default: `default_max_instances`, 4, and `default_min_gap`, 0.05 s.

- A request inside `min_gap` is dropped. This is normal and is not reported.
- A gap counts by name, not by who asks or where the sound is placed. So a
  cue that each of several askers is promised (one for each hero, say)
  states `min_gap` 0, and its asker limits it. Combat presentation and
  feedback does so for the cues it limits per hero (its rule 46), and the
  HUD for its tick for who is up (its rule 38); ruling R70.
- A request that would exceed `max_instances` replaces the oldest sound of
  that name, which fades out over `steal_fade`.

So twenty hits in one frame are heard as one hit.

**17. One line per speaker.** A source has at most one sound in the Voices
group at a time. A new one of the same or higher importance replaces the one
playing, which fades out over `steal_fade`. A lower one is dropped.

**18. The voice budget.** At most `max_voices` sounds in the Ambience, Effects
and Voices groups are heard at once. Of those, `critical_reserve` can be used
only by Critical sounds. When a sound is asked for and its share is full, it
is compared with the weakest sound playing: the one of lowest importance,
then the quietest at that moment, then the oldest. Loudness here is formula
6 without its two `slider_gain` terms, so the player's volume options never
change which sound is kept.

- If the new sound is more important, or equally important and louder, the
  weakest is displaced and the new one starts.
- Otherwise the new sound is not started. A loop that is not started sleeps
  and is tried again every `recheck_time`. Every `recheck_time` in this
  document is counted on the interface clock.
- A Critical sound is never refused for lack of a voice. If none is free it
  displaces the weakest sound by the order above; among Critical sounds the
  oldest is the weakest, whatever their loudness.
- A displaced single sound fades out over `steal_fade` and Ends. A displaced
  loop fades out over `steal_fade`, then sleeps and is tried again every
  `recheck_time`.

Interface sounds have `interface_voices` of their own, by the same rule,
Critical sounds included. No reserve is kept among them: `critical_reserve`
is taken only from `max_voices`. In the first room the only Critical sound,
Combat presentation's `hero.fall`, is an Interface sound, so the reserve is
not used there and ordinary sounds in the three counted groups have 28
voices.

**19. Turning down for what matters.** Lowering follows a sound's
importance, not its group. Two lists say who lowers and who is lowered
(formula 5):

- **Who lowers**: every sound of importance Tell or above that is Playing,
  in any group, Interface and Music included, while its own loudness at the
  ear is at or above `duck_gain_floor` (0.05). That loudness is worked out
  before any lowering and before the player's sliders (formula 5). A held,
  sleeping, fading or blocked sound lowers nothing, and nor does one heard
  more faintly than the floor. The test is made every frame, so a sound
  that comes nearer starts to lower the rest when it crosses the floor
  (ruling R85).
- **Who is lowered**: every sound of importance Action or Detail in the
  Ambience, Effects and Voices groups, and every music cue of importance
  Action or Detail, cue by cue. A music cue is Detail unless system 37 gives
  it a higher importance.

The depth depends on the importance of the sound that asks for room. With
several, the deepest applies; depths are not added. The lowering arrives
within `duck_attack` and lifts over `duck_release`.

- Sounds of importance Tell or above are never lowered by this rule, so a
  Signature music cue is not lowered, and it lowers the rest as any
  Signature sound does.
- Interface sounds are never lowered. An Interface sound of Tell or above
  lowers others by its importance (so `hero.fall`, Critical, gives the room
  its 10 dB); being in the Interface group gives it no power to lower.

**20. No warning loops.** No warning repeats on a timer or plays as a loop. A
state that lasts is shown on screen (the art bible's "harmed is notched"). A
sound marks the moment a state changes, and may sound again when something
new happens to that hero.

This answers the half of a question that Heroes and party left to this
system: whether the cue for the Grave band repeats. It does not repeat on its
own. Whether it sounds again when that hero is struck is system 31's choice.
(It does not: 31's rule 35.)

**21. Nothing by sound alone.** Every definition of importance Tell or above
names its visible equivalent: the system that shows the same information on
screen. Without one, the definition is not added (rule 2).

Each time such a sound is asked for and passes rules 1, 7, 11 and 16, this
system announces it in the same frame: its name, its importance, its source,
and where it is heard from: for a Placed sound, its angle from the view
(formula 4); for a Slot sound, its slot, 1 to 4; for a Flat or Party sound,
"none". The
announcement is made whether or not the sound can be heard: with a volume at
0, with no sound device, or with the window in the background. A caption
made from the announcement is drawn in the frame after its sound starts
(ADR-0012).

**22. Nothing waits on a sound.** No rule, timer or change of mode depends on
whether a sound is heard, or on when it ends. A system that needs to wait
uses its clock. So the game plays the same with no sound device, and tests
run without one.

**23. Output.** The mix is made for two speakers. Two options belong here:

- `output_mode`: Stereo or Mono. In Mono both speakers carry the same signal
  and every lean of rules 10 and 13 is ignored.
- `mute_in_background`: on or off. When on, all output falls silent within
  `focus_fade` while the window does not have focus, and returns the same
  way. Sounds are not held by this; they go on unheard.

With no sound device the system accepts every request and plays nothing. If a
device appears, sound returns without a restart. What happens when a
device is plugged in or pulled out while the game plays is not measured
yet: an open question for the first build on real hardware (Open Questions),
not a rule.

**24. The output never distorts.** However many sounds are heard at once, the
output stays at or below `output_ceiling`. A limiter on the whole mix sees to
it.

**25. Period limits for a single sound.** Pillar 5 says: "For a single object,
a period technique beats a modern one. For scene scale, effects, dynamics and
usability, modern is fine". The art bible puts the fence at the object. One
sound is one object, so:

- A recording for a Party, Slot or Placed sound has one channel. Flat sounds
  may have two.
- No recording in the Ambience, Effects or Voices group is stored at more
  than `period_rate` samples a second. Music's format is system 37's.
- There is one room sound at a time, shared by every sound, as one machine of
  the time had one echo unit. It has three values (rule 14).
- A wall changes how loud a sound is and nothing else.
- Nothing models the speed of sound or the shift in pitch of a moving source.

Modern, and allowed: the number of sounds at once, turning down by
importance, the limiter and every option. This rule is provisional until the
concept's sound proof is heard (Open Questions).

**26. Sources that go away.** A loop stops when its source is removed or its
area is unloaded, fading over `unload_fade`. A single sound already playing
finishes where it was. On a change of place every world and stage sound,
loops included, ends at once: every change of place is behind Loading, which
has already held the world, so a fade would never be heard (ADR-0012
Decision 14). `unload_fade` serves a source removed in play. If the whole world is replaced (a load, a return to
the title), every world and stage sound stops at once, held ones included.
Nothing about sound is saved. After a load, loops start again because their
sources exist again.

**27. Timing.** A sound asked for in a frame starts with that frame. This
system adds no wait of its own. The time from that frame to the sound
leaving the machine has a target, 50 ms (Game Feel), that stays advisory
until it can be measured (AC-29a).

`game-designer`, `audio-director` and `sound-designer` lenses applied by the
authoring agent; no separate specialist was consulted. What each added:
*game-designer*, rules 5, 7, 20 and 22, so that sound serves the player's
decisions and never becomes a rule of its own. *audio-director*, rules 9, 14
and 25, the sound's share of the 1999 machine. *sound-designer*, rules 15 to
19, so that repeated and crowded sounds stay readable.

### States and Transitions

**One sound.** Each sound that is asked for is in exactly one of these states.

| State | Meaning | Uses a voice |
|---|---|---|
| Refused | Not played. The reason is recorded. | No |
| Playing | Heard, or lowered by rules 12 and 19 | Yes |
| Held | Its clock is stopped. Its place is kept. | Yes |
| Sleeping | A loop that is out of range, in a group at step 0 (or with Master at step 0), or without a voice | No |
| Fading out | Being stopped over a short fade | For the length of the fade. It is no longer counted in rule 18. |
| Ended | Finished or stopped | No |

| From | To | When |
|---|---|---|
| (asked) | Refused | The name is unknown (rule 1). Its clock is stopped (rule 7). A single sound is beyond `far` (rule 11) or in a group at step 0, or Master is at step 0. Its `from` is at or past its end (rule 1a). It is inside `min_gap` (rule 16). A higher line is being spoken (rule 17). It lost the comparison of rule 18. |
| (asked) | Sleeping | A loop is beyond `far`, its group or Master is at step 0, or it lost the comparison of rule 18 |
| (asked) | Playing | Everything else |
| Playing | Held | Its clock stops |
| Held | Playing | Its clock runs again |
| Held | Ended | The whole world is replaced (rule 26) |
| Playing | Sleeping | A loop: the listener passes `far`, or its group or Master goes to step 0 |
| Sleeping | Playing | A loop: the cause is gone and a voice is free, tried every `recheck_time`. It wakes over `wake_fade` from a random point. |
| Playing | Fading out | Its owner stops it. Its source is removed (a loop, rule 26). It is replaced under rules 16, 17 or 18. |
| Fading out | Ended | The fade is over, except for a loop displaced under rule 18. A fade once begun always finishes, on the interface clock, even if the sound's own clock stops. |
| Fading out | Sleeping | A loop displaced under rule 18: its fade is over. It is tried again every `recheck_time`. |
| Playing | Ended | A single sound reaches its end |
| Sleeping | Ended | Its owner stops it, or its source is removed |

A single sound never sleeps: one that cannot be heard now is not owed later.

**The output.**

| State | Meaning | Leaves when |
|---|---|---|
| Normal | The mix is heard | The window loses focus with `mute_in_background` on. The device is lost. |
| Background | Everything is silent. Sounds go on unheard. | The window has focus again |
| No device | Requests are accepted and nothing is heard | A device appears |

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns what |
|---|---|---|---|
| 6 Game flow | Every announcement, with the level in force. The three clocks. | Nothing | Game flow owns the level and the clocks. This system owns what sound does at each level (rules 6 to 9). World speed is read only for sounds on the world clock whose definition states `follows_world_speed` yes, the wind-up sounds of a creature or a hero (rule 8's exception). |
| 2 Party movement and camera | The view's position and facing, every frame. Requests for its footfalls, landings, slides and wading (its Visual/Audio Requirements). | Nothing | System 2 owns the view and the list of its own sounds. This system only listens from the view and mixes what is asked for. |
| 7 Heroes and party | A hero's slot, 1 to 4, and `party_size` | Nothing | Heroes and party owns slots. Its voice sets and cues are requests; they become definitions in system 31's list. |
| 31 Combat presentation and feedback | Its definitions and its requests, among them a creature's footsteps, asked for from the footfalls Figures shows (ADR-0014) | The reason when a request is refused. The announcement of rule 21. | System 31 owns which event makes which sound, at which importance. This system owns whether it is heard and what is lowered for it. |
| 30 HUD | Its definitions and requests for HUD cues | The announcement of rule 21, where the HUD is the named visible equivalent | The HUD owns what it shows. |
| 37 Music and signature sounds | Its cues, in the Music group, with a cue's importance when it is above Detail. Its signature sounds, at importance Signature. | The level of the Music group: the option, the cut of rule 9 and the lowering of rule 19, cue by cue | System 37 owns what plays, when, and every change from one cue to the next. This system owns how loud the group is. |
| 39 Staged entrances | The performers of an entrance, through its mode | Nothing | System 39 names performers. A performer's sounds use the stage clock (rule 6). |
| 45 Region atmosphere and weather | Its background sounds and weather loops, in the Ambience group | Nothing | System 45 owns which background plays where and how one gives way to the next. This system owns the group. |
| 3 World structure and area loading | The place the listener is in, with its room sound. Notice that an area is unloading. | Nothing | Provisional. Which document holds a place's room sound, 3 or 45, is open. |
| Every system that makes sound (5, 8, 12, 13, 14, 15, 17, 29, 32 to 35, 38 and others) | Its own list of definitions. Its requests, by name. | A yes or a refusal with its reason | Each system owns its list and when it asks. This is a rule on each document, not a new dependency in the index. |
| 28 Settings | The stored values of seven options, and each change | The seven options and their defaults: five volumes, `output_mode`, `mute_in_background` | Settings owns storage. This system owns what the options mean. |
| 35 Title and system menus, 29 Interface foundation | Changes to the options, as the player makes them | A sample sound for each volume (UI Requirements) | System 35 owns the options screen. Interface foundation owns how it is drawn. |
| 42 Accessibility options | Nothing yet | The announcement of rule 21 and each definition's caption key | System 42 owns any option that shows sounds on screen. |
| 26 World state and object identity, 27 Save and load | Notice that the world was replaced | Nothing | Nothing about sound is saved (rule 26). In the terms of system 26, all of it is lost on unload. |
| 1 Input and bindings | Nothing directly | Nothing | Its cues (capture, refusal, controller lost) are Interface sounds asked for by the screens that show them. |

## Formulas

The starting values are first settings. None has been heard in a running
game. Levels are in decibels (dB): 0 dB leaves a sound as it is, -6 dB is
about half the pressure, and -20 dB is a tenth. A **gain** is the same thing
as a multiplier: `gain = 10 ^ (dB / 20)`.

### 1. A volume option

The slider_gain formula is defined as:

`slider_gain = 0` when `step = 0`, otherwise
`slider_gain = 10 ^ (slider_range_db × (step / volume_steps − 1) / 20)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| step | int | 0–10 | data file | The player's setting for one of the five volume options. A value outside the range is brought to its nearest end. |
| volume_steps | int | 10 | constant | The number of steps above silence. |
| slider_range_db | float | 20–60 dB | data file | How far below full level step 1 would be if there were a step 0 on the same line. Starting value 40. |

**Output Range:** 0, or 0.0158 to 1 at the starting value.
**Example:** step 8 gives `40 × (0.8 − 1) = −8 dB`, a gain of 0.398.

Boundaries worked: step 0 is silence by definition, not by the curve. Step 10
is 0 dB, a gain of 1. Step 1 is −36 dB, a gain of 0.0158. With
`slider_range_db` at 20, step 1 is −18 dB (0.126); at 60 it is −54 dB
(0.0020).

Why 40: each step is then 4 dB, a change anyone hears and nobody finds
abrupt, and step 1 is very quiet without being silence.

### 2. A hero's place in the ears

The slot_pan formula is defined as:

`slot_pan = ((2 × slot − 1) / party_size − 1) × party_pan_width`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| slot | int | 1–4 | calculated | The hero's slot, from Heroes and party. Slot 1 is the leftmost plate. |
| party_size | int | 4 | constant | Owned by Heroes and party. |
| party_pan_width | float | 0–1 | data file | How far the outer heroes lean. Starting value 0.6. |

**Output Range:** −0.45 to 0.45 at the starting value; −0.75 to 0.75 at most.
−1 is the left speaker alone, 0 is both equally, +1 is the right alone.
**Example:** slots 1 to 4 give −0.45, −0.15, 0.15 and 0.45.

Boundaries worked: at width 0 all four heroes sound from the middle and the
rule's benefit is gone. At width 1 the outer heroes are at ±0.75 and the
inner at ±0.25, never fully in one ear. A slot outside 1 to 4 is refused
(Edge Cases).

Why 0.6: the plates sit together at the bottom centre, so the sound should
lean no further than the eye has to travel. The steps between neighbours
(0.3) must still be told apart; that is to be judged by ear.

### 3. Fading with distance

The distance_gain formula is defined as:

`distance_gain = (1 − t) ^ falloff_power`, where
`t = clamp((d − near) / (far − near), 0, 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| d | float | 0 m and up | calculated | Distance from the listener to the source. |
| near | float | 0.5–20 m | data file | Within this distance the sound is at full level. From the definition's profile. |
| far | float | `near` + 1 m to 400 m | data file | At this distance the sound is gone. From the definition's profile. |
| falloff_power | float | 1–3 | data file | The shape of the fade. Starting value 2. |

**Output Range:** 0 to 1.
**Example:** a Medium sound (`near` 2, `far` 30) at 9 m: `t = 7 / 28 = 0.25`,
`distance_gain = 0.75² = 0.5625`, about −5 dB. At 16 m it is 0.25, −12 dB.

Boundaries worked: at `d = 0` and anywhere inside `near`, `t` is 0 and the
gain is 1. At `far` and beyond it is 0 and rule 11 applies. A profile whose
`far` is less than `near` + 1 m would divide by nothing or by almost nothing,
so it is not added (rule 11). At `falloff_power` 1 the halfway point is 0.5
(−6 dB); at 3 it is 0.125 (−18 dB).

Why this shape: it reaches silence smoothly at a distance a designer can read
off a plan, with no audible step where the sound ends. A fade that follows
real physics never reaches silence and would need an arbitrary cut.

### 4. Leaning left and right

The pan formula is defined as:

`pan = clamp(sin(angle) × pan_width, −1, 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| angle | float | −180° to 180° | calculated | The angle, seen from above, from the way the view faces to the direction of the source. Positive is to the right. |
| pan_width | float | 0.3–1 | data file | The furthest a placed sound may lean. Starting value 0.8. |

**Output Range:** −0.8 to 0.8 at the starting value.
**Example:** a source 30° to the right gives `0.5 × 0.8 = 0.4`. A source
straight to the right gives 0.8.

Boundaries worked: a source straight ahead and one straight behind both give
0, because `sin` is 0 at 0° and at 180°. Two speakers cannot tell front from
back, so a tell from behind is heard but not located; rule 21's visible
equivalent has to carry the direction. A source at the listener's own
position, or straight above or below, has no angle; its pan is 0.

The engine's own placement of sounds in the world may be used in place of
this formula if it passes the acceptance criteria. An architecture decision
record settles that.

### 5. Turning down for what matters

The duck_db formula is defined as:

`duck_db = the lowest duck_depth[importance(s)]` among the sounds `s` that are
Playing, not blocked, of importance 3 or more, in any group, and with
`ear_gain(s) ≥ duck_gain_floor`; `0` when there is none, where
`ear_gain(s) = 10 ^ ((level_db + take_db + blocked_db) / 20) × distance_gain`.

It applies, cue by cue, to a sound of importance 1 or 2 in the Ambience,
Effects, Voices or Music group. For every other sound, and for every
Interface sound, `duck_db = 0` (rule 19).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| importance(s) | int | 1–5 | data file | The level of a sound, from its definition (rule 5). |
| duck_depth[3] | float | −9 to 0 dB | data file | The lowering a Tell asks for. Starting value −4. |
| duck_depth[4] | float | −15 to 0 dB | data file | The lowering a Signature sound asks for. Starting value −8. |
| duck_depth[5] | float | −18 to 0 dB | data file | The lowering a Critical sound asks for. Starting value −10. |
| ear_gain(s) | float | 0–2.82 | calculated | How loud `s` is at the ear before any lowering and before the player's sliders: formula 6 without `duck_db`, `held_music_db` and the two `slider_gain` terms. `distance_gain` (formula 3) is 1 for a sound with no place in the world. |
| duck_gain_floor | float | 0.02–0.2 | data file | The faintest a sound may be at the ear and still lower the rest. Starting value 0.05 (about −26 dB). Ruling R85. |

**Output Range:** −10 to 0 dB at the starting values; −18 to 0 dB at most.
**Example:** wind (Detail) is playing while a creature's wind-up (Tell) and a
hero's fall (Critical) are heard. The lowest of −4 and −10 is −10, so the
wind is lowered by 10 dB. The wind-up itself is a Tell and is not lowered.

The value moves towards its target at a steady rate: it gets there within
`duck_attack` going down and within `duck_release` coming back, on the
interface clock.

Boundaries worked: with no such sound the result is 0. With every depth at 0
rule 19 does nothing. Depths are not added, so ten tells at once lower the
rest by 4 dB, not 40. At the floor: a Tell of level 0 dB, take 0, on the
Medium profile (`near` 2, `far` 30), has `ear_gain` 0.0625 at 23 m
(`t = 21 / 28 = 0.75`, `0.25² = 0.0625`), at or above 0.05, so it lowers
the rest by 4 dB; at 25 m it has 0.032 (`t = 23 / 28`, `0.179² = 0.032`),
under the floor, so it lowers nothing. A sound exactly at 0.05 lowers. The
far Tell of the closing check, at 29 m, has 0.0013 and lowers nothing.
A sound defined so quiet that it is under the floor even at the listener's
feet can never lower the rest: level −24 dB with a take of −3 dB gives
0.045. That may be meant. So when definitions are loaded, a sound of
importance 3 or more whose `10 ^ ((level_db + its lowest take_db) / 20)` is
under `duck_gain_floor` is reported to the team, and is still loaded.
Since the cut arrives within `duck_attack` and lifts over `duck_release`, a
Tell that wavers across the floor does not make the mix flutter.

Why these depths: 4 dB is enough to lift a tell clear without the player
noticing the rest dip, since tells are frequent. A fall or a villain's
entrance is rare and should be felt, so the dip is deep enough to hear.

### 6. How loud one sound is

The voice_gain formula is defined as:

`voice_gain = 10 ^ ((level_db + take_db + duck_db + blocked_db + held_music_db) / 20) × distance_gain × slider_gain(group) × slider_gain(Master)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| level_db | float | −24 to +6 dB | data file | The definition's level. |
| take_db | float | −3 to +3 dB | calculated | A random amount within the definition's level spread, chosen when the sound starts. |
| duck_db | float | −18 to 0 dB | calculated | Formula 5. |
| blocked_db | float | `blocked_cut` or 0 | calculated | Rule 12. |
| held_music_db | float | `held_music_cut` or 0 | calculated | Rule 9. Music group only. |
| distance_gain | float | 0–1 | calculated | Formula 3. It is 1 for a sound that is not Placed. |
| slider_gain | float | 0–1 | calculated | Formula 1, once for the sound's group and once for Master. Ambience uses the Effects option. |

**Output Range:** 0 to 2.82 for one sound before the limiter of rule 24.
**Example:** a creature's wind-up with level −3 dB and a take of +0.5 dB,
9 m away on the Medium profile, nothing lowering it, Effects and Master at
step 10: `10 ^ (−2.5 / 20) = 0.750`, times 0.5625, gives 0.42, about −7.5 dB.
With Master at step 8 it is `0.42 × 0.398 = 0.17`.

Boundaries worked: with either option at step 0 the result is 0 and the sound
is refused or sleeps. With `distance_gain` 0 the same. With everything at its
highest (+6 and +3 dB, no cuts, full options) one sound has a gain of 2.82,
and many together would pass full level; the limiter is what holds the output
(rule 24). With every cut at its deepest the gain is under 0.001, which is
inaudible and harmless.

Rule 18 compares sounds by this value at the moment of asking, with both
`slider_gain` terms left out.

`systems-designer` lens applied by the authoring agent: each formula was
worked at its lowest and highest inputs and at 0. One input was found that
the system cannot use, a profile with `far` at or just above `near`; rule 11
refuses it. There is no loop in which a result feeds its own input.

## Edge Cases

**Asking**

- **If a name has no definition**: nothing plays; it is reported once for
  that name (rule 1).
- **If a Slot sound is asked for with a slot other than 1 to 4**: refused and
  reported. Heroes and party refuses such a slot too.
- **If a Placed sound is asked for with no source and no position**: refused
  and reported.
- **If a loop is asked for twice for the same source**: the second request is
  ignored. A source has one sound of a given loop.
- **If twenty requests for one name arrive in one frame**: the first plays.
  The rest are inside `min_gap` and are dropped, unreported (rule 16).
- **If the four heroes are hurt in the same frame and share a voice set**:
  each hero is a separate speaker, so rule 17 allows all four; the
  definition's `min_gap` and `max_instances` decide how many are heard.
  System 31 sets those numbers. A cry that is dropped is still seen on its
  plate.

**The clock rule**

- **If a sound is asked for in the same frame the world is asked to stop**:
  it starts. Game flow's change takes effect at the start of the next frame;
  the sound is held from then and goes on when the world does.
- **If a menu is opened and closed in two frames running**: every world sound
  dips and returns within `hold_fade` each way. No sound restarts.
- **If the world is held for an hour**: each held sound goes on from the same
  place. Music has gone on all the while.
- **If the world is replaced while sounds are held** (a load from the pause
  menu, a return to the title): the held sounds end unheard (rule 26).
- **If the pause menu opens over a staged entrance**: the stage clock stops,
  so the performers' sounds are held as well, and rule 9's cut applies.
- **If an entrance begins while a creature's tell is sounding**: the tell is
  on the world clock and is held. It goes on when the entrance ends.
- **If an entrance ends while a performer's sound is still playing**: the
  sound plays on. From then it is on the world clock.
- **If the world is slowed to speed 0 for a moment**: sounds already playing
  go on (rule 8), except sounds on the world clock whose definition states
  `follows_world_speed` yes (a creature's tell and crest, a hero's wind-up and
  crest), which stand still where they are until the speed returns. Nothing new is asked for by the world, because
  nothing in it moves.
- **If a definition on the interface or stage clock states
  `follows_world_speed` yes**: the field has no effect; the sound keeps its
  own speed (rule 8). It is not a fault.
- **If the last hero falls and Defeat begins while that hero's fall line is
  playing**: the line is on the interface clock (rule 3) and is heard in
  full while the world is stopped under Defeat.
- **If a sound is fading out when its clock stops**: the fade finishes. No
  sound is left half faded.

**Placement**

- **If a source is exactly at the listener's position**: full level, pan 0.
- **If a source is removed while its single sound is playing**: the sound
  finishes at the source's last position.
- **If a tell comes from a creature behind a wall**: it is lowered by
  `blocked_cut` and lowers nothing else. It is still announced (rule 21).
- **If a sound of importance 3 or more is defined under the floor**
  (formula 5): it is loaded and plays, it lowers nothing at any distance,
  and the load reports it to the team once.
- **If a tell is far off and heard only faintly**: it plays and is
  announced (rule 21), but while its loudness at the ear is under
  `duck_gain_floor` it lowers nothing (rule 19, formula 5; ruling R85). As
  it comes nearer and crosses the floor, the rest is lowered within
  `duck_attack`.
- **If a tell comes from beyond its `far` distance**: it is not started, is
  not announced and lowers nothing. Its owner should give it a longer
  profile if it matters at that distance.
- **If a tell comes from straight behind**: it is heard in the middle
  (formula 4). The named visible equivalent must show where it is.
- **If a loop's source moves out of range and back**: the loop sleeps and
  wakes over `wake_fade`, from a random point, so several torches woken
  together do not pulse as one.
- **If the listener crosses between two room sounds while a long sound
  plays**: the sound takes the new room over `room_change_time`. The room is
  the listener's, not the source's.

**Too many sounds**

- **If the ordinary share is full of sounds as important as the new one and
  louder**: the new one is not started (rule 18).
- **If more Critical sounds are asked for than there are voices**: the oldest
  Critical sound is replaced, even if the new one is quieter. A Critical
  sound is never refused for lack of a voice (rule 18).
- **If a loop is displaced under rule 18**: it fades out, sleeps, and comes
  back when a voice is free.
- **If two Critical sounds are heard together**: both play. Neither lowers
  the other.
- **If a Signature sound and tells are heard together**: none of them is
  lowered; everything of importance Action and Detail is lowered by the
  Signature's depth.
- **If the mix would pass full level**: the limiter holds it at
  `output_ceiling` (rule 24). Loudness is lost; nothing distorts.

**Options and output**

- **If an option is at step 0**: single sounds of that group are refused and
  its loops sleep. Announcements under rule 21 are still made.
- **If the player raises an option from 0 while the world is held**: the
  group's loops wake, and are held at once if their clock is stopped.
- **If Master is at step 0**: as if every group were at step 0. Single sounds
  are refused, loops sleep and use no voice, and announcements under rule 21 are still made. The game plays the same
  (rule 22).
- **If a request carries a `pitch` outside 0.5 to 2.0**: it is brought to the
  nearest end and reported (rule 1a).
- **If `output_mode` is Mono**: every pan is 0. Which hero acted and where a
  tell came from are then carried by the screen alone.
- **If the window loses focus with `mute_in_background` on and Game flow's
  `pause_on_focus_loss` off**: the world goes on in silence. On return every
  sound is where it would have been.
- **If the sound device is removed in play**: output moves to the machine's
  default device. With none, the output state is No device.
- **If the game starts with no sound device**: it starts and plays as normal,
  in silence.

**Data faults**

- **If a definition of importance Tell or above names no visible
  equivalent**: it is not added (rules 2 and 21).
- **If a definition names a group, placement, profile or room sound that
  does not exist**: it is not added.
- **If a place names no room sound**: Open air is used, and the place is
  reported.
- **If a room sound or a distance profile has a value outside its range**:
  it is not added and is reported (rules 11 and 14); a place that names it
  uses Open air.
- **If `critical_reserve` is set at or above `max_voices`**: it is brought
  down to `max_voices` − 1 and reported.

**Things a player might try**

- **Opening a menu to listen for what is near**: nothing is heard; the world
  is held.
- **Turning Effects to 0 and Music up**: allowed. Tells are then only seen.
- **Standing by a wall to hear what is behind it**: allowed and intended. The
  sound is faint and leans the right way.

`systems-designer` lens applied by the authoring agent to rules 1 to 27 and
formulas 1 to 6. No case was left without an outcome.

## Dependencies

"Hard" means the system cannot work without the other. "Soft" means it works
without, but is better with.

The index lists these (row 36: 6 Game flow and 2 Party movement and camera,
hard; 7 Heroes and party and 3 World structure and area loading, soft; and
rows 2, 13, 28, 29, 30, 31, 37 and 45 list this system). The four systems
the index first gave as depending on this one:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 28 Settings | It depends on this | Hard. Stores this system's seven options. Under the index's rule that systems join Settings' registry, this adds nothing to Settings' own list. |
| 31 Combat presentation and feedback | It depends on this | Hard. Every hero's act and every creature's tell is heard through this system, by the definitions system 31 writes. It sets `pitch` and `from` on its requests, on the definitions it marks as taking them (rule 1a). Written: `design/gdd/combat-presentation-and-feedback.md`. |
| 37 Music and signature sounds | It depends on this | Hard. Plays through the Music group; its signature sounds use importance Signature. |
| 45 Region atmosphere and weather | It depends on this | Hard. Plays its background sounds and weather through the Ambience group. |

More relations came out of this design. The index lists those of written
documents and of 3; the others are noted for the next mapping pass:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 6 Game flow | This depends on it | Hard. Rules 6 to 9 need its announcements and its three clocks. Game flow's document names this system as a listener and calls the tie Hard (its Dependencies). The index lists it (row 36). |
| 7 Heroes and party | This depends on it | Soft. Slot placement reads a hero's slot and `party_size`. Without it, heroes' sounds come from the middle. Heroes and party's Dependencies table lists this system, as Soft. |
| 2 Party movement and camera | This depends on it; it depends on this | Hard for this system: the listener is its view (its rule 22). Soft for system 2: its footfalls and landings are silent without this system. |
| 3 World structure and area loading | This would depend on it | Soft. The listener's place and its room sound; notice that an area unloads. Without it there is one room sound, Open air. |
| 39 Staged entrances | It would depend on this | Soft. A performer's sounds follow the stage clock. |
| 30 HUD | It depends on this | Soft. Asks for Interface sounds through the kit of 29, and is the visible equivalent named for many Tells (rule 21). Written: `design/gdd/hud.md`, which lists this system as Soft. |
| 42 Accessibility options | It would depend on this | Soft. It may listen to the announcement of rule 21. Not yet written. |
| 1 Input and bindings | Neither depends on the other | It plays nothing itself; its document says the sound of its events is this system's. Its cues are Interface sounds asked for by the screens, through the kit of 29. Written: `design/gdd/input-and-bindings.md`. Added 2026-12-12 after the second review. |
| 8 Hero actions, 9 Hits, damage and defence, 10 Conditions, 12 Creature behaviour | Neither depends on the other | Each plays nothing itself. Their cues become definitions in the lists of 30 and 31, as each of those written documents says. |
| 13 Creature roster and threat reading | It depends on this | Soft. Every creature sound is in the Effects group (rule 3), and a creature's failing breath sits beside this system's rule 20, no warning loops. Written: `design/gdd/creature-roster-and-threat-reading.md`, which lists this system. Added 2026-12-12. |
| 35 Title and system menus | It would depend on this | Soft. Its options screen shows this system's seven options. |
| 29 Interface foundation | It depends on this | Soft. Its kit asks for one Interface sound at each of ten moments (focus moved, confirm, back, refusal and so on; `design/gdd/interface-foundation.md`, rule 41). The kit works in silence without this system. On a volume slider the sample sound of UI Requirements takes the place of the kit's step cue. Added 2026-12-12. |
| Every system that makes sound | It would depend on this | An obligation on each document, not a dependency in the index: it owns its list of definitions and asks by name. |

Checked in both directions against the written documents (thirteen system
documents at revision, 2026-12-12). Game flow names this system in its
interactions and its dependencies, as Hard, by this document. Heroes and
party sends the sound column of its feedback table to "36 and 37", and its
Dependencies table lists this system, as Soft. Input and bindings says the sound of its events "is Sound playback and
mix's". 29, 30 and 31 list this system. One answer is owed back: Game
flow's open question on what world sounds do when the world stops and whether
they follow a slowed clock is answered here by rules 6, 8 and 9.

## Tuning Knobs

All of these live in data. "Player" means the value is also an option the
player can change; "Design" means only the team changes it. No value has been
heard in a running game.

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| Master volume (Player) | Step 10 | 0–10 | Louder | Quieter; 0 is silence |
| Music volume (Player) | Step 8 | 0–10 | Music sits further forward | Music steps back |
| Effects volume (Player) | Step 10 | 0–10 | World sounds and backgrounds louder | Quieter; at 0 tells are only seen |
| Voices volume (Player) | Step 10 | 0–10 | Heroes and speakers louder | Quieter |
| Interface volume (Player) | Step 8 | 0–10 | Menu and HUD cues louder | Quieter |
| `output_mode` (Player) | Stereo | Stereo or Mono | Not a range. | Not a range. |
| `mute_in_background` (Player) | On | Off or on | Not a range. | Not a range. |
| `slider_range_db` (Design) | 40 dB | 20–60 dB | Each step changes more; low steps become very quiet | Steps become hard to tell apart |
| `max_voices` (Design) | 32 | 16–64 | Crowded scenes keep more of their sound; the mix can turn to noise and costs more to make | Sounds are cut off sooner in a crowd |
| `critical_reserve` (Design) | 4 | 2–8 | More room kept empty for rare sounds | Several Critical sounds at once start replacing each other |
| `interface_voices` (Design) | 6 | 2–8 | Fast menu use layers more cues | Cues cut each other off |
| `music_voices` (Design) | 2 | 1–4 | More music cues overlap in a change | A change from one cue to the next cuts the first. A placeholder until system 37 states its need (rule 3) |
| `hold_fade` (Design) | 0.03 s | 0.01–0.10 s | A stop sounds soft; the world seems to trail on | Below 0.01 s a stop can click |
| `steal_fade` (Design) | 0.05 s | 0.02–0.20 s | A replaced sound lingers under its replacement | A replaced sound can click |
| `wake_fade` (Design) | 0.3 s | 0.1–1.0 s | Loops arrive more gently | Loops pop in at the edge of their range |
| `unload_fade` (Design) | 0.5 s | 0.1–2.0 s | A removed source's loop lingers | It cuts off |
| `focus_fade` (Design) | 0.2 s | 0.05–1.0 s | Sound trails on after the window is left | An abrupt stop |
| `held_music_cut` (Design) | −6 dB | −18 to 0 dB | Towards 0: a held world sounds like play with the effects missing | Deeper: menus are nearly silent |
| `duck_depth` for Tell, Signature, Critical (Design) | −4, −8, −10 dB | −9 to 0, −15 to 0, −18 to 0 dB | Towards 0: warnings are buried in a busy scene | Deeper: the mix visibly pumps at every tell |
| `duck_gain_floor` (Design) | 0.05 | 0.02–0.2 | Only a nearer, louder warning lowers the rest; a far one no longer does | A sound heard faintly lowers the mix as much as one at the listener's feet, and the ear hears a dip for nothing |
| `duck_attack` (Design) | 0.05 s | 0.01–0.20 s | The start of a warning is still covered | Below 0.01 s the dip can click |
| `duck_release` (Design) | 0.4 s | 0.1–2.0 s | The scene stays thin after a warning | The level jumps back |
| `party_pan_width` (Design) | 0.6 | 0–1 | The four heroes are easier to tell apart; outer heroes sound far from their plates | At 0 all four sound from the middle |
| `pan_width` (Design) | 0.8 | 0.3–1 | Direction is plainer; at 1 a sound to the side is in one ear only, which tires on headphones | Direction is harder to read |
| `falloff_power` (Design) | 2 | 1–3 | Sounds drop away sooner; the near world stands out | Distant sounds crowd the mix |
| Distance profiles (Design) | Rule 11's table | `near` 0.5–20 m; `far` from `near` + 1 m to 400 m | Sounds carry further and more of them compete | The world goes quiet a few steps away |
| `blocked_cut` (Design) | −9 dB | −18 to 0 dB | Towards 0: walls do nothing | Deeper: a creature round a corner cannot be heard coming |
| `blocked_fade` (Design) | 0.2 s | 0.05–0.5 s | A sound takes long to clear when its source steps out | The level jumps at a doorway |
| `recheck_time` (Design) | 0.25 s | 0.1–1.0 s | Walls and sleeping loops react late | More line checks each second |
| `room_change_time` (Design) | 1.0 s | 0.2–3.0 s | A doorway blurs two rooms | The room sound snaps |
| Room sounds' `wet_db`, `decay_s`, `damping` (Design) | Rule 14's table | −30 to −6 dB or off; 0.2–4.0 s; 0–1 | Louder, longer, brighter: rooms are plain to hear, but blows and tells smear and lose their edge | Rooms sound alike and the place is not heard |
| `output_ceiling` (Design) | −1 dB | −3 to −0.1 dB | Towards 0: less room before distortion on some devices | The whole game is quieter |
| `default_max_instances` (Design) | 4 | 1–8 | A definition that names no limit can pile up more copies of itself at once | A sound that names no limit cuts off its own earlier copies; at 1 only one is ever heard |
| `default_min_gap` (Design) | 0.05 s | 0–0.5 s | Quick repeats of a sound that names no limit are lost | At 0 every request in one frame is heard, so twenty hits in one frame stack into one loud hit |
| `period_rate` (Design) | 22,050 a second | 11,025–44,100 | Clearer, brighter sounds; less of the period | Duller and grainier; below 11,025 speech is hard to follow |

Also data, though not single numbers: the sound definitions, each owned by the
system that makes the sound; rule 14's list of room sounds; rule 9's list of
modes with no world. A definition's own values have these ranges: level −24 to
+6 dB; pitch spread 0 to 2 semitones either way; level spread 0 to 3 dB either
way; `max_instances` 1 to 8; `min_gap` 0 to 2 s. A request's `pitch` is 0.5
to 2.0 and its `from` 0 to the take's length (rule 1a); neither is a knob,
since the asker sets each on each request, and only where the definition
takes it. A definition that leaves out its limits or spreads has the
defaults of rule 2 and the two `default_` rows above.

Knobs that act on each other:

- A volume option at 0 makes every other knob of that group inert.
- `critical_reserve` is taken out of `max_voices`. Raising it without raising
  `max_voices` leaves less for ordinary sounds.
- The three `duck_depth` values should deepen with importance. If Tell were
  deeper than Critical, a hero's fall would be covered less well than a
  creature's wind-up.
- `duck_gain_floor` decides which sounds use their `duck_depth` at all. With
  `falloff_power` raised, a placed warning falls under the floor nearer to
  the listener (formula 3), so it stops lowering the rest sooner.
- `held_music_cut` and `duck_depth` are added for the Music group. Their
  ranges allow −36 dB together, which is silence in practice.
- `party_pan_width` and `pan_width` do nothing while `output_mode` is Mono.
- `falloff_power` and the profiles together set how many sounds compete for
  `max_voices`.
Not knobs: the five groups, the five levels of importance, the four
placements and `volume_steps` (10). Changing any of them changes other
systems' documents.

`systems-designer` lens applied by the authoring agent: every "data file"
variable of formulas 1 to 6 appears above.

## Visual/Audio Requirements

This system draws nothing. It makes no sound of its own except the samples of
the options screen. The table lists its events and what each needs.

| Event | Visual Feedback | Audio Feedback | Priority |
|-------|----------------|---------------|----------|
| A sound of importance Tell or above is asked for | The system named as its visible equivalent shows the same information in the same frame (rule 21). What it looks like is that system's. | The sound, with ordinary sounds lowered for it (rule 19) | Highest |
| The world is held | Nothing from this system. Game flow asks that a held world be marked on screen. | World sounds are silent within `hold_fade`; music is lowered by `held_music_cut` | High |
| The world goes on | Nothing from this system | Every held sound goes on from its place | High |
| A volume option is changed | The option shows its new step (system 35) | A sample of that group at the new level (UI Requirements) | Medium |
| There is no sound device | A line on the sound page of the options screen. No notice is pushed at the player. | None | Low |
| The window is in the background | Nothing | Silence, while `mute_in_background` is on | Low |

Nothing in this table is carried by sound alone.

**Art bible principles that apply**

- Section 7, UX view, on combat: it works only "if every state change also
  has a sound". This is why a hero's change of state is a Tell (rule 5) and
  why ordinary sounds are lowered for it (rule 19).
- Section 7, UX view: "Information carried by sound (a signature sound, a
  state-change cue) needs a visible equivalent." This is rule 21, made
  checkable: a definition without one is not added.
- Section 4, Colourblind safety, lists "a sound cue, which is the audio
  director's to define" among the backups for harm shown in red. Such a cue
  is a Tell or Critical sound in system 31's list. This document gives it
  room; what it sounds like is not decided here.
- Section 1, Principle 3, "One fictional 1999 machine, fenced": "The fence is
  the object: each keeps a period budget, while the number of objects, effects
  and moving things is modern." Rule 25 applies the same fence to one sound.

**What this asks to be made**

| Asset | Count for the combat room | Later |
|-------|---------------------------|-------|
| Test sounds, one single sound at each level of importance | 5 | Replaced by each system's real sounds |
| A test loop, an Interface cue and a piece of music to mix against | 3 | The same |
| One sound with three takes | 1 | Most repeated sounds have several takes |
| Room sounds: records of rule 14's three values, not recordings | 2: Open air and Stone hall | 5, the list of rule 14 |
| A sample sound for each of the Effects, Voices and Interface options | 3 | The same |

No audio direction document exists yet. It would be to sound what the art
bible is to the picture. The rulings on sound in this document (rules 9, 14,
20 and 25) are this document's own and are provisional until one is written
or the owner has listened.

`art-director` lens applied by the authoring agent from the art bible's
Sections 1, 4 and 7. No separate specialist was consulted.

## Game Feel

### Feel Reference

No particular game is named. The target: a player can shut their eyes for two
seconds in a fight and still know which way to step and which hero was hit.
What it must not feel like: a wall of noise in which a warning is one more
sound, or a mix that visibly swells and sinks at every blow.

### Input Responsiveness

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| An event to its sound leaving the game | 50 | 3 frames | From the frame of the request (rule 27). The sound device's own delay is outside this. Advisory (AC-29a): not measured on the engine. That the sound starts in the frame of its request is tested (AC-29). |
| The world stopping to world sounds being silent | 47 | 1 frame, then `hold_fade` | 16.7 ms and 30 ms |
| A volume change to hearing it | 100 | 6 frames | |
| A tell's sound against its picture | Same frame | 0 frames apart | Both are asked for by the same event. A tell heard after it is seen teaches the player to distrust the ear. |

### Animation Feel Targets

None. This system has no animation.

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| A Critical sound | As long as the sound, plus `duck_release` | Everything ordinary dips by 10 dB within 50 ms and returns over 400 ms. The moment has the room to itself. | Yes: `duck_depth`, `duck_attack`, `duck_release` |
| A hold of the world to mark a blow (system 31) | Set by system 31 | Sound is not bent or held (rule 8), except a sound on the world clock whose definition states `follows_world_speed` yes (a creature's or a hero's wind-up sound), which slows with the world so its crest lands on the release. The blow's own sound is the emphasis. | No |
| The world held under a screen | While the screen is open | A sudden quiet: the world is silent and the music steps back | Yes: `hold_fade`, `held_music_cut` |

### Weight and Responsiveness Profile

- **Weight**: stops are clean. Nothing trails on after the world is held.
- **Player control**: five volumes, and nothing else to manage. The mix is
  the game's job.
- **Snap quality**: crisp starts, soft ends. A sound begins with its event
  and is never cut off with a click.
- **Acceleration model**: none.
- **Failure texture**: when something goes wrong the player hears silence,
  never a wrong sound, a stuck loop or a burst of noise.

### Feel Acceptance Criteria

These are questions for a playtest, not automated tests.

- [ ] With the plates covered, testers name the hero who was hurt from the
      sound alone at least three times in four.
- [ ] With eyes kept on the far side of the screen, testers step away from a
      tell to the left or right in the correct direction.
- [ ] No tester reaches for a volume option during a fight.
- [ ] No tester reports a sound that nags or repeats.
- [ ] No tester reports the music or background rising and sinking.
- [ ] No tester hears a click or a jump when a screen opens or closes.

## UI Requirements

This system has no screen of its own. It needs these from the screens other
systems will own.

| Information | Display Location | Update Frequency | Condition |
|-------------|-----------------|-----------------|-----------|
| Five volume options, each in steps 0 to 10: Master, Music, Effects, Voices, Interface | Options screen, sound page (system 35) | On change | Always |
| `output_mode` (Stereo or Mono) and `mute_in_background` (on or off) | Options screen, sound page | On change | Always |
| "No sound device found" | Options screen, sound page | On opening the page and when the state changes | Only in the output state No device |
| The visible equivalent of every Tell, Signature and Critical sound | The HUD and the combat presentation (systems 30 and 31) | In the frame of the announcement | Always, with or without sound |

Rules for those screens:

- A change to a volume is heard at once. For Music, the music that is
  playing changes level. For Effects, Voices and Interface, the screen plays
  that option's sample sound, because the world is held while the options
  are open and nothing else in those groups can be heard. The sample is a
  definition in that group whose clock is stated as interface.
- A sample obeys its `min_gap`, so dragging a slider does not make a buzz.
- Every option works on a controller alone and on keyboard and mouse alone.
- Step 0 is shown as "Off", not as a number.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| A sound is held while its clock is stopped | `design/gdd/game-flow.md` | Rule 4 (pause levels), rule 5 (three clocks), rule 20 (announcements) | Rule dependency |
| A request on a stopped clock is a fault | `design/gdd/game-flow.md` | Rule 5: a world system that does not keep to the world clock "is a fault" | Rule dependency |
| Sound does not follow world speed | `design/gdd/game-flow.md` | Rule 7 and formula 3, `world_speed` | Rule dependency |
| Music is lowered under a held world | `design/gdd/game-flow.md` | Visual/Audio Requirements, the row "The world stops under a screen"; UI Requirements, "A screen over a stopped world must make plain that the world is held" | Rule dependency |
| `mute_in_background` sits beside the pause on losing focus | `design/gdd/game-flow.md` | Tuning knob `pause_on_focus_loss` | State trigger |
| A change takes effect at the start of the next frame | `design/gdd/game-flow.md` | Rule 8 | Rule dependency |
| Slot placement | `design/gdd/heroes-and-party.md` | Its rule on slots: "Slot 1 is the leftmost hero plate"; `party_size` | Data dependency |
| The Grave cue does not repeat on its own | `design/gdd/heroes-and-party.md` | Visual/Audio Requirements, the row "Band becomes Grave" | Rule dependency |
| Voice sets and six cues to be made | `design/gdd/heroes-and-party.md` | "What this asks to be made" | Data dependency |
| A cue that is heard while the game is paused | `design/gdd/input-and-bindings.md` | Visual/Audio Requirements, the row "The active controller is lost" | Rule dependency |
| Nothing by sound alone | `design/art/art-bible.md` | Section 7, UX view | Rule dependency |
| Every state change has a sound | `design/art/art-bible.md` | Section 7, UX view, "Combat is the state at risk" | Rule dependency |
| Period limits for a single sound | `design/art/art-bible.md`; `design/gdd/game-concept.md` | Section 1, Principle 3; Pillar 5 | Rule dependency |
| A signature sound has room in the mix | `design/gdd/game-concept.md` | Pillar 5, "an entrance, a signature sound and a moment" | Rule dependency |
| Tells are heard as well as seen | `design/gdd/systems-index.md` | The line for system 36; the contract "Tells and threat (12, 13, 31)" | Rule dependency |
| Options are stored by a registry that systems join | `design/gdd/systems-index.md` | The contract "Settings (28)" | Ownership handoff |
| Which event makes which sound, at which importance | `design/gdd/combat-presentation-and-feedback.md` | Its rule 46: 142 definitions, each with its group, importance, placement and limits, and a visible equal for every Tell and the one Critical; `follows_world_speed` yes on the four wind-up names, and the interface clock on the heroes' voice lines | Ownership handoff |
| A request's `pitch` and `from` | `design/gdd/combat-presentation-and-feedback.md` | Formula 7, `rank_pitch` (0.6 to 1.0); rule 12, `ready_steps` (up to 10 semitones, 1.78); rule 11, the wind-up's three parts | Data dependency |
| What music plays and when it changes | 37 Music and signature sounds (not yet written) | Its cues | Ownership handoff |
| The background sound of each region | 45 Region atmosphere and weather (not yet written) | Its backgrounds and weather loops | Ownership handoff |
| The view the listener follows | `design/gdd/party-movement-and-camera.md` | Rule 22: the view's position and facing, readable each frame | Data dependency |
| A place's room sound | 3 World structure and area loading, or 45 (not yet written) | Open | Ownership handoff |
| An entrance's performers | 39 Staged entrances (not yet written) | Its staging rules | Data dependency |
| Showing sounds on screen | 42 Accessibility options (not yet written) | Any captions or direction marks | Ownership handoff |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test with made-up definitions, sources and frame times, against a stand-in
for the sound device that records each sound's state, gain and pan.
**Integration** needs the engine running, with this system and another, or
with a real or dummy sound device; it reads the level of the mix. **Data** is
a check run over the definitions or the sound files. **Listening** needs a
person; its evidence is a recording kept in `production/qa/evidence/` and a
signed note. "Test sound" means a definition added only for the test. Gains
are checked to within 0.005 and times to within one frame unless a criterion
says otherwise. "Silent" means a level below −60 dB.

**Rules**

- [ ] **AC-01** (rule 1, Logic) **GIVEN** a definition `test.a`, **WHEN**
  `test.a` is asked for, **THEN** it is Playing. **WHEN** `test.missing` is
  asked for three times, **THEN** nothing plays and exactly one report names
  it.
- [ ] **AC-02** (rule 2, Logic) **GIVEN** four faulty definitions (no takes; a
  level of +7 dB; a group called "Noise"; importance Tell with no visible
  equivalent), **WHEN** start-up finishes, **THEN** none is added, a report
  names each with its fault, and a request for any of them plays nothing.
- [ ] **AC-03** (rules 3 and 4, Logic) **GIVEN** Voices at step 0 and Effects
  at step 10, **WHEN** a Voices test sound and an Effects test sound are asked
  for, **THEN** the first is Refused and the second is Playing. **GIVEN**
  Effects at step 5 and Master at 10, **THEN** an Ambience test sound's gain
  is multiplied by 0.1. **GIVEN** Master at step 0 and a test loop Playing,
  **THEN** the loop is Sleeping and uses no voice, and an Effects single
  sound asked for is Refused.
- [ ] **AC-04** (rule 3, Data) **THEN** every definition owned by a creature
  is in the Effects group. The check lists none that is not.
- [ ] **AC-05** (rules 5 and 18, Logic) **GIVEN** `max_voices` 4,
  `critical_reserve` 1 and three Detail sounds Playing with gains 0.2, 0.4 and
  0.6, **WHEN** an Action sound is asked for, **THEN** the 0.2 sound is Fading
  out and the Action sound is Playing. **WHEN** a Detail sound of gain 0.3 is
  then asked for, **THEN** it is Refused. **WHEN** a Detail sound of gain 0.5
  is asked for, **THEN** the 0.4 sound is Fading out and the new one is
  Playing. **WHEN** a Critical sound is asked for, **THEN** it is Playing and
  nothing was replaced.
- [ ] **AC-06** (rule 18, Logic) **GIVEN** `max_voices` 2, `critical_reserve`
  1 and two Critical sounds Playing, **WHEN** a third Critical sound is asked
  for, **THEN** the older of the two is Fading out and the third is Playing.
  **WHEN** a fourth Critical sound, quieter than both that play, is asked
  for, **THEN** it is Playing and the second (now the older of the two
  playing) is Fading out. **GIVEN**
  a loop that lost the comparison, **THEN** it is Sleeping, and it is Playing
  within `recheck_time` + `wake_fade` of a voice coming free. **GIVEN** a
  Detail loop Playing in a full share, **WHEN** an Action sound displaces it,
  **THEN** the loop is Fading out, then Sleeping after `steal_fade`, not
  Ended. A displaced single sound Ends. **GIVEN** `interface_voices` 2 and two
  Detail Interface sounds Playing, **WHEN** an Action Interface sound is
  asked for, **THEN** the quieter is Fading out and the new one is Playing;
  the Ambience, Effects and Voices share is untouched.
- [ ] **AC-06a** (rule 18, Logic) **GIVEN** `max_voices` 4, `critical_reserve`
  1, three Flat Detail Effects sounds Playing at level −20 dB with Effects at
  step 10, and the Voices option at step 1, **WHEN** a Flat Detail Voices
  sound of level −10 dB is asked for, **THEN** the comparison is −10 dB
  against −20 dB, not −46 against −20: the new sound is Playing and the
  oldest of the three is Fading out.
- [ ] **AC-07** (rule 6, Logic) **GIVEN** a world test sound 1.0 s into a
  3.0 s recording, **WHEN** the level in force is Stopped for 5 s of frames
  and then Running, **THEN** the sound is Held throughout, its place is still
  1.0 s (to within `hold_fade`) when it goes on, and it was not restarted. An
  Interface sound and a Music sound asked for while Stopped play to their end.
- [ ] **AC-08** (rule 6, Logic) **GIVEN** a world test mode that is Running,
  with one sound from a source that will be a performer and one from another
  source, both Playing, **WHEN** a Staged test mode naming that performer is
  entered, **THEN** the performer's sound is Playing and the other is Held.
  **WHEN** Pause is entered over it, **THEN** both are Held. **WHEN** Pause
  and then the Staged mode are left, **THEN** both are Playing.
- [ ] **AC-09** (rule 6, Integration) **GIVEN** the combat room with a
  creature's loop, a hero's voice and a background loop sounding and music
  playing, **WHEN** the pause menu is held open for 10 s and closed, **THEN**
  the Ambience, Effects and Voices groups are silent from 0.1 s after the
  stop until the menu closes, the Music group is not silent, and each sound's
  place after closing is within `hold_fade` of its place at the stop.
  Evidence: the logged levels and places. This test is repeated for every
  system that makes sound as it is built.
- [ ] **AC-10** (rule 7, Logic) **GIVEN** the level in force is Stopped,
  **WHEN** a world test sound is asked for, **THEN** it is Refused with the
  reason "clock stopped" and reported. **WHEN** the level returns to Running,
  **THEN** it does not start. **GIVEN** the level in force is Stopped, **WHEN**
  a hero's voice test line (a `voice.<set>.*` definition stating the
  interface clock) is asked for, **THEN** it plays and nothing is reported
  (rule 3).
- [ ] **AC-11** (rules 6 and 8, Logic) **GIVEN** a world test sound of
  importance Action with `follows_world_speed` no Playing, **WHEN**
  world speed is 0.2 for 0.3 s and then 0 for 0.5 s, **THEN** the sound stays
  Playing, its pitch is unchanged, and its place has moved on by 0.8 s.
  **GIVEN** a world test sound with `min_gap` 0.5 s started just before world
  speed goes to 0.2 and stays there, **WHEN** it is asked for again 0.6 s of
  real time later, **THEN** it is not started; **WHEN** it is asked for again
  2.5 s of real time after its start, **THEN** it plays: the gap is counted on
  the world clock, 0.5 s of world time.
  **GIVEN** a world test sound of importance Tell with `follows_world_speed`
  no Playing, **WHEN** world speed is 0.5 for 0.4 s, **THEN** its speed is
  unchanged: importance alone does not make a sound follow the world.
  **GIVEN** a creature's wind-up test sound (importance Tell,
  `follows_world_speed` yes) on the world clock Playing, **WHEN** world speed is 0.5
  for 0.4 s, **THEN** its place has moved on by 0.2 s and its speed was 0.5;
  **WHEN** world speed is 0 for 0.3 s, **THEN** its place does not move and it
  is not Held. **GIVEN** a hero's wind-up test sound (`act.<look>.windup`,
  importance Action, `follows_world_speed` yes) on the world clock Playing, **WHEN** the same two
  speeds are applied, **THEN** it behaves the same: 0.2 s moved on at speed
  0.5, still at speed 0, not Held. An Interface Tell plays on at its own
  speed throughout.
- [ ] **AC-12** (rule 9, Logic) **GIVEN** `held_music_cut` −6 dB and music
  Playing in Exploring, **WHEN** Pause is entered, **THEN** the Music group is
  6 dB lower within `duck_attack`. **WHEN** Pause is left, **THEN** it is back
  within `duck_release`. **GIVEN** the Title mode with the level Stopped,
  **THEN** the cut is 0.
- [ ] **AC-13** (rule 10 and formula 2, Logic) **GIVEN** `party_pan_width`
  0.6, **WHEN** a Slot sound is asked for with slots 1, 2, 3 and 4, **THEN**
  its pan is −0.45, −0.15, 0.15 and 0.45. **GIVEN** width 0, **THEN** all are
  0. **WHEN** slot 0 or 5 is given, **THEN** the request is Refused and
  reported. **GIVEN** a Party test sound, **THEN** its pan is 0 and its
  `distance_gain` is 1.
- [ ] **AC-14** (rules 10 and 13 and formula 4, Logic) **GIVEN** `pan_width`
  0.8 and a source at angles 0°, 30°, 90°, 180° and −90°, **THEN** pan is 0,
  0.4, 0.8, 0 and −0.8. **GIVEN** a source 10 m straight ahead, **WHEN** the
  view turns 90° to the left, **THEN** pan is 0.8. **GIVEN** a source at the
  listener's position, **THEN** pan is 0 and the gain from distance is 1.
- [ ] **AC-15** (rule 11 and formula 3, Logic) **GIVEN** the Medium profile
  and `falloff_power` 2, **WHEN** the distance is 1, 2, 9, 16 and 30 m,
  **THEN** `distance_gain` is 1, 1, 0.5625, 0.25 and 0. **GIVEN** a single
  sound asked for at 31 m, **THEN** it is Refused. **GIVEN** a loop at 31 m,
  **THEN** it is Sleeping and uses no voice; **WHEN** the listener moves to
  20 m, **THEN** it is Playing within `recheck_time` + `wake_fade`. **GIVEN**
  a profile with `near` 5 m and `far` 5.5 m, **THEN** it is not added.
- [ ] **AC-16** (rule 12, Integration) **GIVEN** a placed loop 5 m from the
  listener in the open, **WHEN** the listener steps behind a wall, **THEN**
  within `recheck_time` + `blocked_fade` the loop is 9 dB lower. **WHEN** the
  listener steps out, **THEN** the cut is gone in the same time. A loop that
  carries through walls is not lowered. **GIVEN** a blocked Tell sounding,
  **THEN** a Detail sound's `duck_db` stays 0.
- [ ] **AC-17** (rule 14, Integration) **GIVEN** two joined places, one Stone
  hall and one Open air, and a placed Effects test sound, an Interface test
  sound and a music cue playing, **WHEN** the listener is in Stone hall,
  **THEN** the echo's `wet_db`, `decay_s` and `damping` read −12 dB, 2.0 s and
  0.3, the Effects sound feeds the echo and the Interface sound and the music
  feed nothing. **WHEN** the listener crosses into Open air, **THEN** `wet_db`
  falls in a straight line and reaches −60 dB within `room_change_time`, and
  after that the echo reads off: no sound feeds it and its output is
  silent. **WHEN** the pause menu opens in Stone hall, **THEN** the
  echo's output is silent within `hold_fade`, and a hero's voice line on the
  interface clock asked for while it is open plays but feeds nothing.
  Evidence: the logged values.
  Whether Stone hall sounds like a stone hall is the owner's to judge by ear
  (Open Questions), not a pass condition here.
- [ ] **AC-18** (rule 15, Logic) **GIVEN** a definition with three takes and
  the random choice fixed to one seed, **WHEN** it is asked for 100 times,
  **THEN** no take plays twice running, every pitch and level is within the
  definition's spreads, and a second run with the same seed gives the same
  sequence.
- [ ] **AC-18a** (rules 1a and 2, Logic) **GIVEN** a test sound 1.0 s long
  whose definition takes `pitch` and takes `from`, with pitch spread 0,
  **WHEN** it is asked for with `pitch` 0.6, **THEN** it plays
  at 0.6 of its speed and lasts 1.67 s. **GIVEN** pitch spread 2 semitones and
  the random choice fixed, **WHEN** it is asked for at `pitch` 0.6, **THEN**
  its speed is 0.6 × 2^(s / 12) for the fixed spread `s`. **WHEN** `pitch` 0.4
  or 2.5 is asked for, **THEN** it plays at 0.5 or 2.0 and one report is
  made. **WHEN** it is asked for with `from` 0.4 s, **THEN** it starts 0.4 s
  into its take; with `from` 1.0 s it is Refused and reported. **GIVEN** a
  second test sound 1.0 s long whose definition does not say it takes
  `pitch` or `from`, **WHEN** it is asked for with `pitch` 0.6 and `from`
  0.4 s, **THEN** it plays at speed 1 from the start of its take and one
  report is made for that name; **WHEN** it is asked for the same way
  again, **THEN** it plays the same way and no second report is made.
- [ ] **AC-19** (rule 16, Logic) **GIVEN** a test sound 1 s long with
  `min_gap` 0.1 s and `max_instances` 2, **WHEN** it is asked for twenty times
  in one frame, **THEN** one is Playing and nothing is reported. **WHEN** it
  is asked for at 0, 0.15 and 0.30 s, **THEN** at 0.30 s the first is Fading
  out and two are Playing. **GIVEN** a world test sound asked for, the world
  then stopped for 5 s, **WHEN** it is asked for again 0.05 s of world time
  after the first, **THEN** it is dropped. **GIVEN** a test sound 2 s long
  whose definition names no limits, **WHEN** it is asked for twenty times in
  one frame, **THEN** one is Playing; **WHEN** it is then asked for at 0.03,
  0.06, 0.12, 0.18 and 0.24 s after the first, **THEN** the request at 0.03
  s is dropped (inside `default_min_gap`, 0.05 s), the next three start, and
  at 0.24 s the first is Fading out and four are Playing
  (`default_max_instances`, 4).
- [ ] **AC-20** (rule 17, Logic) **GIVEN** a speaker with an Action line
  Playing, **WHEN** a Detail line is asked for from the same speaker, **THEN**
  it is dropped. **WHEN** an Action line is asked for, **THEN** the first is
  Fading out and the new one is Playing. **GIVEN** two speakers, **THEN** a
  line from each plays at once.
- [ ] **AC-21** (rule 19 and formula 5, Logic) **GIVEN** depths −4, −8 and
  −10 dB, and a Detail loop, an Action sound and a music cue Playing, **WHEN**
  a Tell is heard, **THEN** within `duck_attack` the three are 4 dB lower and
  the Tell is not lowered. **WHEN** a Critical sound is also heard, **THEN**
  they are 10 dB lower, not 14. **WHEN** both end, **THEN** the lowering is
  gone within `duck_release`. An Interface sound is never lowered. A music cue
  given importance Signature is not lowered by a Tell, and while it plays a
  Detail music cue and a Detail Effects sound are 8 dB lower. **GIVEN** an
  Interface test sound of importance Critical and a Detail Effects test sound
  Playing, **THEN** the Effects sound is 10 dB lower within `duck_attack`.
  **GIVEN** an Interface Tell test sound, **THEN** the Detail Effects sound is
  4 dB lower and a Detail Interface sound is not lowered.
- [ ] **AC-21a** (rule 19 and formula 5, the floor, Logic; ruling R85)
  **GIVEN** `duck_gain_floor` 0.05, depth −4 dB for a Tell, a Detail Effects
  sound Playing, and a placed Tell test sound of level 0 dB with no level
  spread on the Medium profile (`near` 2, `far` 30, `falloff_power` 2),
  **WHEN** the Tell plays 25 m from the listener (`ear_gain` 0.032, just
  under the floor), **THEN** the Detail sound is not lowered. **WHEN** the
  Tell plays 23 m from the listener (`ear_gain` 0.0625, just over the
  floor), **THEN** the Detail sound is 4 dB lower within `duck_attack`.
  **GIVEN** the Effects option at step 1, **THEN** both answers are the
  same: the sliders do not enter the test.
- [ ] **AC-22** (rule 20, Data and Integration) **THEN** no definition of
  importance Tell or above is a loop. **GIVEN** the combat room with a hero in
  the Grave band, no creature awake, and no press of the player's for 60 s,
  **THEN** no sound of importance Tell or above is asked for in that time.
- [ ] **AC-23** (rule 21, Logic) **GIVEN** a Tell test sound, **WHEN** it is
  asked for with Master at step 0, with no sound device, and with the window
  in the background, **THEN** each time an announcement is made in the same
  frame with its name, importance, source and direction. **WHEN** it is asked
  for beyond `far`, inside `min_gap`, or with its clock stopped, **THEN** no
  announcement is made.
- [ ] **AC-24** (rule 22, Integration) **GIVEN** the combat room's automated
  run, **WHEN** it is run once with a sound device and once with none,
  **THEN** the logged state at the end (each hero's health, each creature's
  state, the world clock) is the same in both. Evidence: the two logs.
- [ ] **AC-25** (rule 23, Logic and Integration) **GIVEN** `output_mode` Mono,
  **THEN** every sound's pan is 0. **GIVEN** `mute_in_background` on, **WHEN**
  the window loses focus, **THEN** the mix is silent within `focus_fade` and
  each sound's place goes on moving. **WHEN** `output_mode` is changed from
  Stereo to Mono while a placed sound plays, **THEN** its pan is 0 in the
  next frame. **GIVEN** no sound device at start-up, **THEN** the game
  starts, every request is accepted and no fault is reported; **WHEN** a
  stand-in device then appears, **THEN** the output state is Normal and a
  loop of the scene is heard without a restart. **WHEN** that device is
  removed, **THEN** the output moves to the default device, or with none the
  state is No device, and the game goes on.
- [ ] **AC-26** (rule 24, Integration) **GIVEN** 32 test sounds at +6 dB, 28
  of importance Tell and 4 Critical (so rule 19 lowers none), Flat, with every option at step 10,
  **WHEN** they play together for 5 s, **THEN** the level of the mix never
  passes `output_ceiling`.
- [ ] **AC-27** (rule 25, Data) **THEN** every recording used by a Party, Slot
  or Placed definition has one channel, and no recording in the Ambience,
  Effects or Voices group is stored above `period_rate`. The check lists
  none that breaks either.
- [ ] **AC-28** (rule 26, Logic) **GIVEN** a source with a loop and a single
  sound Playing, **WHEN** the source is removed, **THEN** the loop has Ended
  within `unload_fade` and the single sound plays to its end at the source's
  last position. **GIVEN** three Held sounds, **WHEN** the world is replaced,
  **THEN** all three have Ended in that frame and none was heard. **GIVEN** a
  save made while sounds play, **THEN** the save holds nothing from this
  system.
- [ ] **AC-29** (rule 27, Logic) **GIVEN** the stand-in device, **WHEN** a
  test sound is asked for in frame N, **THEN** the stand-in records its start
  in frame N, zero frames later, and it is Playing in that frame.
- [ ] **AC-29a** (rule 27, Integration, ADVISORY until the reference machine
  is named in the Milestone 1 architecture record (performance budget))
  **GIVEN** the reference machine at 60 frames a second, **WHEN** a test
  sound is asked for, **THEN** it leaves the game within 50 ms, by the method
  of measuring that the architecture decision record for this system names
  (Open Questions).
- [ ] **AC-30** (states, Logic) **GIVEN** a world test sound Fading out with
  `steal_fade` 0.05 s, **WHEN** the world stops, **THEN** the sound has Ended
  within 0.05 s on the interface clock.

**Formulas**

- [ ] **AC-31** (formula 1, Logic) **GIVEN** `slider_range_db` 40, **WHEN**
  the step is 0, 1, 5, 8 and 10, **THEN** `slider_gain` is 0, 0.0158, 0.1,
  0.398 and 1, each to within 0.001. A step of 12 is treated as 10 and a step
  of −1 as 0.
- [ ] **AC-32** (formula 6, Logic) **GIVEN** a Placed test sound with level
  −3 dB and its take fixed at +0.5 dB, 9 m away on the Medium profile, with
  nothing lowering it and Effects and Master at step 10, **THEN** its gain is
  0.42. **WHEN** Master is set to step 8, **THEN** it is 0.17. **GIVEN** level
  +6 dB, a take of +3 dB and no cuts, **THEN** it is 2.82.

Formulas 2, 3, 4 and 5 are covered by AC-13, AC-15, AC-14 and AC-21.

**Across systems**

- [ ] **AC-33** (Integration, with 7 Heroes and party) **GIVEN** the starting
  party, **WHEN** the hero in slot 3 loses health, **THEN** that hero's "hurt"
  sound is asked for as a Slot sound and its pan is 0.15.
- [ ] **AC-34** (Integration, with 28 Settings; DEFERRED until 28 Settings is
  written, and not a gate for this system before then) **GIVEN** the seven options
  changed from their defaults, **WHEN** the game is closed and started again,
  **THEN** all seven have the changed values and the mix uses them from the
  first sound.
- [ ] **AC-35** (Logic, work per frame) **GIVEN** `max_voices` Placed sounds
  Playing, 100 loops Sleeping and `recheck_time` 0.25 s, **WHEN** 600 frames
  at 60 a second are run, **THEN** each Playing Placed sound has its wall line
  tried at most once in any 0.25 s, no Sleeping loop has a wall line tried,
  each Sleeping loop has its distance tried at most once in any 0.25 s, and
  the number of sounds the stand-in device holds never passes `max_voices` +
  `interface_voices` + the Music group's own (`music_voices`), plus the
  sounds Fading out, which rule 18 no longer counts (States) and which
  ADR-0012 holds to `fade_spare_voices` (4).
- [ ] **AC-35a** (Integration, performance, ADVISORY until the reference
  machine is named in the Milestone 1 architecture record (performance
  budget)) **GIVEN** the scene of AC-35, **THEN** this system's own work in
  a frame averages no more than 0.5 ms over 600 frames on the reference
  machine. No budget for sound is set in the project; 0.5 ms is this
  document's proposal (Open Questions).
- [ ] **AC-36** (UI Requirements, Integration) **GIVEN** the options screen
  open with the world held, an Effects sample whose definition has `min_gap`
  0.1 s and the interface clock, **WHEN** the Effects volume is moved one
  step at a time ten times within 0.5 s, **THEN** the Effects group's level
  changes in the frame of each step and the sample starts no more than five
  times, never twice within 0.1 s.

`qa-lead` lens applied by the authoring agent. Every rule from 1 to 27 and
every formula has a criterion; the floor of rule 19 and formula 5 has its
own, AC-21a (added 2026-12-12 with ruling R85). Two are advisory until the reference machine
is named (AC-29a, AC-35a), each beside a criterion that can be passed today
(AC-29, AC-35), and AC-34 is deferred until Settings is written. Whether warnings
are in fact heard over a busy scene is a matter for the ear and is asked in
Game Feel, not here.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs the
answer.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Can the pinned engine hold and release single sounds in place, keep sounds on three clocks, set each sound's level and lean, change one shared room sound, limit the whole mix, report the level of a group to a test, and run all of it with no sound device? `docs/engine-reference/godot/modules/audio.md` covers players, groups of sound ("buses"), placed players and pooling, and notes that in 4.7 a placed player ignores an area's override until its `area_mask` is set. NOT SOURCEABLE from that page: holding one sound, the limiter, room sound (one shared echo with rule 14's three values, fed at each sound's heard level, and dropping its tail on a hold), playing at a requested speed and from a point (rule 1a), reading levels in a test, and how long a sound takes to leave the game. Rules 1a, 6, 14, 24 and 27 assume yes. | Technical director, in an architecture decision record | Before the first story for this system | Open |
| Is rule 25 right to the ear: recordings at 22,050 samples a second, one channel for anything with a place, one room sound at a time? | Owner | At the concept's sound proof (one signature sound and one music cue) | Open |
| Are the starting volumes and the three lowering depths right? In particular: every creature's wind-up (a Tell) lowers the music and a hero's own swing (Action) by 4 dB; does that pump, and should music be lowered only by Signature and Critical, or a hero's own act sounds be raised to Tell (a change in 31)? | Owner | In the combat room | Open. A playtest question; the review's Recommended 3 asks it |
| Are rule 14's room-sound values (Wood, Stone hall, Cave, Small room) right to the ear? | Owner | In the combat room, for Stone hall | Open |
| Can the four heroes be told apart by the side they sound from, and is a step of 0.3 between neighbours enough? | Owner | In the combat room | Open |
| Which document holds a place's room sound: 3 World structure and area loading, or 45 Region atmosphere and weather? | Those two documents | When the first is designed | Open |
| Does the cue for the Grave band sound again each time that hero is struck? | 31 Combat presentation and feedback | When it is designed | Answered 2026-12-12 by 31's rule 35: no. It sounds once on entering Grave, and not again within `band_cue_gap`, 4 s, of leaving and re-entering. The cry and the plate say the hero was struck |
| When several heroes are hurt in one frame, how many cries are heard? If cries are dropped (rules 16 and 17), the ear no longer says who was hit in the moment it matters most. | 31 Combat presentation and feedback, which sets `min_gap` and `max_instances` for the voice sets | When it is designed | Answered 2026-12-12 by 31's rule 31 and formula 5: at most two for one strike, those who lost the most, and a hero who falls always speaks. A hero cries at most once in 1.2 s. The plates and the edge mark say who was hit without the ear |
| Should sounds be shown on screen for players who cannot hear them: captions, or a mark for the direction of a tell? Rule 21's announcement and the caption key are ready for it. | 42 Accessibility options | When it is designed | Open |
| What happens when a sound device is plugged in or pulled out while the game plays? Rule 23 and the Edge Cases say what is wanted; the engine has not been measured doing it (ADR-0012, Decision 4 and Validation 23). | Technical director | The first build on real hardware | Open (ruling R98) |
| Should the game use more than two speakers where the machine has them? This document designs for two. | Technical director and owner | Before Alpha | Open |
| Will people in the world speak aloud? It decides how much the Voices group has to carry. | 38 People and conversation | When it is designed | Open |
| Who makes the sounds, and from what? The concept says of sound: "No source identified yet." | Owner, with 37 Music and signature sounds | At the concept's sound proof | Open |
| The systems index first put this system in the Foundation layer, "depends on no game rule". Its row 36 and its Dependency Map now record that it depends on Game flow and Party movement and camera (hard), and softly on Heroes and party and on 3 World structure and area loading, and leave its layer to the next mapping pass. Should its layer change? The design order is not affected: both are written. | Technical director, at the next `/map-systems` pass | Before `/gate-check` for systems design | Answered 2026-12-12 by the mapping pass of that day: yes. The system sits in the Core layer, because it has hard dependencies on 6 Game flow and 2 Party movement and camera |
| No frame-time or memory budget is set for sound. Is 0.5 ms a frame right, and how many recordings may be held in memory at once? | Technical director | Before the first story for this system | Open |
| How is the time from a request to the sound leaving the game measured (AC-29a)? | Technical director | Before the first story for this system | Open. AC-29 tests the same-frame start without it |
| Does any slow moment want its sounds bent with it (the alternative under rule 8)? | 31 Combat presentation and feedback | When it is designed | Answered 2026-12-12 by 31's rule 48: none does. Revised 2026-12-12 by the coordinating agent's ruling on wind-ups: wind-up sounds on the world clock, a creature's or a hero's, follow world speed so a crest lands on its release (rule 8's exception); every other sound keeps real speed |
| System 31 puts the cues that speak for a hero's plate (ready, broken, staggered, the bands, the fall, a condition laid) in the Interface group. One frame can want six of them, against `interface_voices`, 4. Raise it to 6, or move those cues to Effects? | Audio director, with 31 Combat presentation and feedback | Before the sound data is written | Answered 2026-12-12: raised to 6; 31's plate cues stay in Interface. Asked by 31's document (its Interactions) |
| No audio direction document exists. Should one be written before music and signature sounds are designed? | Owner | Before 37 is designed | Open |
| Should there be an option that narrows the gap between loud and quiet for listening at low volume? | Owner and 42 Accessibility options | When 42 is designed | Open |

Decisions made at revision (each: decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule):

- Lowering follows importance, not group: a Tell or above in any group lowers; Interface sounds are never lowered; music is lowered cue by cue (rule 19, formula 5).
- A Critical sound is never refused for lack of a voice; among Critical sounds the oldest is weakest (rule 18).
- A displaced loop fades out, then sleeps; a displaced single sound Ends (rule 18, States and Transitions).
- Rule 18 compares loudness without the player's volume options.
- A request may carry `pitch` (0.5 to 2.0, playback speed, spread on top) and `from` (a start point), each taken only where the definition says it takes it, whoever asks (ruling R59); a sound built of parts is asked for part by part (rule 1a).
- A room sound is one shared echo of three values, `wet_db`, `decay_s` and `damping`, fed at each sound's heard level, with first settings for the five rooms; its tail is dropped on a hold (rule 14).
- Master at step 0 acts as every group at step 0: single sounds refused, loops sleep.
- Waits and gaps count at real speed while their clock runs; a slowed world does not stretch them (rule 6). Withdrawn by ruling R28 below.
- Following the coordinating agent's ruling on wind-ups, as widened: a wind-up sound on the world clock, a creature's tell and crest or a hero's wind-up and crest, follows world speed in a slowed moment and stands still at speed 0; every other sound keeps real speed (rule 8). Its test is now the `follows_world_speed` field (ruling R25 below).
- The held-music cut applies in every Stopped mode, Conversation and Notice included (rule 9).
- A profile out of range is refused under rule 11, not rule 2.
- Rule 21's announcement gives the angle for a Placed sound, the slot for a Slot sound, and "none" for Flat and Party.
- AC-29 and AC-35 are split into a counted criterion and an advisory timed one (AC-29a, AC-35a); AC-34 is deferred until 28 Settings is written.

Decisions made at the cross-document review (each: decided 2026-12-12 at the cross-document review, ruling named; each stands until the owner overrules it):

- A definition states `follows_world_speed` (yes or no; no unless stated). Rule 8 reads it, and that field alone is the test of which world sounds follow world speed; Combat presentation and feedback's rule 46 sets it to yes on the four wind-up names (rules 2 and 8, AC-11; ruling R25).
- A sound's waits, gaps and repeats are counted on its own clock and in no other way, so on the world clock they stretch with a slowed world; "at real speed" is withdrawn (rule 6, AC-11; ruling R28).
- The heroes' voice lines (`voice.<set>.*`) state the interface clock in their definitions; every other Voices sound stays on the world clock. A hero's line asked for while the world is stopped is not refused under rule 7 (rules 3 and 7, AC-10; ruling R29).
- Rule 8's reason for not bending most sounds is rewritten against the slowed moments that exist: 0.10, 0.30 and 0.40 s (Combat presentation and feedback, rule 48), under `slow_max_duration` 1.0 s. No rule changes (ruling R41).

Decisions made after the second review (each: decided 2026-12-12 after the second review, ruling named; each stands until the owner overrules it):

- A definition may leave out its limits and its spreads. A missing `max_instances` is `default_max_instances`, 4 (safe range 1 to 8); a missing `min_gap` is `default_min_gap`, 0.05 s (safe range 0 to 0.5 s); a missing spread is none. Combat presentation and feedback's "Sound's defaults hold" now names these (rules 2 and 16, Tuning Knobs, AC-19; ruling R58).
- Whether a request may set `pitch` and `from` is set by the definition, not by who asks: a definition says whether it takes each, and the default is no. A request that sets one on a definition that does not take it is played without it and reported once for that name. There is no owner field and no asker (rules 1a and 2, AC-18a; ruling R59).

Decisions made after the second cross-document run (each: decided 2026-12-12 after the second cross-document run, ruling named; each stands until the owner overrules it):

- A gap counts by name, not by who asks, so a cue that each of several askers is promised states `min_gap` 0 and its asker limits it: Combat presentation and feedback for the cues it limits per hero (its rule 46), the HUD for its tick (its rule 38). No value of this document changes (rule 16; ruling R70).

Decisions made after the closing check (each: decided 2026-12-12 after the closing check, ruling named; each stands until the owner overrules it):

- A sound lowers the rest only while its loudness at the ear, before any lowering and before the player's sliders, is at or above `duck_gain_floor`, 0.05 (safe range 0.02 to 0.2). This answers the closing check's Recommended item on formula 5, a far, faint Tell lowering the mix (rule 19, formula 5, Edge Cases, Tuning Knobs, AC-21a; ruling R85).
