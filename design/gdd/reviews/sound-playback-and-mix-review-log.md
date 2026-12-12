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
