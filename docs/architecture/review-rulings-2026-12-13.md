# Architecture review of 2026-12-13: the coordinator's rulings

> **Status:** a record of decisions taken during the review, not a decision record of its own.
> Every ruling here has been written into the decision record or design document it names.
> **Where a record and this list differ, the record governs.** This file exists so that a
> record's words "ruling 24" or "Name 5" can be looked up.

The architecture review of 2026-12-13 read the thirteen design documents against the decision
records, found gaps and conflicts between records, and three records nobody had written
(ADR-0015, ADR-0017, ADR-0018). Where two records disagreed, or a new record raised a point only
a coordinator could settle, the coordinating agent ruled, under the owner's standing word to
decide and go on; the owner may overrule any of them. The review's report is
`docs/architecture/architecture-review-2026-12-13.md`; the design-document side of these rulings
is ruling R99 in `design/gdd/reviews/cross-document-rulings-2026-12-12.md`.

Rulings 1 to 16 were made after the review's first reading (the records call them "Name 1" to
"Name 16", or "names fixed for all"). Rulings 17 to 32 were made after the confirming looks and
the reviews of the three new records.

## Rulings 1 to 16: names fixed for all records

1. `TopState.plates_wanted: bool` (ADR-0004). True while the top mode's present phase asks for
   the HUD's four plates. It is data: a phase's row in Game flow's mode table carries `plates`
   (default false; today only the stand-in Defeat's Watching phase is true). The HUD reads only
   this field (ADR-0011 Decision 7) and never names a mode.
2. `InputRequests` (ADR-0009): a narrow abstract base holding the requests the kit makes of Input
   (Text entry, Capture, and whatever else `Kit` calls on `InputSystem` today). `InputSystem`
   extends or hands out this base; `Kit.setup` takes `InputActions` and `InputRequests`, never the
   concrete `InputSystem`; a fake exists for the kit's tests. ADR-0005 lists it among the bases.
3. `InstanceSlots` (ADR-0002): the one counter of instance-uniform slots. A `RefCounted` built by
   App, handed to Figures, the parts' owner and Combat presentation. `take(taker: StringName) ->
   bool` (false and one log line past the taker's share or the total), `give_back(taker:
   StringName) -> void`. Shares are data: figures 24, travelling parts 16, cards 96, total 136 of
   `instance_uniform_max` 200.
4. `ChunkLightView` (ADR-0008): a third read view from `LoadedPlace`, `chunk_light_view()`.
   `chunk_light(body: RID) -> ChunkLight`, null when `body` is not a chunk of the held place.
   `ChunkLight` is a record made once per chunk at load (never per frame) holding at least the
   chunk's collision faces, its `face_light` and what is needed to take a point into the shape's
   local space. ADR-0008 defines the fields; ADR-0014's `GroundLightSource` adapter reads them.
5. `PlaceManifest.fall_out_height: float` (ADR-0001): the world height below which a body has
   fallen out of the place (Movement rule 17's "lowest point the area allows"). The bake writes
   it: the lowest collision vertex of the place less a margin held as bake data. ADR-0008's
   `GroundKinds` view gains `fall_out_height() -> float` for the held place. (Ruling 20
   below says how the walker reads it.)
6. A place "the area marks as one the party cannot stand" (Movement rules 17, 25) is ground
   painted with a ground kind whose row has `cannot_stand` (ADR-0010 Decision 7). No marker
   volume. ADR-0001 says so where it speaks of painting kinds.
7. A part's ground kind is readable: `RayHit.ground_kind` and `GroundHit.ground_kind` are filled
   for a `PART` hit too, from the part's baked tables (`PlacePart.ground_kinds`,
   `ground_face_ends`), through `GroundKinds` (ADR-0008 holds the parts' tables beside the
   chunks'). The bake refuses a part face painted with a kind that has `cannot_stand` or `wade`
   (a moving floor is plain ground). A plank drawbridge then sounds like planks.
8. A part's id is a `StringName` in play code. `PlacePart.id` becomes `StringName` in the
   manifest (ADR-0001); if the author finds a reason it must stay `String`, the loader (ADR-0008)
   converts once at `add_part` and both records say so.
9. Boot order (ADR-0005 Decision 9), as amended by this review (ruling 21 below then fixes
   stage 10's order in full):
   - stage 6: `input_reader`, then the one `InputSystem` (`Services.input`);
   - stage 7: World structure's catalog, cell states, nav maps AND the `LoadedPlace` ledger
     (made once, refilled in place, never replaced), so stage 9's `PhysicsWorldQuery.setup` can
     take `ledger.ground_view()`;
   - stage 9: also `path_queue = PathQueue(nav_query, paths_per_frame_max)`, held in `Services`,
     handed to Creature behaviour; stage 12 registers `PathQueue.serve` first in `w2_creatures`;
     also `instance_slots`;
   - stage 10: the owners of the nodes under `PlaceRoot` (Figures, the party view, effects) are
     built and set up FIRST, without `add_child`; then `world` (`WorldStructure.setup` takes
     them and adds them under `PlaceRoot`; then App adds `world`); then the rest as now.
10. Signals of World structure (ADR-0008 defines, ADR-0006's catalogue lists): `place_change_began`,
    `place_loaded`, `cell_loaded`, `cell_unloaded`, `area_left`. Listeners:
    `place_change_began`: Creature population 47 (later; a row with no listener today is "(none)");
    `place_loaded`: the parts' owner 14 (D), then the render bridge (R: it records, and points
    the sun in its own `f6_present` step of that frame); `cell_loaded`, `cell_unloaded`: (none) today;
    `area_left`: as now plus HUD (R) and Combat presentation (R), which drop their pieces.
    World structure itself listens to Game flow's `level_changed` (R), `top_changed` (D) and
    `closing_began` (R).
11. The roster's read (roster rule 18) runs as a step of the roster, LAST in `w4_bodies` (after
    the creatures walk), where ADR-0006 already has `read_began` and `read_ended` announced.
12. A creature's push or lunge (ADR-0010 Decision 9): the rays-a-frame cap stands, but the part of
    a push or lunge the cap cuts off is CARRIED into the next frame's move, as the party's walker
    carries its own, until the whole distance is done. A push or lunge is a finite move, so the
    debt is bounded by its length. Its distance never depends on the frame rate; only its end can
    come a frame late, and only in frames longer than about 0.096 s. A path walk's cut-off rest is
    still dropped (at frames that long a creature may walk slower; the GDD will say so).
13. The 50 ms: two measures, both stand. ADR-0013 Decision 13's 50 ms runs from a press
    to the frame that shows or asks (the game's share). Sound rule 27's 50 ms runs from the
    asking frame to the sound leaving the machine, driver included; ADR-0012 Validation 24
    measures that one. Press to sound is the first plus the second and is not measured end to end.
14. Rendering's main-thread share is 9.5 ms (ADR-0013 Decision 4 governs). The frame's 0.02 ms
    that no row holds is written as "0.02 ms unallocated".
15. After a load: 50 ms is the loading gate (ADR-0008 Validation 18, ADR-0013 Decision 6);
    ADR-0002 Validation 7's 33 ms is the rendering record's own stricter check of the warm-up on
    the gorge walk and governs the warm-up's acceptance. Both stay; each record names the other.
16. `f7_between` order: Save and load; in benchmark builds the benchmark's step; then
    `App.close_if_asked`, always last.

## Rulings 17 to 32: after the confirming looks and the three new records

17. **Record numbers.** ADR-0015 Settings and the options file; ADR-0016 kept for
    localisation; ADR-0017 the party view; ADR-0018 the play modules' contracts. The store
    platform interface (system 44, Full Vision), which architecture.md § 15 listed as
    ADR-0017, becomes ADR-0019 in architecture version 6.
18. **The aim mark while the view is not at the eyes.** The HUD's aim mark (HUD rule 32) does
    not stand while the view is lent or returning. `PartyViewSource` gains
    `at_eyes() -> bool` (true when the shown pose is the eye pose); the HUD reads it through
    its read view of the party view. Ruling R99 point 11 writes it into `hud.md` rule 32.
19. **The kick's yardstick.** The angle is the rule. Combat presentation's formula 6 is
    corrected to the true shift at the picture's middle:
    `kick_units = tan(kick) / tan(view_fov / 2) x canvas_h / 2`; its ranges and example
    follow (R99 point 12). No acceptance criterion reads `kick_units`.
20. **The lowest point is asked of the world query.** `WorldQuery.fall_out_height() -> float`
    (abstract; `PhysicsWorldQuery` answers from its `GroundKinds`; `FakeWorldQuery` is
    scripted). `CylinderWalker._init` is unchanged; `WalkEvent.Kind` gains `FELL_OUT`.
21. **Boot stage 10, in order.** (a) file source, mode askers, Save and load, as now;
    (b) `render_bridge` built and set up: it makes `PartyView` with its camera, `MoverFeet`,
    `ViewKick`, `PictureView`, and adds the global shader values; it reads the place through
    the stage-7 ledger's views, never the world node; (c) the voice pool, the voice output,
    the take loader, App's `ListenerView` adapter, then `sound` set up and added;
    (d) `figures` (App's adapters, `instance_slots`, `render_bridge.mover_feet()`) and
    `combat_presentation` (`figures.light_view()`, `instance_slots`, `sound.requests()`,
    `render_bridge.view_kick()`, `render_bridge.picture_view()`), both set up without
    `add_child`; (e) `world` set up with `render_bridge.party_view_node()`, Figures and the
    Effects node, which it adds under `PlaceRoot`; `register_fields`; `add_child(world)`;
    `bind_places`; (f) `add_child(render_bridge)` if it is a node, then `kit`, then `hud`.
    `Services.party_view` is the render bridge's node; ADR-0005 keeps no separate owner.
22. **Two option files.** `user://settings.json` and `user://bindings.json` (ADR-0015
    Decision 1) stand; architecture § 4.2 row 28 follows in version 6.
23. **A module may have more than one step**, each in a different phase and each listed in
    ADR-0004 Decision 2. Settings has `step_settings` (`f2_input`, after
    `Kit.step_interface`) and `store_step` (`f7_between`, after Save and load, before the
    benchmark's step and `App.close_if_asked`). Movement has its `w4_bodies` step and
    `step_view` (last in `f4_stage`).
24. **Options reach an owner one way: App's `OptionsHandout` calls the owner's
    `set_options`.** No owner holds `OptionsView`. A `set_options` call only stores for the
    owner's next step (no signal, no engine call), so the handout's handler counts as
    recording (ADR-0006 names the adapter). Movement gains
    `set_options(ViewOptions)` with `movement.view_fov` (whole, 50 to 75, default 60) and
    `movement.view_bob` (flag, default on) in `movement_options.json`; `view_kick` stays
    `feedback.view_kick`, read by Combat presentation from its `FeedbackOptions`.
25. **A Player option's default has one home: its row in the owner's `<slug>_options.json`.**
    ADR-0009's Player knobs' starting values move out of `input_knobs.json`.
26. **Play is handed the eyes only.** A narrow base `EyePoseSource` (`src/gameplay/movement/`)
    has `eye_pose(out: ViewPose)` alone; `PartyViewSource extends EyePoseSource` adds
    `shown_pose`, `fov_deg` and `at_eyes`. Play modules (Hero actions, the roster, Creature
    behaviour, Interaction, Combat presentation's sides) are handed and typed on
    `EyePoseSource`; the listener's and Figures' adapters, the render bridge and the HUD's
    read view take `PartyViewSource`. So "nothing in play reads the shown or kicked view" is
    true by type, not by a grep.
27. **A row may be checked against its file's slug.** ADR-0007's `RowSpec` gains a rule
    `key_slug_is_file_slug()`: a dotted key's first part must equal the slug of the file the
    row came from (for `extra_rows_file` rows, the second owner's file). Granted here;
    ADR-0007's author writes it in.
28. **Settings reads `settings.json` with its own pure reader**, not with ADR-0007's
    `check_text`: a player's option file is lenient (unknown name dropped, number clamped,
    wrong kind left unset, a bad list item dropped) where shipped data is strict. A pure
    class in `src/settings/` walks the parsed object with the `OptionDef`s and returns the
    set values and a report. No `FileSpec` is built at run time and no dotted knob key is
    asked of ADR-0007. `check_text` stays for `bindings.json` with
    `InputSchema.saved_bindings_spec`, as ADR-0009 has it.
29. **Requirement ids.** A record cites the ids of `docs/architecture/requirements-baseline.md`
    and the new ids the review of 2026-12-13 found (marked "new in the 2026-12-13 review").
    `docs/architecture/tr-registry.yaml` is written at the review's last stage; a record
    does not claim an id is in the registry.
30. **ADR-0018's five points.** Its size stands (it is read by section). The App-built
    `Receivers` router stands. Immunity grants are applied after the restore, never saved.
    A creature's own immunities are grants with the source `&"roster"`. One
    `PartyBuildTask` (`&"build_party"`) replaces ADR-0008's "build party" and "H&P building;
    Conditions rebuild" entries.
31. **A borrow settles first.** `ViewLending.borrow` first ends any lease whose mode the
    keeper has recorded as left or closed, and reads the level from this frame's
    `ClockView.level_in_force()`; the keeper is handed the `ClockView` at `_init`.
    `Movement._init` and the keeper take no options: App's `OptionsHandout.hand_all()` at the
    end of Boot stage 10 hands every owner its options before frame 1, and tests call
    `set_options` with a hand-built record. (Input is the one exception: its `_init` takes
    `InputOptions` at stage 6, as ADR-0009 has it.)
32. **Three wording points for ruling R99 (its point 13).** Input AC-36 and its Edge Case read "neither
    the stored bindings file nor an older copy of it can be read"; Party movement rule 21
    says that while the view is lent or returning the view line is the eyes' line, not the
    picture's middle; the "draw anything further than 0.1 m" sentence says "0.1 m in front
    of the view".

## Added after the confirming looks on ADR-0015 and ADR-0017

33. **The widest picture.** `view_aspect_max` starts at 4.0 (range 3.56 to 5.0), which covers a
    32:9 window, the widest shape the game is laid out and tested for (Interface foundation
    rule 5). It is the widest shape the near plane's corner check is promised for (ADR-0017
    Decision 9), and nothing else: the world picture always fills the whole window and there
    are never bars (Interface foundation rules 3 and 5), so the render bridge does not cap the
    picture. On a window wider than `view_aspect_max` the game still runs and nothing more is
    promised or tested, as rule 5 says of every shape outside 4:3 to 32:9. (As first written
    this ruling had the render bridge pillarbox a wider window. That contradicted the two
    rules and was withdrawn the same day, before any record was accepted.)
