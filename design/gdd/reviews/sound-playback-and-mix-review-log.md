# Review Log: Sound Playback and Mix

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 6 | Recommended: 11
Summary: The document is complete (8/8 sections), unusually careful, and its formulas hold at their boundaries. Six defects would make two programmers build different things: rule 19 and formula 5 disagree with each other and with system 31 about which sounds lower the mix (Interface-group Tells and the Critical hero fall lower nothing as written); rule 18 contradicts its own Critical edge case and AC-06; the state table and rule 18 disagree on what happens to a displaced loop; a request's pitch, which system 31 depends on, is undefined; the room sound has no stated effect; and AC-29 cannot be passed.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules 19 / Formula 5 / 31's rule 46: Interface sounds "lower nothing", yet 31 puts `hero.fall` (Critical) and every plate Tell in Interface; formula 5's target set (whole Music group) disagrees with rule 19 and AC-21 (per cue)
- [BLOCKING] Core Rules 18 / Edge Cases / AC-06: a Critical sound replaces "the oldest Critical" (Edge, AC-06) but rule 18 compares by importance then loudness and would refuse a quieter equal
- [BLOCKING] States and Transitions / rule 18: a displaced loop is "Fading out" (rule 18, row "Playing to Fading out") and "Sleeping" (row "Playing to Sleeping") at once
- [BLOCKING] Core Rules 1, 2, 15 / 31's formula 7: a request has no pitch (or other parameter), but 31 asks for sounds "at pitch" 0.60 to 1.00 and plays one ready cue at four pitches
- [BLOCKING] Core Rules 14 / Visual/Audio assets: "room sound" colours sounds, but what a room sound is made of, its parameters, knobs and test are not stated
- [BLOCKING] Acceptance Criteria AC-29: states that "until it is settled this criterion cannot be passed"; no way to measure 50 ms
- [RECOMMENDED] Acceptance Criteria AC-34 and AC-35: depend on an unwritten system and an undefined "test machine"
- [RECOMMENDED] Dependencies, Game flow: this document says Hard, Game flow's document says Soft
- [RECOMMENDED] Core Rules 19 / Formula 5 / Player Fantasy: a Tell ducks a hero's own act sound and the music at every creature wind-up
- [RECOMMENDED] Core Rules 18 / Formula 6: loudness comparison includes the player's volume options
- [RECOMMENDED] States and Transitions / Edge Cases: Master at step 0 has no stated state
- [RECOMMENDED] Core Rules 6 and 16 / Game flow rule 7: waits and gaps "on its clock" under a slowed world
- [RECOMMENDED] Core Rules 9: the held-music cut applies in every Stopped mode, including Conversation, Rest, Crossing and Notice
- [RECOMMENDED] Formula 3 / Core Rules 11 / AC-15: a profile whose `far` is under `near` + 1 m is "not added (rule 2)", but rule 2 covers definitions, not profiles
- [RECOMMENDED] Core Rules 21: "direction from the view" for a Slot sound
- [RECOMMENDED] Acceptance Criteria: AC-08 contradicts itself; AC-17, AC-22, AC-26 have gaps; several rules have no criterion
- [RECOMMENDED] Other documents: Heroes and party's Dependencies omits 36; the systems index still gives 36 no dependencies

Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/art/art-bible.md dbf7926c6650b6a822d746eb9a88c70e558c3482
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd

### Full report

## Design Review: Sound Playback and Mix
Specialists consulted: none (lean mode, one independent reviewer; the game-design, systems and QA checks were applied by the reviewer)
Re-review: No — first review (no prior log existed; the freshness check printed `RECEIPT: NONE`)

Line numbers are those of `design/gdd/sound-playback-and-mix.md` at hash f9792de3. The whole file was read, every section and table, in ranges. The Creative Director header's concerns (1) to (3) were read; (1) is now answered in Open Questions (see Nice-to-Have), (2) is the owner's to hear, and (3) was corrected in Player Fantasy and is not re-raised.

### Completeness: 8/8 sections present (all REQUIRED at workflow `full`)
`gdd-structure-check.sh` printed PRESENT for Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs and Acceptance Criteria, with nothing ABSENT and nothing PLACEHOLDER. All were read; none is an empty heading. Formulas carry variables, ranges and worked examples; Tuning Knobs carry safe ranges and effects.

### Dependency Graph
Declared and referenced systems, checked against `design/gdd/`:
- ✓ game-flow.md (6): exists
- ✓ heroes-and-party.md (7): exists
- ✓ party-movement-and-camera.md (2): exists
- ✓ combat-presentation-and-feedback.md (31): exists
- ✓ hud.md (30): exists
- ✓ interface-foundation.md (29): exists
- ✓ input-and-bindings.md (1): exists
- ✓ systems-index.md, game-concept.md, `design/art/art-bible.md`, `docs/engine-reference/godot/modules/audio.md`: exist
- ✗ 3 World structure and area loading, 26 World state, 27 Save and load, 28 Settings, 35 Title and system menus, 37 Music and signature sounds, 38 People and conversation, 39 Staged entrances, 42 Accessibility options, 45 Region atmosphere and weather: NOT FOUND (not yet written). The document says so for each ("not yet written", "would depend"), and 28, 37 and 45 are Hard dependents, so their documents will have to name this one.
- Bidirectional check: 6, 2, 31, 30 and 29 name this system. Game flow says Soft where this document says Hard (Recommended 2). Heroes and party's Dependencies table does not list 36 (Recommended 11). The systems index lists none of 6, 2, 7, 29 as 36's dependencies (Recommended 11; the document already raises the layer question in Open Questions).

### Registry Values
Searched the document, case-insensitive with `_` as `[_ ]`, for: `slider_gain, slot_pan, volume_steps, max_voices, party_size, level_in_force, party_pan_width, critical_reserve, cries_per_blow, cry_gap, band_cue_gap, interface_voices`. 41 lines printed; every one was checked. The registry lists four entries this document owns (`slider_gain`, `slot_pan`, `volume_steps`, `max_voices`) and references `party_size` and `level_in_force`.
- `slider_gain`: expression, range 0 to 1 and the five options match (line 479-480).
- `slot_pan`: expression matches; output range -0.75 to 0.75 matches (line 513); the -0.45, -0.15, 0.15, 0.45 example matches the registry's note.
- `volume_steps` 10 and `max_voices` 32, safe range 16 to 64, `critical_reserve` 4: all match (lines 824-825, 867).
- `party_size` 4 (line 510): matches. `cry_gap` 1.2 s, `cries_per_blow` 2 and `band_cue_gap` 4 s, restated in Open Questions (lines 1242-1243): match.
No conflict. Not an error: `critical_reserve`, `interface_voices`, `held_music_cut`, the three `duck_depth` values, `output_ceiling` and `pan_width` are owned here and are not in the registry; system 31 and others plan against `interface_voices` and `critical_reserve`, so they are candidates for registration.

### Required Before Implementation

1. **Which sounds lower the mix: rule 19, formula 5 and system 31 disagree.** Core Rules 19 (lines 322-333), Formula 5 (lines 581-614), and `combat-presentation-and-feedback.md` rules 36 and 46.
   - (a) Rule 19 says "Interface sounds are never lowered and lower nothing" (line 332). System 31's rule 46 puts `hero.fall` (Critical), `hero.stagger`, `hero.break`, `hero.ready.1-4`, `hero.band_grave` and `hero.rise` (all Tell) in the Interface group, and its rule 36 says of `hero.fall`: "Sound lowers everything ordinary under it." Under rule 19 as written that cue lowers nothing, and Game Feel's Impact Moment "A Critical sound ... Everything ordinary dips by 10 dB" (line 949) never happens for the hero's fall. Formula 5's trigger set ("sounds `s` that are Playing, not blocked, and of importance 3 or more", line 585) does not exclude Interface, so the formula and the rule give opposite answers.
   - (b) Formula 5 applies the lowering "to the Music group" (line 589), as a whole. Rule 19 (line 330) and AC-21 (line 1151) lower a music cue "like a Detail sound unless system 37 gives it a higher importance" and say a Signature music cue "is not lowered by a Tell". Rule 9's cut is a group-level change; rule 19's is per cue. Neither states whether a Signature-importance music cue also lowers the rest (formula 5 would say yes, by importance 4, and then would lower the cue itself).
   - Fix: in rule 19 and formula 5, state the trigger set and the target set once, as two lists. Recommended: Trigger = any Playing, unblocked sound of importance 3 or more in any group except Music-group cues of rule 9's cut. An Interface sound of importance Tell or above does lower; an Interface sound is still never lowered. Target = a sound of importance 1 or 2 in Ambience, Effects or Voices, and a Music cue of importance 1 or 2 (per cue, not the group). Add an AC to AC-21: an Interface Critical test sound lowers a Detail Effects test sound by 10 dB. If the owner prefers Interface to stay silent for ducking, the alternative is a change in system 31 (move `hero.fall` and the Tells to Effects) and a line in rule 19 saying so; do not leave both.

2. **A Critical sound's replacement rule is stated two ways.** Core Rules 18 (lines 309-318) against Edge Cases (lines 720-722) and AC-06 (lines 1066-1070).
   - Rule 18 picks the weakest sound as "lowest importance, then the quietest at that moment, then the oldest" and starts the new sound only if it is "more important, or equally important and louder". Edge Cases says "the oldest Critical sound is replaced. A Critical sound is never refused for lack of a voice", and AC-06 expects "the older of the two is Fading out". With two Criticals playing at different loudness, rule 18 picks the quieter one, not the older, and would refuse a third that is quieter than both.
   - Fix: add to rule 18: "A Critical sound is never refused for lack of a voice. If none is free it replaces the weakest sound by the order above; among Critical sounds the oldest is weakest, whatever their loudness." Leave AC-06 as it is and add the case of a new Critical quieter than both.

3. **A loop displaced under rule 18 has two outcomes.** Core Rules 18 (lines 315-318) against States and Transitions (lines 431 and 433).
   - Rule 18: "the weakest fades out over `steal_fade` and the new one starts." The table has "Playing to Sleeping ... A loop: ... it is the weakest in rule 18" and, separately, "Playing to Fading out ... It is replaced under rules 16, 17 or 18". A displaced torch loop is either Fading out then Ended (and never returns) or Sleeping (and retries every `recheck_time`).
   - Fix: say in rule 18 and in the table: "A single sound that is displaced fades out and Ends. A loop that is displaced fades out over `steal_fade` and then Sleeps, and is tried again by `recheck_time`." Check the Sleeping state's "Uses a voice: No" against the fade's voice use (Fading out uses a voice for the fade, line 420).

4. **A request cannot carry a pitch, but system 31 asks for one.** Core Rules 1 and 2 (lines 137-160), 15 (lines 289-293) against `combat-presentation-and-feedback.md` formula 7 (`rank_pitch`, 0.60 to 1.00, "the pitch at which a shared sound is asked for"; registry `windup_sound_parts` and its rule on "1 ready cue played at four pitches" with `ready_steps`).
   - Rule 1 says a system "asks for a sound by that name and, where it applies, its source". Rule 2's only pitch field is a random "pitch spread", 0 to 2 semitones (line 850). A multiplier of 0.60 is about -8.9 semitones. Nothing says a request may set the pitch, in what unit, whether the random spread is added on top, or whether it is allowed under rule 25 ("Nothing models ... the shift in pitch of a moving source" does not forbid it). 31 is a Hard dependent and cannot be built without this.
   - Fix: add to rule 1 the optional request fields this system accepts (at least `pitch` as a playback-rate multiplier, 0.5 to 2.0, default 1, applied before the random spread), and their effect on rules 15 and 25, and add one line to AC-18 or a new AC that a request at pitch 0.6 plays at that rate. If 31 needs more (how its three-part wind-up of its rule 11 is sequenced and cut "at any length"), state it here or say plainly that 31 asks for three sounds in turn.

5. **The room sound has no stated effect.** Core Rules 14 (lines 282-287), 25 (line 385), Visual/Audio assets (line 912), AC-17 (lines 1124-1128).
   - "One room sound is in force at a time ... It colours every sound whose group takes room sound." Nothing says what colours it: a reverb send, an echo, a filter, an impulse recording; what a "Wood", "Cave" or "Stone hall" entry contains; or how strong it is. The asset table asks for two room sounds "to be made" without saying what the artefact is, and Tuning Knobs has only `room_change_time`. AC-17 only checks that "the room sound in force has changed", and the listening half has no pass condition. Two programmers will build different things, and a designer cannot author the list the rule calls "data".
   - Fix: state a room sound as a record of a small, fixed set of fields on one shared reverb send (for example `wet_db`, `decay_s`, `predelay_ms`, `damping`), give Open air all-zero (no send), give starting values for Stone hall as a first setting, add `wet_db` ranges to Tuning Knobs, and add an AC that a placed test sound in Stone hall has a nonzero send at the stated `wet_db`, an Interface sound and a Music sound have none, and the send moves between rooms over `room_change_time`. If the engine's ability to do this is the open question, say so in the existing engine-feasibility row of Open Questions (line 1237 already lists "room sound" as NOT SOURCEABLE).

6. **AC-29 cannot be passed or failed.** Acceptance Criteria (lines 1187-1190), Game Feel (line 936), Open Questions (line 1250).
   - "**THEN** it leaves the game within 50 ms. How this is measured is open ...; until it is settled this criterion cannot be passed." Rule 27 ("A sound asked for in a frame starts with that frame") is therefore left with no usable test, and the 50 ms figure and "test machine at 60 frames a second" have no definition.
   - Fix: split it. (i) Logic: "WHEN a sound is asked for in frame N, THEN the stand-in device records the start of that sound in frame N (zero frames later)." This tests rule 27 and needs no hardware. (ii) Integration, advisory until the technical director settles the measurement: the time from the play call to the device's output, with the method named in the AC once the architecture decision record (ADR) is written. Keep the 50 ms as the target of (ii) only.

### Recommended Revisions

1. **Two criteria wait on things that do not exist (AC-34, AC-35).** AC-34 needs 28 Settings (Not Started) and AC-35 needs "the test machine" and a 0.5 ms budget that the document says is only "this document's proposal". Mark AC-34 as deferred until 28 is written, and define the test machine (or say "the machine the game is tuned for" as 31's rule 47 does) in AC-29 and AC-35.
2. **Game flow: Hard here, Soft there.** Dependencies line 790 says "Hard. Rules 6 to 9 need its announcements and its three clocks". `game-flow.md` line 656 lists 36 as "Soft. Each hears the announcements", and the document says (line 805) that none of the three documents needs a change. Either change this row to match, or ask Game flow to change its row to Hard. Quick reference at line 20 says Key deps: Game flow.
3. **Ducking and the Player Fantasy.** Formula 5's own reason is that "tells are frequent" (line 612). Rule 19 lowers every Action sound, and in 31's rule 46 a hero's own `act.<look>.windup` and `release` are Action and Slot-placed, so a creature's wind-up lowers the sound of the hero's swing by 4 dB, and every Tell lowers the music, at `duck_attack` 0.05 s and `duck_release` 0.4 s. That works against Pillar 4's "timing by ear" and the Game Feel criterion "No tester reports the music or background rising and sinking". Consider: music lowered only by Signature and Critical, and a hero's own act sounds at Tell importance or exempt (the latter is a change in 31). Mark it a playtest question if the owner wants to hear it first.
4. **Rule 18 compares loudness through the player's sliders.** Line 647: "Rule 18 compares sounds by this value", and formula 6 includes `slider_gain(group)`. A player who turns Voices down lowers every voice line's standing against equal-importance blows. Compare on the value without the two `slider_gain` terms.
5. **Master at step 0.** The state table (line 425) refuses a single sound "in a group at step 0" and Edge Cases (line 737) says "nothing is heard. The game plays the same". Say whether Master at 0 refuses, sleeps, or plays at zero gain. The answer changes voices used and AC-23's "Master at step 0".
6. **Clocks under a slowed world.** Rule 6 measures waits, gaps and repeats on the sound's clock; Game flow rule 5 and formula 3 slow the world clock. A world sound's `min_gap` therefore stretches in a slowed moment while its playback does not (rule 8). State which (recommended: gaps and waits unscaled by world speed) and add it to AC-11.
7. **The held-music cut covers every Stopped mode.** Rule 9 excepts only Boot, Loading and Title. Conversation, Rest, Crossing, Hero menus, Map and Notice are Stopped in Game flow's mode table (its Core Rules, rule 11), so music steps back by 6 dB during a conversation, a crossing and a notice. This may be intended; the Overview says "a held world is heard as: the world is silent and the music steps back". Confirm it for Conversation and Notice, or let the mode's data state it.
8. **Profile validity.** Formula 3 and AC-15 say a profile with `far` under `near` + 1 m "is not added (rule 2)", but rule 2 covers definitions. Add profile validation to rule 11 (or Edge Cases, Data faults).
9. **Rule 21's "direction" for a Slot sound.** The announcement carries "its direction from the view (or 'none' when it is not placed)". A Slot sound is not Placed but leans by `slot_pan`. State: direction = none, plus the slot, or the pan. Without it, system 30 and 42 build different marks.
10. **Acceptance Criteria gaps.** AC-08 (lines 1076-1078) says both sounds are "Playing" in the GIVEN and the performer's Playing and the other "Held" in the THEN: restate it as GIVEN both Playing, WHEN the Staged mode is entered. AC-06 omits `critical_reserve` (the default 4 is above `max_voices` 2 and triggers the clamp of line 757). AC-17's listening half has no pass condition. AC-22 checks "Tell or Critical" and should read "Tell or above" (rule 20), and "nothing happening for 60 s" needs a definition. AC-26 plays "32 test sounds at +6 dB" but only 28 can be non-Critical at the starting values (4 reserved), so state their importance. No criterion tests: `interface_voices` (rule 18), a device appearing or lost in play (rule 23), Master at 0, Party placement (rule 10), rule 5's sample sounds, or the `output_mode` change taking effect at once.
11. **Other documents.** (a) `heroes-and-party.md` Dependencies (lines 830-862) does not list 36, though its Visual/Audio table (line 990) makes its request to 36 and this document depends on it softly for slot and `party_size`: add "36 Sound playback and mix: It depends on this. Soft." (b) `systems-index.md`: row 36 says "—" for dependencies and line 404 says "depends on no game rule"; add 6 (Hard), 2 (Hard), 7 (Soft), 29 (Soft, the kit's cues) and the layer question this document raises in Open Questions. (c) system 31's rule 46 and rule 36: whichever way finding 1 is settled, bring them into line.

### Specialist Disagreements
None. Lean mode ran no specialists. The three standing checks are reported under Senior Verdict.

### Nice-to-Have
- The Creative Director header (line 8) still lists concern (1) "stay in Open Questions"; that question is now answered by 31's rules 31 and formula 5 (line 1243). Update the header.
- Formula 6 states "between 0.05 and 1 in ordinary play" (line 634) with no derivation; either derive it or drop it.
- Formula 4's clamp is a no-op at `pan_width` at most 1; harmless, but it cannot be tested.
- A loop at the edge of `far` can sleep and wake repeatedly as the listener hovers there; the gain is near 0 at that point so it is inaudible, but a `far` hysteresis (wake at 0.95 of `far`) would stop thrash in the voice-count work.
- `held_music_cut` and `duck_depth` together reach -36 dB for Music (line 861); give them a combined floor if silence under a Tell is unwanted.
- Boilerplate "The X formula is defined as:" openings could go.
- Register `critical_reserve`, `interface_voices`, the duck depths, `held_music_cut`, `output_ceiling` and `pan_width` in `design/registry/entities.yaml`.

### Senior Verdict [reviewer, lean mode]
Game-design check: the design delivers its Player Fantasy for the ear it describes. A tell is heard over ordinary noise (rule 19, Tells never lowered), a world sound leans to where it is (formulas 3 and 4), a hero's sound leans to that hero's plate (formula 2: -0.45 to 0.45, matching the registry), nothing is carried by sound alone (rules 20 and 21, visible equivalents named in 31's list), and a held world is silent and loses nothing (rules 6 and 26). The promise "you know whose hand it was" is weakest at the edges the document already names: Mono, and two speakers that cannot tell front from back (formula 4 says so and defers direction to the visible equivalent, which 31's edge mark carries). Two things undercut the promise as written: finding 1 removes the dip that gives a hero's fall "the moment to itself", and Recommended 3 means a hero's own swing is the quietest thing in a busy fight. Neither is a reason to change the fantasy; both are cheap to fix on paper.

Systems check, boundary values: formula 1 holds at steps 0, 1, 10, 12 and -1 and at `slider_range_db` 20 and 60 (0.126, 0.0020 as stated). Formula 2 holds at width 0 and 1 and gives the registry's values. Formula 3 holds at d = 0, inside `near`, at `far`, beyond `far`, at `falloff_power` 1 and 3, and refuses `far` under `near` + 1 m (no division by zero, but see Recommended 8). Formula 4 gives 0 at 0 and 180 degrees, so front and back are not told apart: stated and handled. Formula 5 has no degenerate output (depth 0 turns it off; ten tells stay at -4 dB), but see finding 1(b) for its target set. Formula 6 reaches 2.82 at +6 and +3 dB with no cuts and is held by the limiter; the all-cuts floor is under 0.001. No formula goes negative, divides by zero or loops on itself inside its stated ranges. The worked examples were recomputed: 0.5625, 0.25, 0.398, 0.0158, 0.42 and 0.17 are correct.

QA check: of 35 criteria, 29 are independently testable as written. Not testable: AC-29 (finding 6). Not testable today because of another system: AC-34 (Recommended 1). Weak or contradictory wording: AC-08, AC-17 (listening half), AC-22, AC-26 (Recommended 10). Game Feel criteria are playtest questions and say so; "at least three times in four" has no tester count.

Verdict reasoning: no section is missing and the structure is sound, so this is not a major revision. Six items would stop or split a programmer, all of them are short edits in this document (item 1 may also move a line in system 31), so the verdict is NEEDS REVISION.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Cross-cutting foundation system: 6 formulas, 27 rules, 8 ranked dependents and about 10 soft ones, and at least one ADR (engine feasibility for holding sounds, three clocks, room send, limiter and test-readable levels: Open Questions line 1237), probably a second for the request and definition format.

### Verdict: NEEDS REVISION


## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 2 | Recommended: 9
Summary: A strong second revision. All six blocking items of the first review are answered (ducking by class, the Critical replacement rule, the displaced loop, request `pitch` and `from`, the room sound as three values, and AC-29 split in two), and no formula goes degenerate inside its stated ranges. Two gaps remain that would make two programmers build different things: a definition's limits (`max_instances`, `min_gap`) are required fields with no stated default, while Combat presentation's 142-name list leaves them blank and says "Sound's defaults hold"; and "the system that owns the definition" may set `pitch` and `from`, but a definition has no owner field and a request does not say who asks, so AC-18a's last clause cannot be built or tested.
Prior verdict resolved: Yes (6 of 6)
Findings:
- [BLOCKING] Core Rules 2 and 16 / Combat presentation rule 46: a definition must state its limits, yet no default exists, and 31 relies on "Sound's defaults"
- [BLOCKING] Core Rules 1a and 2 / AC-18a: "only the system that owns the definition may set" `pitch` and `from`, but no owner field or asker is defined
- [RECOMMENDED] Formula 5: a Tell near its `far` edge is nearly inaudible yet lowers the whole mix by its full depth
- [RECOMMENDED] Core Rules 18 / Combat presentation rule 46: the only Critical name (`hero.fall`) is in Interface, so `critical_reserve` is idle in the first room
- [RECOMMENDED] Core Rules 14: Open air's `decay_s` and `damping` are "—" and nothing says what moves to or from them
- [RECOMMENDED] Core Rules 14 / rule 3: the echo falls silent in a Stopped level, but interface-clock Voices lines (Defeat) feed it
- [RECOMMENDED] Dependencies: no row for 1 Input and bindings, a written document (ruling R15)
- [RECOMMENDED] Core Rules 11, 18 / States: `recheck_time` is counted on no stated clock
- [RECOMMENDED] Core Rules 18: whether `critical_reserve` applies inside `interface_voices` is not stated
- [RECOMMENDED] Acceptance Criteria: no criterion for the sample sound's `min_gap` (UI Requirements); AC-17 "is off after it" is vague; Game Feel "three times in four" names no tester count
- [RECOMMENDED] Header line 8: still says "no separate reviewer has read this document"
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1

### Full report (second review)

## Design Review: Sound Playback and Mix
Specialists consulted: none (lean mode, one independent reviewer; the game-design, systems and QA checks were applied by the reviewer)
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

Line numbers are those of `design/gdd/sound-playback-and-mix.md` at hash 2ec50f9e (1501 lines). The freshness check was not needed to decide: the document, the registry and the rulings file all changed since the first entry. The whole file was read in ranges, every section and table. Game flow, Combat presentation (rules 11, 12, 46), Party movement, Heroes and party, HUD, Interface foundation, the roster and the systems index were read by grep and by the sections named. The concept's pillars were taken from the quotations in this document and were not re-read in the concept; the concept is stamped because the document cites it, not because it was read in full. The decisions marked as the owner's (the instruction quoted at lines 55-61) were not reviewed.

### Completeness: 8/8 sections present (all REQUIRED at workflow `full`)
`gdd-structure-check.sh` printed PRESENT for all eight (Detailed Rules as `## Detailed Design`); nothing ABSENT or PLACEHOLDER. None is an empty heading.

### Dependency Graph
- ✓ game-flow.md (6), heroes-and-party.md (7), party-movement-and-camera.md (2), combat-presentation-and-feedback.md (31), hud.md (30), interface-foundation.md (29), creature-roster-and-threat-reading.md (13): exist. Hero actions (8), Hits (9), Conditions (10), Creature behaviour (12), Input and bindings (1) also exist and are named.
- ✗ 3, 26, 27, 28, 35, 37, 38, 39, 42, 45: not yet written; the document says so each time.
- Bidirectional: Game flow now says Hard in return (its Dependencies, line 817), which answers the first review's Recommended 2. Heroes and party lists 36 (line 914), the index row for 36 lists 6, 2, 7 (soft) and 3 (soft), and 2, 13, 28, 29, 30, 31, 37, 45 list 36. Missing: this document has no Dependencies row for 1 Input and bindings, though it is written and is named in Interactions (Recommended 7); 1's own document does not list 36.

### Registry Values
Searched for `slider_gain, slot_pan, volume_steps, max_voices, critical_reserve, interface_voices, request_pitch, party_size, party_pan_width, level_in_force, cry_gap, cries_per_blow, band_cue_gap` and the knob names; 100 lines printed, all checked. No conflict: `volume_steps` 10, `max_voices` 32 (16 to 64), `critical_reserve` 4 (2 to 8), `interface_voices` 6 (2 to 8), `request_pitch` 1 (range 0.5 to 2.0), `slider_gain` expression and `slot_pan` expression and range (-0.75 to 0.75) all match lines 592, 616, 625, 824-825 and the knob table. The registry now holds the entries the first review asked for.

### First review's blocking items
| # | First review's item | Status |
|---|---|---|
| 1 | Which sounds lower the mix: rule 19, formula 5 and 31 disagree | ANSWERED. Rule 19 (lines 419-440) gives two lists, "who lowers" (Tell or above in any group) and "who is lowered" (Action or Detail in Ambience, Effects, Voices, and music cue by cue); formula 5 (697-703) uses the same trigger and target sets; AC-21 (1343-1354) tests an Interface Critical and an Interface Tell. Matches ruling R9 and 31's rule 46 (line 883). |
| 2 | A Critical sound's replacement rule stated two ways | ANSWERED. Rule 18 bullet at lines 409-411 ("never refused ... among Critical sounds the oldest is the weakest"); Edge Cases 842-844 and AC-06 agree, including the quieter fourth sound. |
| 3 | A displaced loop has two outcomes | ANSWERED. Rule 18 lines 412-414 and the state table rows 544-546: a displaced loop fades out, then Sleeps; a displaced single sound Ends. AC-06 tests both. |
| 4 | A request cannot carry a pitch | ANSWERED. Rule 1a (143-166) adds `pitch` (0.5 to 2.0, multiplier) and `from`, with the spread on top; AC-18a tests it; registered as `request_pitch`; matches 31's rules 11 and 12 and ruling R23. (The question of who may set them is a new item, Blocking 2.) |
| 5 | The room sound has no stated effect | ANSWERED. Rule 14 (342-374): one shared echo, three values, a table of five rooms, first settings, behaviour on change and on a hold; Tuning Knobs line 981; AC-17 tests the values, the feeding and the hold, and names the listening half as not a pass condition. |
| 6 | AC-29 cannot be passed or failed | ANSWERED. AC-29 (1395-1397) tests the same-frame start on the stand-in device; AC-29a (1398-1403) holds the 50 ms and is marked ADVISORY under ruling R14. |

Prior verdict resolved: 6 of 6.

### Required Before Implementation

1. **A definition's limits have no stated default, and 31 relies on one.** Core Rules 2 (line 184, "its **limits**: `max_instances` and `min_gap`"), rule 2's own fault rule (lines 189-191, "A definition with a missing field ... is not added"), rule 16 (383-391), Tuning Knobs (988-989, ranges only), and Combat presentation rule 46 (its lines 818-819, "where none is given, Sound's defaults hold", and 879-882, "The definition carries Sound's defaults for those fields"; about half of its 142 rows have an empty Limits cell).
   - Rule 2 makes limits a required field and refuses a definition without one. This document states a range for each (1 to 8, 0 to 2 s) and no default anywhere. So either all 142 definitions of system 31 with a blank cell are refused at start-up, or each programmer picks a default. Rule 16's example "twenty hits in one frame are heard as one hit" also needs a nonzero default `min_gap` for that to be true of a definition that says nothing.
   - Fix: in rule 2, say limits, pitch spread and level spread are optional and give their defaults in Tuning Knobs, for example `max_instances` 4, `min_gap` 0.05 s, pitch spread 0 and level spread 0, as data. State that a definition that names no limits has the defaults, and add one clause to AC-02 or AC-19 (a test sound with no limits behaves as `max_instances` 4 and `min_gap` 0.05 s). The numbers are the owner's to hear; what is blocking is that one exists. No change is needed in 31 beyond keeping its sentence.

2. **"The system that owns the definition" cannot be told from any other asker.** Core Rules 1a (lines 143-147: "Only the system that owns the definition may set them. If another system sets either, the sound plays as if it had not, and the request is reported"), rule 2's field list (168-187, no owner field), rule 1 (137-142, a request carries a name and a source), AC-18a (1329-1330).
   - Nothing says how a request names who is asking, and a definition does not record its owner. The registry's `request_pitch` note repeats "Set only by the definition's owner". The final clause of AC-18a ("WHEN a system that does not own the definition sets `pitch`, THEN the request is played at `pitch` 1 and reported") has no way to be built or tested, and two programmers will either skip the check or invent different identities.
   - Fix: add `owner` (the number of the system whose list holds the definition) to rule 2's list, and add `asker` (the system's number) to rule 1's list of what a request carries, with the rule that a request whose `asker` differs from the definition's `owner` has its `pitch` and `from` ignored and is reported once. Or, if the owner would rather not police it, delete the restriction and the last clause of AC-18a and say that the asker is trusted. Either is a one-line decision; leaving it open is what blocks.

### Recommended Revisions

1. **Formula 5: a far, faint Tell lowers the whole mix at full depth.** Lines 697-699 ("the sounds `s` that are Playing, not blocked, and of importance 3 or more"). A Medium Tell at 29 m has `distance_gain` about 0.0001 and is not heard, yet it lowers every Action and Detail sound by 4 dB, and with Effects at step 1 (-36 dB) the same. The ear hears the mix dip for nothing, against the Game Feel line "No tester reports the music or background rising and sinking" (1114). Fix: a sound lowers only when its `voice_gain` without `duck_db`, as in rule 18, is at or above a floor (data, for example 0.05), and add the case to AC-21.
2. **`critical_reserve` is idle in the first room.** Rule 18 (397-399) keeps 4 of 32 voices for Critical sounds in Ambience, Effects and Voices; the only Critical name in 31's list is `hero.fall` and it is in Interface (its line 848). So 28 voices are all the first room can use. Either say so in rule 18 and Open Questions, or let the reserve cover Interface too (see 9).
3. **Room sound to and from Open air.** Lines 363 and 371: Open air's `decay_s` and `damping` are "—" and "`wet_db` moves from or to −60 dB", but nothing says what `decay_s` and `damping` do while it moves. Say they take the other room's values at once (the echo is inaudible at -60 dB).
4. **The echo in a Stopped level.** Lines 372-374: the echo falls silent and "comes back as the sounds that feed it do". Heroes' voice lines stand on the interface clock (rule 3) and feed the echo during Defeat, in a Stopped or Staged level. Say whether an interface-clock Voices sound feeds the echo while the level is Stopped.
5. **Dependencies row for 1 Input and bindings** (lines 911-934, ruling R15: "give each written dependency its row"). Add: "1 Input and bindings, neither depends on the other; its cues are Interface sounds asked for by the screens". Input and bindings' own Dependencies may then say the same.
6. **`recheck_time` has no clock.** Rules 11, 12 and 18 and the state table (543) say "tried every `recheck_time`". Name the clock (the interface clock is simplest, so a held world still wakes loops).
7. **Rule 18 inside Interface.** Line 416-417: "Interface sounds have `interface_voices` of their own, by the same rule, Critical included". Say that no reserve is kept there.
8. **Acceptance Criteria gaps.** The UI rule that a sample "obeys its `min_gap`" (1136) and "a change to a volume is heard at once" have no criterion; AC-17 "and is off after it" (1311) does not say what "off" reads; Feel criteria "at least three times in four" (1108) name no tester count.
9. **Header line 8.** "no separate reviewer has read this document" is no longer true; update after revision.

### Specialist Disagreements
None. Lean mode ran no specialists.

### Nice-to-Have
- Player Fantasy (84-90) hears a creature "where nothing is in view"; the visible equivalent named for creature Tells is "the wind-up pose" (31, line 853), which is not on screen when the creature is out of view. The announcement of rule 21 carries the angle, but nothing in 30 or 31 uses it for an out-of-view Tell. Worth a line in 31 or 42.
- Open-question row 1462 now carries the first review's Recommended 3 as a playtest question; fine, but Formula 5's floor (Recommended 1) would also help it.
- Register `held_music_cut`, the three `duck_depth` values, `output_ceiling` and `pan_width` in the registry, as the first review asked.

### Senior Verdict [reviewer, lean mode]
Game-design check: the design now delivers "you hear it before you see it, and you know whose hand it was". A Tell is never lowered and lowers the rest (rule 19), a hero's sound leans to that hero's plate (formula 2, -0.45 to 0.45), a hero's fall lowers the room by 10 dB even from the Interface group, a held world is silent and loses nothing (rules 6 and 26), and the music steps back only in Stopped modes (Game flow's levels are Running, Staged, Stopped; Entrance and Defeat are Staged and do not cut the music, which is consistent with rule 9). The weak edges are the ones the document names itself (Mono, front against back).

Systems check, boundary values. Formula 1 holds at steps 0, 1, 5, 8, 10, 12 and -1 and at `slider_range_db` 20 and 60. Formula 2 holds at width 0 and 1 (-0.75 to 0.75). Formula 3 holds at d = 0, `near`, `far`, beyond, and at `falloff_power` 1 and 3, and refuses `far` under `near` + 1 m. Formula 4 holds at 0°, 90°, 180°, and at the listener's position (pan 0). Formula 5 holds at no sounds (0), ten Tells (-4, not -40) and depth 0; its one weak point is the inaudible Tell (Recommended 1). Formula 6 reaches 2.82 at +6 dB and +3 dB (10^(9/20) = 2.818) and is held by the limiter; with every cut at its deepest it is under 0.001. The worked examples were recomputed: 0.398, 0.0158, 0.1, 0.5625, 0.25, 0.42 and 0.17 are correct, and the AC tolerance of 0.005 covers AC-32's rounding. The rule 18 table reads correctly at the new boundary (a loop displaced, a Critical among Criticals). No formula divides by zero, goes negative or loops on itself inside its stated ranges.

QA check: 40 criteria. Independently testable as written: all but the last clause of AC-18a (Blocking 2). Weak: AC-17's "off after it", AC-26 needs the stand-in to read the mix level, which Open Questions row 1 lists as not yet sourced (it is an Integration criterion and says so). Feel criteria are playtest questions and say so. AC-29a, AC-35a are ADVISORY under ruling R14 beside AC-29 and AC-35, which can be passed today; AC-34 is DEFERRED until 28 is written. Rules 1 to 27 and formulas 1 to 6 each have a criterion, except for the UI sample rule (Recommended 8).

Verdict reasoning: no section is missing, none of the first review's six blocking items remains, and two small gaps remain, both short edits in this document with no change needed elsewhere. NEEDS REVISION, with a short second pass expected to reach APPROVED.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Six formulas, 27 rules plus 1a, 8 hard or soft dependents among written documents, and at least one architecture record (engine feasibility, three clocks, echo, limiter, test-readable levels: Open Questions line 1460).

### Verdict: NEEDS REVISION


## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 3
Summary: This entry is a closing check. The diff since ace58a1 was read in full and every section it touches (Core Rules 1a, 2, 12, 14, 16, 18; Dependencies; Tuning Knobs; Acceptance Criteria; Open Questions; the header) was re-read as it now stands; untouched sections stand on the second review. Both blocking items are answered: limits now have defaults (ruling R58) and the pitch and from limit is by definition, not by asker (ruling R59). The new defaults match the registry and Combat presentation's rule 46.
Prior verdict resolved: Yes (2 of 2)
Findings:
- [RECOMMENDED] Formula 5: a far, faint Tell still lowers the mix at full depth (unchanged from the second review's Recommended 1)
- [RECOMMENDED] Core Rules 14: whether interface-clock Voices lines feed the echo in a Stopped level is still unstated (Recommended 4)
- [RECOMMENDED] Open Questions / decision note: the line under "Decisions made at revision" still reads "set only by the definition's owner"; it carries a pointer to R59, so only a wording matter
Checked: blocking 1 answered by rule 2 (defaults list), rule 16, `default_max_instances` 4 (1-8) and `default_min_gap` 0.05 s (0-0.5) in Tuning Knobs and the registry, AC-19's new case (recomputed: 0.03 dropped; 0.06, 0.12, 0.18 start; at 0.24 the first fades and four play). Blocking 2 answered by rules 1a and 2 (takes `pitch`, takes `from`, default no, report once per name, no asker) and AC-18a's two-definition case. R58, R59 and R70 (rule 16's gap by name) carried as ruled. New AC-36 is testable as written. Recommended 1 of the second review's list: Recommended 3 (Open air), 5 (Input row), 6 (`recheck_time` clock), 7 (no reserve in Interface), 8 (AC-17 "off", sample `min_gap` AC-36) and 9 (header) are answered. Structure check: 8 of 8 sections PRESENT.
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 1e285149a1af52e171d97dd04cafbf1fa9903dad
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a9b19fb52ae64ba32b15c086c88fa573313ddbda


## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 1
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (Quick reference, Core Rules 14 and 19, Formula 5, Edge Cases, Tuning Knobs, Acceptance Criteria, Open Questions) was re-read whole; untouched sections stand on the earlier reviews. Ruling R85 is carried as ruled: `duck_gain_floor` 0.05 (0.02 to 0.2) in rule 19, formula 5, Edge Cases, Tuning Knobs and AC-21a, and in the registry. The worked figures recompute (0.0625 at 23 m, 0.032 at 25 m, 0.0013 at 29 m) and AC-21a is testable as written.
Prior verdict resolved: Yes (2 of the closing check's 3 recommended revisions applied: formula 5's floor and the echo in a Stopped level, the latter with a case in AC-17; the third, the decision-note wording, also applied)
Findings:
- [RECOMMENDED] Formula 5: `ear_gain` can fall under the floor for a loud-category sound whose level is very low (level -24 dB with take -3 dB is 0.045, under 0.05), so a Tell or Critical at the bottom of the level range never lowers the mix; say so, or note it in the definition checks
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 02dcf79dcd2e9ff5c2196de46ef3532fac692a6a
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1


## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff from 7981e1a to 2754054 of this document was read in full (a paragraph in formula 5's boundaries and one new edge case, both settling the confirming check's point: 10^((-24-3)/20) = 0.0447 is under 0.05, reported once at load and still loaded, consistent with rule 2 and rule 19). Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 0c56c3b51933e45864bc2aad1346be414890f949
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912


## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 2754054 to 7f95b04 is the header line only (Status: Approved); the registry diff names no entry of this document. Everything else stands on the earlier reviews; related documents are stamped as covered by the third cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 41a84dc894e82ac21bc50d8d9c4c5aa4b630237c
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 965a8a850516ca33bb93dd29ffbeafc6141070bf
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 41edf54fe9b571e70838ed5726ed8c00004f1db7
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 828882b8a99b5cbab699d186638b9da00b282d86
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hud.md f494b756a7925bb2d07b600471c0c6cc6f3807d2
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md 5cd8de2282de9bd7701fc462e70375891749bd83
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md e20955212dd81d600d886e914327d0b7278dec88
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd


## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 7f95b04 to f792e54 is empty, and the registry diff names no entry of this document; everything else stands on the earlier reviews. Related documents are stamped as covered by the fourth cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md a253aa195b5c5cbdf07052e8416a99d911f971f8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 7b9b6fa5275846098973796d6490e0b03f839754
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Sound playback and mix, rule 3 and Tuning Knobs now name `music_voices` (2; 1 to 4) as the Music group's own voices outside rule 18's budget, rule 21 says a caption made from an announcement is drawn in the frame after its sound starts, rule 23 and a new Open Questions row leave what a device plugged in or pulled out during play does as a question for the first build on real hardware, and the Interactions row for system 31 says Combat presentation and feedback asks Sound to play creature footfalls. The words of acceptance criterion AC-35 changed (R98 point 15): its last clause now also counts the voices still fading out (`fade_spare_voices`, 4), so the criterion is true of the pool the record builds. This corrects the criterion's words and is not a design change. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 154364dbe78fbb32df13b1928f3f9fd777f3d3fc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 20dfe29f5d2b4decab227b846a44d4cd230f8e48
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 72df4b44ef6e1526d26b42ae387372433576c7b8
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 833964fb9fe6b971d672cc9f6aed80d82af8a00b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 6c332a721303d419d4fc459b84aeb940d52e2eb4
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Sound playback and mix, rule 26 now says that on a change of place every world and stage sound, loops included, ends at once (point 1), and rule 12 says a wall recheck can come some frames late, with at most `wall_rays_max` rechecks a frame (point 2). No criterion's words changed. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a130235f9514184b364c5aa4b1c91e9b2e44762c
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 11ec73fa1b2c70692602011f5cf92486eba6ef79
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd

## Review — 2026-12-13 (stamp after ruling R100) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R100 changed nothing in this document. Cross-document files changed; this document's text did not. R100 changed Combat presentation and feedback (how a burst's light comes on and where it stands, soft cards, a proposed rule for the carried light in sun), the systems index's rows for systems 4 and 11, and the rulings file; this log stamps those. The registry gained four constants of Combat presentation's (`light_start_share`, `soft_card_life`, `soft_card_cover`, `carried_light_ease`) and three of its notes changed (`light_rise`, `bright_full`, `piece_life`); this document uses none of them, and no older value changed. Nothing in those changes contradicts this document. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md c06072e7949284ea47b6840db599831c45adcb74
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd
