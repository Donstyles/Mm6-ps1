## Architecture Review Report
Date: 2026-12-13
Mode: full
Workflow: full
Engine: Godot 4.7.2 (GDScript)
GDDs Reviewed: 13
ADRs Reviewed: 17

Reviewed-Content-Hash: docs/architecture/adr-0001-how-places-are-made.md 8212c8106d242a676013bed460c5a9b8d95520a2
Reviewed-Content-Hash: docs/architecture/adr-0002-rendering-path.md ed9b098a13e9199c30a51ce7c66b7810ce37118d
Reviewed-Content-Hash: docs/architecture/adr-0003-what-a-save-can-identify.md d6e08c9c5ea60e5a933d632c63bd84b0e7ee0197
Reviewed-Content-Hash: docs/architecture/adr-0004-frame-order-modes-and-clocks.md 340952527f76ca63dd416863d4f0dc832736b1da
Reviewed-Content-Hash: docs/architecture/adr-0005-state-and-dependency-injection.md 3cc22564b0cedfef5b5a4ec41ba33b9c3d76aa30
Reviewed-Content-Hash: docs/architecture/adr-0006-event-architecture.md 0bcca5bd239acc468b8bd3d273871edd89a7ac66
Reviewed-Content-Hash: docs/architecture/adr-0007-data-configuration-and-text.md 9742bc2e58264cd26a1b2429628487ff41b8b448
Reviewed-Content-Hash: docs/architecture/adr-0008-scene-management-and-area-loading.md 65d8794829b7398ac31a3a31050f65fc7bffa980
Reviewed-Content-Hash: docs/architecture/adr-0009-input.md 9a36fde67a710c178bc0fff3443372ca82f5de4a
Reviewed-Content-Hash: docs/architecture/adr-0010-collision-bodies-and-navigation.md d31e2660af12110216cca6543c1f24cb2bf6be3e
Reviewed-Content-Hash: docs/architecture/adr-0011-the-interface-layer.md 4ad99d4908bca4d35b99cac7e02fb9c056fbb94f
Reviewed-Content-Hash: docs/architecture/adr-0012-sound.md 5ebcfdd37188368f785458ad7d3d7c34a0a48f23
Reviewed-Content-Hash: docs/architecture/adr-0013-performance-budgets-and-the-reference-machine.md 749dd048eb40dfc4a6b886251398d3ff56fd5933
Reviewed-Content-Hash: docs/architecture/adr-0014-figures-light-shadow-and-animation.md 2acdb1cc4f09332cb52793a6b2b8f1f83214d458
Reviewed-Content-Hash: docs/architecture/adr-0015-settings-and-the-options-file.md 0294bd234a850efa6ab152441854bc201d71ee8b
Reviewed-Content-Hash: docs/architecture/adr-0017-the-party-view.md 045ca5869b0ebcb79615fc2d8612e65244bd3111
Reviewed-Content-Hash: docs/architecture/adr-0018-the-play-modules-contracts.md 296e89b9d6f1265372da8e504b81a24f695366fb
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a130235f9514184b364c5aa4b1c91e9b2e44762c
Reviewed-Content-Hash: design/gdd/conditions.md eedaabd18a9c2331cbaa42c69332d460e718e928
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 77b2ec462c3f820c05b470309d140580163e88d5
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-12.md 0cd8344f4a98bfa4e93d5c6dfb02d67148957719
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md f0b33483bd055fcfd0a332f06b6927a03564b945
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 28333f73d0b9a616eafd4577849c013685cfc308
Reviewed-Content-Hash: docs/architecture/architecture.md 2a7777384bed1291b28a72ff039a3f3b3c26e974
Reviewed-Content-Hash: docs/engine-reference/godot/VERSION.md 9c1e461a35ce5ab5ae6b4134ea178d00c78c417c
Reviewed-Content-Hash: docs/engine-reference/godot/breaking-changes.md c01fad937ab444eeb872a94549355eeb4f4ee216
Reviewed-Content-Hash: docs/engine-reference/godot/current-best-practices.md f8813a42751708fc57825b3c48db1af3c215ec8f
Reviewed-Content-Hash: docs/engine-reference/godot/deprecated-apis.md b8ae220737f0f921ad28db5f66f0e37ee3fb13c3
Reviewed-Content-Hash: docs/engine-reference/godot/modules/animation.md ee51f50a46f8c63b771f62fe438947d4d84c59e3
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd
Reviewed-Content-Hash: docs/engine-reference/godot/modules/input.md 3406b1b813858898696e510ea0accfcc7df98af8
Reviewed-Content-Hash: docs/engine-reference/godot/modules/navigation.md 7ae18ffbd2c3230cb19d610373225bfba187a472
Reviewed-Content-Hash: docs/engine-reference/godot/modules/networking.md 6606880462a2241014f77feb9610c5611e659ec6
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 4fce519c31a69b7e8234ec5715316025849b586b
Reviewed-Content-Hash: docs/engine-reference/godot/modules/rendering.md 37e29e3eb4e0ca5aba4e8f3600800d0d183890f9
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b
Reviewed-Content-Hash: project.yaml 9973c3083893deaea5944083b5a964dfe46ca653
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/architecture-review/SKILL.md 8c1dd9d6f27f396e3b769b939de27d780d7c486a
Reviewed-Content-Hash: .claude/skills/architecture-review/references/1-load.md 9a65759ebdbb2cb1f9744775bfed18cb25e76347
Reviewed-Content-Hash: .claude/skills/architecture-review/references/2-extract-requirements.md d08ea0b0e9ab9760b0d8bfe0cd9115f0bc40f8e2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/3-traceability.md bb7b6b65c5e5e5b8869fa692413aa831615dede7
Reviewed-Content-Hash: .claude/skills/architecture-review/references/4-conflicts.md 0d30f8173b23248a32523a365b606dd1ce9642ab
Reviewed-Content-Hash: .claude/skills/architecture-review/references/5-engine.md 9a0de3ccca214e473e9433450462e0c6e57f9de2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/6-document-coverage.md dcce78482ec2ce60048989b6f9d1f797dd0a9a0e
Reviewed-Content-Hash: .claude/skills/architecture-review/references/7-report.md a43e17378df952791974dab5f10d7a98c16156fe
Reviewed-Content-Hash: .claude/skills/architecture-review/references/8-write.md bf6d8946fc7b9e19eda7f65503a5c8f593a0d2b1
Reviewed-Content-Hash: .claude/skills/architecture-review/references/9-handoff.md ade419da14b200ae3bc8d00ed3f2c04707a6275b
Reviewed-Content-Hash: .claude/skills/architecture-review/references/lens-engine.md d7770f2737d185cf51a338aaf550fa01b773fb07

---

### How this review was run

It was not one sitting. It ran over 2026-12-13 in stages, each by a reader that had not written
what it read, while the records were being amended to answer it:

1. **Requirements.** Four readers took the thirteen design documents between them, wrote down 270
   technical requirements and graded each against the fourteen records that existed then:
   232 covered, 20 partly covered, 18 not covered.
2. **Conflicts.** Three more readers looked for disagreements between records: of interface,
   ownership and state (17 findings); of order, budget and dependency (17 findings); and of
   engine use, design assumptions and what the architecture document covers (11 findings, none
   blocking). After the first fixes, two confirming looks found ten and six more, three of them
   blocking (a build order in Boot stage 10, the walker's lowest point, Combat presentation set up
   before Sound).
3. **Rulings and amendments.** The coordinator settled every finding in 33 rulings
   (`docs/architecture/review-rulings-2026-12-13.md`) and ruling R99 on the design side
   (`design/gdd/reviews/cross-document-rulings-2026-12-12.md`, 14 points). Three new records were
   written for what had no home: ADR-0015 (settings), ADR-0017 (the party view), ADR-0018 (the
   play modules' contracts). Each was reviewed by the technical director and amended. The
   fourteen older records each took a second pass for what the new ones asked of them.
4. **The whole set together.** The technical director read all seventeen records side by side:
   APPROVE, with eight advisory wording faults, all fixed.
5. **Re-grade.** A fifth reader re-read the 38 rows first graded partial or not covered against
   the amended records, quoting a line for each: all 38 are answered. It found six small faults
   (a wrong citation, missing table rows, one test narrower than its criterion); all are fixed.
6. **Acceptance.** The technical director was asked to accept the records and declined: the
   project's rule is that a record becomes `Accepted` only on the owner's explicit word
   (`docs/architecture/acceptance-decision-2026-12-13.md`).

Nothing in this review ran on a real graphics card, a real sound device or the owner's machine.
Every measurement the records cite was taken in the agents' cloud container.

---

### Traceability Summary
Total requirements: 270
✅ Covered (by accepted records): 0
🟡 Covered (Proposed): 270
⚠️ Partial: 0
❌ Gaps: 0

The full matrix is `docs/architecture/requirements-traceability.md`. Every requirement has a
written decision. None counts as ✅ because no record is accepted yet, and 🟡 is not a pass.

Six requirements are answered on paper with a check still owed that needs something not yet
there (a real graphics card, a built place, a real sound device, the design of the rest system).
They are listed in the index under Known Gaps.

### Coverage Gaps (no ADR exists)

None now. The 38 rows first read as partial or not covered were closed as follows:

| Closed by | Rows | What it was |
|---|---|---|
| ADR-0018, the play modules' contracts (new) | 24 | Party stats, hands, strikes, conditions and creatures had interfaces only in the architecture document, with no decision behind them |
| ADR-0017, the party view (new) | 5 | The camera, who may borrow it, the view kick |
| ADR-0015, settings and the options file (new) | 2 | Where options live and how they reach their owners |
| Amendments to ADR-0001, 0009, 0010, 0011, 0013, 0014 | the rest | The bake's checks, the lowest point of a place, the steady-state check on input, developer overlays, creature footsteps |

(A row closed by two records is counted under the first.)

### Cross-ADR Conflicts

No open conflict. Every finding of stages 2 and 3 above is closed by a ruling and an amendment,
and the technical director's look over the whole set found the records fit together.

What the findings were, by kind, so the pattern is on record:

- **Signals with listeners but no catalogue row** (World structure's signals, the render bridge,
  options). Closed: ADR-0006's catalogue is the one list, with one fixed wiring order.
- **Build order in Boot.** Something was handed a thing built later (the Figures node, the
  mover-feet texture, Sound's requests). Closed: ruling 21 fixes stage 10's order (a) to (f), and
  ADR-0005 Decision 9 carries it.
- **Two owners or two homes for one fact** (navigation classes, option defaults, the lowest
  point of a place, the room a point is in). Closed: one home each (rulings 20, 24, 25).
- **Budgets that did not add up** (rays counted twice, a frame that did not sum to 16.67 ms, two
  thresholds for the first ten seconds after a load). Closed in ADR-0013.
- **A dependency cycle hidden by missing rows** (ADR-0015 and ADR-0017). Closed: the graph has no
  cycle.
- **One ruling of the coordinator's own was wrong and withdrawn the same day**: bars at the
  sides of a very wide window contradicted the interface design ("there are never bars").
  Ruling 33 now says the picture always fills the window.

`docs/consistency-failures.md` does not exist in this project, so nothing was appended there.

### ADR Dependency Order

From `bash .claude/scripts/adr-dep-graph.sh`: 17 records, no cycle.

ORDER: adr-0002, adr-0004, adr-0001, adr-0003, adr-0005, adr-0006, adr-0007, adr-0008, adr-0009,
adr-0010, adr-0011, adr-0012, adr-0014, adr-0013, adr-0015, adr-0017, adr-0018

Recommended implementation order (the same order, grouped):

- Foundation, no dependencies: ADR-0002 (the rendering path), ADR-0004 (frame order, modes and
  clocks).
- On those: ADR-0001 (how places are made, needs 0002), ADR-0003 (what a save can identify,
  needs 0001), ADR-0005 (state and dependency injection, needs 0003 and 0004), ADR-0006 (events),
  ADR-0007 (data, configuration and text).
- Core: ADR-0008 (scenes and area loading), ADR-0009 (input), ADR-0010 (collision, bodies and
  navigation), ADR-0011 (the interface layer), ADR-0012 (sound), ADR-0014 (figures), ADR-0013
  (budgets), ADR-0015 (settings), ADR-0017 (the party view).
- Feature: ADR-0018 (the play modules' contracts).

⚠️ Unresolved dependencies: every record is still `Proposed`, so every edge leads to an
unaccepted record and no record can be safely implemented yet. Three records also state a
condition on their own acceptance:

- ADR-0002: the owner has seen one real creature drawn this way and not rejected it, and its
  list has been run on a real graphics card. Neither has happened.
- ADR-0001: "ADR-0002 must be Accepted before this record is".
- ADR-0003: "ADR-0001 must be Accepted before this record is".

So places, rendering and saves stay blocked until the creature has been shown and a real card
measured, whatever is accepted first. ADR-0016 (localisation) and ADR-0019 (store platform) are
numbers kept for records not yet written; nothing depends on them.

### GDD Revision Flags

One, advisory, and closed. Combat presentation's rule 10a and its Dependencies row said the
rendering record lit a place with no light but the sun; ADR-0002 Decision 4 gives every place a
sun and up to eight lights without shadows. Ruling R99 point 4 corrected the wording. No design
document assumes engine behaviour that a measurement contradicts.

### Engine Compatibility Issues

- All 17 records have an Engine Compatibility section and name Godot 4.7.2. No stale version.
- No deprecated API is used. Every deprecated name that appears is a ban or an "avoided" entry.
  One source gap was found and closed: `NavigationServer3D.map_force_update()` was called
  deprecated on the word of an online page; `docs/engine-reference/godot/deprecated-apis.md` now
  has the row, marked "not checked".
- No two records assume different behaviour of a post-cutoff API (`@abstract`, manual
  `AnimationMixer` stepping, Jolt face indices, navigation's async setters, instance uniforms).
- At the engine audit (fourteen records then): 170 global class names, none twice, none
  shadowing an engine class. The three later records' names were checked in their own reviews
  (ADR-0018's interfaces parse with every warning on, probe P2).
- Typing: `debug/gdscript/warnings/untyped_declaration` is to be set to Error (measured in
  ADR-0018 probe P2: an untyped local is refused at parse).
- **Not yet written into `project.godot`** (the records list them; the file has none of them):
  `display/window/stretch/mode = "disabled"`, `physics/3d/physics_engine = "Jolt Physics"`, the
  custom user directory, the typing warning as an error. `rendering_method` is still
  `forward_plus` and stays so until ADR-0002 is accepted.
- **Unverified, by the records' own lists** (each needs real hardware): everything on ADR-0002's
  "must be measured on a real graphics card" list; depth precision at a 0.1 m near plane;
  real controllers; a sound device lost or gained during play; a screen reader on Windows and
  Linux; a save's rename under a power cut on Windows; the benchmark on a machine of the
  reference class.

### Architecture Document Coverage

`docs/architecture/architecture.md`, version 6. All 47 systems of the systems index are in its
layer map and its ownership table. No orphaned architecture: the platform modules (frame loop,
deferrer, world query, mover registry, navigation query, path queue, save file I/O) and Figures
are named as modules with no system number. Version 6 cites all seventeen records; its section
on API boundaries points to ADR-0018 for the play modules instead of repeating their code. The
false or stale statements stage 3 found in version 5 (where `CONNECT_DEFERRED` is allowed, the
navigation risk level, which module makes creature stat bearers) were corrected or removed.

`docs/registry/architecture.yaml` (the registry of architectural stances that story writing
reads) was empty during this review; it is being filled from the records afterwards.

---

### Verdict: CONCERNS

Every one of the 270 requirements has a written, reviewed decision; there is no gap, no partial
row and no open conflict; the engine audit is clean. The verdict is CONCERNS and not PASS for
one reason: **all coverage rests on `Proposed` records.** The four skills downstream (control
manifest, epics, stories, the gate) require `Accepted`.

The route out, in order:

1. **The owner's word on fourteen records.** ADR-0004 to ADR-0015, ADR-0017 and ADR-0018 are
   judged ready by the technical director (ADR-0013 as a method: its budget figures stay
   proposed until the benchmark runs on a real machine). One line from the owner ("accept those
   fourteen") and the technical director sets them.
2. **The creature.** One real creature, drawn the way ADR-0002 decides, with its warning move,
   its shadow, a spell's light and a hit effect, shown to the owner. The roadmap makes this the
   one thing that waits for the owner's own word.
3. **A real graphics card.** ADR-0002's measurement list, run once on the owner's machine or one
   of the reference class.
4. Then ADR-0002, ADR-0001 and ADR-0003, in that order, and this review run again for a PASS.

### Blocking Issues (must resolve before PASS)

None in the architecture itself. PASS waits only on the acceptances above.

### Required ADRs

None is required by the 270 requirements. Records to be written when their systems are reached:

1. ADR-0016, localisation (number kept; before any second language).
2. The record for system 15, rest shrines, defeat and return (it names the "party has rested"
   announcement that Conditions' unwired handler waits for).
3. The record for how the world loads at scale (Milestone 2, with system 3's design).
4. ADR-0019, the store platform (number kept; Milestone 6).
