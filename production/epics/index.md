# Epics Index

Last Updated: 2026-12-14 (ADR-0020 stories: place pipeline 021, 022, 068 to 078; period rendering 032 to 036; creature behaviour 101 to 106)
Engine: Godot 4.7.2
Manifest Version: 2026-12-13

Rows are in build order: the foundation first, then the walk (Milestone 2), the fight (Milestone 3) and the first loop (Milestone 4). Start with `/create-stories boot-and-composition-root`: it is the epic that makes the game start to a title through the real Boot, and it pulls in the Milestone 1 stories of the epics above and beside it.

| Epic | Layer | System | GDD | Stories | Status | Milestone |
|------|-------|--------|-----|---------|--------|-----------|
| [Frame loop, clocks and modes](frame-loop-and-modes/EPIC.md) | Foundation | 6 Game flow | game-flow.md | 40 stories | Ready (parts Blocked: ADR-0014) | 1 |
| [Boot, state and the composition root](boot-and-composition-root/EPIC.md) | Foundation | none of its own (Platform); serves 6 Game flow's Boot mode and rule 17 and 18 start-up cases | game-flow.md | 19 stories | Ready (parts Blocked: ADR-0003, ADR-0014) | 1 |
| [Events, the Deferrer and the wiring](events-and-wiring/EPIC.md) | Foundation | none of its own (Platform) | architecture.md | 13 stories | Ready (parts Blocked: ADR-0014) | 1 |
| [Data catalogue and text](data-and-text/EPIC.md) | Foundation | none of its own (Platform); serves every system's data and words | architecture.md | 18 stories | Ready | 1 |
| [Settings and the options file](settings-and-options/EPIC.md) | Foundation | 28 Settings | adr-0015-settings-and-the-options-file.md | 17 stories | Ready (parts Blocked: ADR-0003) | 1 |
| [Input and bindings](input/EPIC.md) | Foundation | 1 Input and bindings | input-and-bindings.md | 34 stories | Ready | 1 |
| [Interface foundation and the kit](interface-kit/EPIC.md) | Foundation | 29 Interface foundation | interface-foundation.md | 43 stories | Ready | 1 |
| [Title screen](title-screen/EPIC.md) | Presentation | 35 Title and system menus (Title mode only) | game-flow.md | 5 stories | Ready (story 005 Blocked: no route to quit) | 1 |
| [Sound playback and mix](sound/EPIC.md) | Core | 36 Sound playback and mix | sound-playback-and-mix.md | 34 stories | Ready (parts Blocked: ADR-0001) | 1 |
| [World structure and area loading](world-structure-and-loading/EPIC.md) | Core | 3 World structure and area loading | adr-0008-scene-management-and-area-loading.md | Not yet created | Ready (parts Blocked: ADR-0001, ADR-0003) | 2 |
| [World queries, bodies and navigation](world-queries-and-navigation/EPIC.md) | Foundation | none of its own (Platform) | architecture.md | 16 stories (18 owed) | Ready (parts Blocked: ADR-0001) | 2 |
| [Place pipeline](place-pipeline/EPIC.md) | Foundation | none of its own (Platform); serves the owner's goals for places (adr-0001-how-places-are-made.md) | adr-0001-how-places-are-made.md | 78 stories | Ready (021 and 022 unblocked by ADR-0020; 068 to 078 added for ADR-0020; 055 Blocked: ADR-0003) | 2 (spine, kits), 4 (generators, puzzles) |
| [Period rendering and the render bridge](period-rendering/EPIC.md) | Core | 4 Period rendering | adr-0002-rendering-path.md | 36 stories | Ready (parts Blocked: ADR-0001, ADR-0014; 032 to 036 added for ADR-0020) | 2 |
| [Heroes and party](heroes-and-party/EPIC.md) | Core | 7 Heroes and party | heroes-and-party.md | Not yet created | Ready (parts Blocked: ADR-0003) | 2 |
| [Party movement and the party view](party-movement-and-view/EPIC.md) | Core | 2 Party movement and camera | party-movement-and-camera.md | Not yet created | Ready (parts Blocked: ADR-0001, ADR-0003) | 2 |
| [HUD](hud/EPIC.md) | Presentation | 30 HUD | hud.md | Not yet created | Ready | 2 |
| [Measuring and the benchmark](measuring-and-budgets/EPIC.md) | Foundation | none of its own (Platform) | adr-0013-performance-budgets-and-the-reference-machine.md | Not yet created | Ready (parts Blocked: ADR-0003, ADR-0014) | 2 |
| [Hero actions](hero-actions/EPIC.md) | Feature | 8 Hero actions | hero-actions.md | Not yet created | Ready | 3 |
| [Hits, damage and defence](hits/EPIC.md) | Feature | 9 Hits, damage and defence | hits-damage-and-defence.md | 36 stories | Ready (007 on waits for world-queries' MoverRegistry) | 3 |
| [Conditions](conditions/EPIC.md) | Feature | 10 Conditions | conditions.md | Not yet created | Ready (parts Blocked: ADR-0003) | 3 |
| [Creature behaviour](creature-behaviour/EPIC.md) | Feature | 12 Creature behaviour | creature-behaviour.md | 6 stories (101 to 106, ADR-0020's activity; core not yet created) | Ready (parts Blocked: ADR-0001, ADR-0014) | 3 |
| [Creature roster and threat reading](creature-roster/EPIC.md) | Feature | 13 Creature roster and threat reading | creature-roster-and-threat-reading.md | Not yet created | Ready (parts Blocked: ADR-0001, ADR-0014) | 3 |
| [Figures](figures/EPIC.md) | Presentation | none (Figures) | adr-0014-figures-light-shadow-and-animation.md | Not yet created | Blocked: rests on ADR-0014 (Proposed) | 3 |
| [Combat presentation and feedback](combat-presentation/EPIC.md) | Presentation | 31 Combat presentation and feedback | combat-presentation-and-feedback.md | Not yet created | Ready (parts Blocked: ADR-0014) | 3 |
| [World state and object identity](world-state/EPIC.md) | Foundation | 26 World state and object identity | world-state-and-object-identity.md | Not yet created | Blocked: rests on ADR-0003 (Proposed) | 4 |
| [Save and load](save-and-load/EPIC.md) | Core | 27 Save and load | adr-0003-what-a-save-can-identify.md | Not yet created | Blocked: rests on ADR-0003 (Proposed) | 4 |

## Gaps

- System 26 World state and object identity has an approved GDD but no registered requirement ids; `/architecture-review` must register them.
- Systems 3, 4, 27, 28 and 35, and Figures, have no GDD; their epics stand on their decision records (and, for the title, on game-flow.md's Title mode).
- Three requirements have no Accepted record at all, only a Proposed one: TR-movement-017, TR-roster-016 (ADR-0001); TR-feedback-005 (ADR-0014). There were eight until ADR-0002 was accepted on 2026-12-13: TR-feedback-004, -006 and -008 are now wholly covered by it, and TR-feedback-009 and -014 are covered by it with a part still resting on ADR-0014.
- Producer review PR-EPIC (2026-12-13): CONCERNS, accepted under the owner's standing leave. (1) Milestone 1's title needs the Milestone 1 slice of nine epics, so its stories are sequenced across epics, not one epic at a time. (2) Six epics span milestones (frame loop, input, sound, heroes and party, HUD, world queries); each story names its milestone. (3) Events and the title are small epics, kept apart because they are separate modules. (4) Four epics are wholly Blocked and eleven in part; Milestone 2 cannot end without ADR-0002, which sits on the critical path. (5) No dated timeline or measured pace exists; the roadmap's session estimates (Milestone 1 already called optimistic) are the only capacity figure.
- Update to item (4), 2026-12-13, after ADR-0002 was accepted the same day: no epic is Blocked on ADR-0002 now. Period rendering moved from wholly Blocked to Ready in part; the interface kit and data and text have no Blocked part left. Three epics are wholly Blocked (world state and save and load on ADR-0003, Figures on ADR-0014) and fifteen are Blocked in part on ADR-0001, ADR-0003 or ADR-0014. Milestone 2's picture now waits on period-rendering stories, not on a record.
