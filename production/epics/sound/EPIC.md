# Epic: Sound playback and mix

> **Layer**: Core
> **GDD**: design/gdd/sound-playback-and-mix.md
> **Architecture Module**: `src/audio/` (`Sound`, the AudioRoot Node; `SoundRequests`; `VoiceOutput`, `EngineVoiceOutput`, `VoiceBusPool`)
> **Milestone**: 1 (Technical setup) for requests, voices, the mix and the kit's cues; 2 (The walk) for placed sound, walls and the bed of sound; 3 for a fight's sounds
> **Status**: Ready (parts Blocked: ADR-0001)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 34 stories (all Ready), written 2026-12-13

## Overview

Sound plays every sound in the game, places it round the player and keeps the whole of it balanced. Other systems own which sounds exist and when; they ask by name, and Sound decides whether it is heard, from where, how loud, and what is turned down so it can be. When the world stops, the world's sounds stop with it and go on from the same point (GDD Overview).

ADR-0012 makes Sound one Node reached through one narrow base, `SoundRequests`, keeping every GDD rule on our clocks and pushing each frame to a fixed pool of voice buses, each with a panner, made in code at Boot stage 10 under App's prefix. The limiter and the mono switch sit on Sound's own out bus; Master keeps no effects. Tests swap in a recording `VoiceOutput` and read `levels(out)`. Walls are one world ray per start plus at most `wall_rays_max` rechecks a frame (Decision 10).

Milestone 1 needs requests, the voice pool, groups and player volumes, the limiter, and the kit's cues (TR-ui-014), so the title answers a press with a sound. Placement, walls and the listener (from the party view) arrive with Milestone 2's walk; the fight's sounds with Milestone 3.

Risks: Knowledge risk MEDIUM, HIGH for how a lean sounds: every figure so far is a headless measurement and nothing has been heard by ear. Losing or gaining a device in play is still owed a real-hardware check (TR-sound-014).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0012: Sound | One Node behind `SoundRequests`; every rule kept on our clocks; a fixed pool of voice buses with panners; the limiter on Sound's own out bus; tests use a recording `VoiceOutput` | MEDIUM |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-sound-001 | Sounds asked for by name; a request carries placement, optional `pitch` and `from` where the definition takes them; definitions are data | ADR-0012 ✅ |
| TR-sound-002 | Five groups, each a gain applied per voice; five player volumes on formula 1 | ADR-0012 ✅ |
| TR-sound-003 | Importance; the voice budget with `critical_reserve`; Critical never refused | ADR-0012 ✅ |
| TR-sound-004 | Every sound on one of three clocks; held (fade out, keep place) and resumed, nothing restarted; refused while its clock is stopped | ADR-0004, ADR-0012 ✅ |
| TR-sound-005 | Sound ignores world speed except definitions with `follows_world_speed`; those stand still at 0 | ADR-0012 ✅ |
| TR-sound-006 | Music cut under a Stopped level, not in the "no world" modes (a data list) | ADR-0012 ✅ |
| TR-sound-007 | Placement, distance profiles, left/right lean computed by our code; loops sleep beyond `far` | ADR-0012 ✅ |
| TR-sound-008 | Walls: a world ray at start and every `recheck_time`; closed doors solid, creatures not | ADR-0010, ADR-0012 ✅ |
| TR-sound-009 | One room sound per place, three values, moved over `room_change_time`; tail dropped while Stopped | ADR-0012 ✅ |
| TR-sound-010 | Takes and spreads from a chance source a test can fix | ADR-0005, ADR-0012 ✅ |
| TR-sound-011 | Limits per sound by name (`max_instances`, `min_gap`, defaults); one Voices line per speaker | ADR-0012 ✅ |
| TR-sound-012 | Lowering by importance with `duck_gain_floor`, worked out once a frame | ADR-0012 ✅ |
| TR-sound-013 | No warning loops; nothing by sound alone (visible equal, announcement); nothing waits on a sound | ADR-0012 ✅ |
| TR-sound-014 | Stereo/Mono; mute in background; with no device accept and play nothing; a device that appears brings sound back without a restart | ADR-0012 ✅ |
| TR-sound-015 | A limiter on the whole mix at `output_ceiling` | ADR-0012 ✅ |
| TR-sound-016 | Period limits: mono for placed takes, `period_rate`, one echo, walls change loudness only, no Doppler | ADR-0012 ✅ |
| TR-sound-017 | Sources that go away: loops stop over `unload_fade`; a replaced world stops all world and stage sounds at once; nothing saved | ADR-0012 ✅ |
| TR-sound-018 | A sound asked in a frame starts with that frame; 50 ms to leaving the machine (advisory) | ADR-0004, ADR-0012, ADR-0013 ✅ |
| TR-sound-019 | Levels readable in tests; runs with no audio device | ADR-0012 ✅ |
| TR-sound-020 | Sound's own work at most 0.5 ms a frame (proposal) | ADR-0013 ✅ |
| TR-sound-021 | The device's pool: `max_voices` (32, with `critical_reserve`) + `interface_voices` (6) + `music_voices` (2, outside rule 18) + fading sounds held to `fade_spare_voices` (4) | ADR-0012 ✅ |
| TR-sound-022 | Rule 21's announcement made in the frame a Tell-or-above request passes rules 1, 7, 11, 16, heard or not; a caption from it is drawn the frame after the sound starts | ADR-0006, ADR-0012 ✅ |
| TR-sound-023 | Work per frame bounded: each playing Placed sound's wall line at most once per `recheck_time`, none for sleeping loops; each sleeping loop's distance at most once per `recheck_time` | ADR-0012 ✅ |

**Requirements covered by Accepted ADRs**: 23 / 23

### Untraced Requirements

None.

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Room sound through `LoadedPlace.room_sound_view` (rooms come from the baked manifest): **Blocked until ADR-0001 is accepted** (ADR-0012 D9, D14). TR-sound-009's rules are built and tested with a stand-in view now.

## Stories

Stories 001 to 007 are the minimum Sound that Boot stage 10 builds; build them first. Room sound through LoadedPlace (ADR-0001) is not written; story 025 uses a stand-in view. AC-34 (deferred by the GDD) and AC-36 (the options screen's samples, settings-and-options epic) are not written here.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [Sound's data files are checked at load, and faulty definitions are not added](story-001-sound-data-is-checked-at-load.md) | Logic | Complete | 1 (stage 10 path) | ADR-0012, ADR-0007, ADR-0015 |
| 002 | [The shipped sound data loads clean, with stand-in takes for the kit's cues and the options samples](story-002-shipped-sound-data-and-stand-in-takes.md) | Config/Data | Complete | 1 (stage 10 path) | ADR-0012, ADR-0007 |
| 003 | [Formula 1 turns a volume step into a gain, and formula 6 gives one sound's gain](story-003-volume-and-gain-formulas.md) | Logic | Complete | 1 (stage 10 path) | ADR-0012 |
| 004 | [The voice bus pool is built in code under a prefix, with the limiter on Sound's own out bus, and removes exactly its own buses](story-004-voice-bus-pool-built-in-code.md) | Integration | Complete | 1 (stage 10 path) | ADR-0012 |
| 005 | [A sound is asked for by name through `SoundRequests`, and `play` answers at once with the GDD's outcomes in order](story-005-asking-for-a-sound-by-name.md) | Logic | Complete | 1 (stage 10 path) | ADR-0012, ADR-0005 |
| 006 | [A sound asked for in frame N starts in frame N, and a pending start displaced in its frame never takes a voice](story-006-a-sound-starts-in-the-frame-it-is-asked.md) | Logic | Complete | 1 (stage 10 path) | ADR-0012, ADR-0004 |
| 007 | [Sound is set up before it is added, runs on the engine output on the Dummy driver, and tears down leaving no bus](story-007-sound-built-at-stage-ten-wired-and-torn-down.md) | Integration | Complete | 1 (stage 10 path) | ADR-0012, ADR-0005, ADR-0006 |
| 008 | [Each of the five groups is a gain on every voice, and a group or Master at step 0 refuses singles and sleeps loops](story-008-groups-and-player-volumes.md) | Logic | Complete | 1 | ADR-0012, ADR-0015 |
| 009 | [The voice budget ranks by importance, then quietness, then age, keeps a reserve for Critical, and never refuses Critical](story-009-the-voice-budget.md) | Logic | Complete | 1 | ADR-0012 |
| 010 | [World sounds are held when their clock stops and go on from the same place, and world requests are refused while it is stopped](story-010-holds-and-resumes-on-three-clocks.md) | Logic | Complete | 1 | ADR-0012, ADR-0004 |
| 011 | [Music is cut under a Stopped level, but not on the title or in other no-world modes](story-011-music-cut-outside-no-world-modes.md) | Logic | Complete | 1 | ADR-0012, ADR-0004 |
| 012 | [Takes never repeat twice running, spreads stay in range, and a fixed seed gives the same sequence](story-012-takes-and-spreads-from-a-fixed-chance.md) | Logic | Complete | 1 | ADR-0012, ADR-0005 |
| 013 | [`min_gap` and `max_instances` limit each sound by name, on its own clock, and each speaker has one Voices line](story-013-limits-per-name-and-one-line-per-speaker.md) | Logic | Complete | 1 | ADR-0012 |
| 014 | [A Tell or Critical sound lowers what matters less by formula 5, once a frame, above `duck_gain_floor`](story-014-lowering-by-importance.md) | Logic | Complete | 1 | ADR-0012 |
| 015 | [A Tell-or-above request that passes rules 1, 7, 11 and 16 is announced in its frame, heard or not](story-015-the-announcement-heard-or-not.md) | Logic | Complete | 1 | ADR-0012, ADR-0006 |
| 016 | [Mono centres every sound, mute in background fades the mix while places go on, and a missing device never stops the game](story-016-mono-mute-in-background-and-no-device.md) | Integration | In Progress | 1 | ADR-0012 |
| 017 | [Every shipped definition and take keeps the period's limits and the no-warning-loop rule](story-017-shipped-takes-keep-period-limits.md) | Integration | Complete | 1 | ADR-0012, ADR-0007 |
| 018 | [Sound's ban checks find each forbidden engine audio use planted outside the two allowed files](story-018-sound-ban-checks.md) | Logic | Complete | 1 | ADR-0012 |
| 019 | [With 32 loud sounds at once, the mix never passes `output_ceiling`, and the limiter does not pump](story-019-the-limiter-holds-the-ceiling.md) | Visual/Feel | Ready (waiting on the owner's machine and a listener; see story 018 lead rulings) | 1 | ADR-0012 |
| 020 | [A hold's fade has no steps, and opening the pause menu over sounds makes no click](story-020-a-hold-fades-without-clicks.md) | Visual/Feel | Ready (waiting on the owner's machine and a listener; see story 018 lead rulings) | 1 | ADR-0012 |
| 021 | [A sound leaves the machine within 50 ms of being asked, measured on the reference class (advisory)](story-021-latency-advisory.md) | Integration | Ready (waiting on the owner's machine and a listener; see story 018 lead rulings) | 1 (advisory) | ADR-0012, ADR-0013 |
| 022 | [Slot, Party and Placed sounds lean and fade by formulas 2 to 4, and loops sleep beyond `far`](story-022-placement-and-lean.md) | Logic | Complete | 2 | ADR-0012 |
| 023 | [A wall between source and listener lowers a placed sound, checked by one world ray at start and every `recheck_time`](story-023-walls-lower-a-placed-sound.md) | Logic | Complete | 2 | ADR-0012, ADR-0010 |
| 024 | [Over 600 frames, wall and distance checks stay within their rates, and voices never exceed the pool](story-024-work-per-frame-is-bounded.md) | Logic | Complete | 2 | ADR-0012 |
| 025 | [The one Room bus takes the listener's room values, moves over `room_change_time`, and drops its tail while Stopped](story-025-room-sound-with-a-stand-in-view.md) | Integration | Complete | 2 | ADR-0012 |
| 026 | [A removed source's loop fades out, a replaced world ends every world and stage sound at once, and nothing is saved](story-026-sources-that-go-away.md) | Logic | Complete | 2 | ADR-0012, ADR-0008 |
| 027 | [When the hero in slot 3 is hurt, that hero's hurt sound is asked as a Slot sound and leans to 0.15](story-027-a-heros-hurt-sound-is-a-slot-sound.md) | Integration | Ready | 2 | ADR-0012, ADR-0018 |
| 028 | [By ear, a turning lean has no zipper noise and each room sounds like itself](story-028-rooms-and-lean-by-ear.md) | Visual/Feel | Ready | 2 | ADR-0012 |
| 029 | [Sound's own work averages at most 0.5 ms a frame on the reference class, and its idle pool and takes are measured (advisory)](story-029-sound-cost-advisory.md) | Integration | Ready | 2 (advisory) | ADR-0013, ADR-0012 |
| 030 | [Only definitions with `follows_world_speed` change speed with the world, and at speed 0 they stand still without being held](story-030-world-speed-and-standstill.md) | Logic | Complete | 3 | ADR-0012, ADR-0004 |
| 031 | [A performer's sound plays on through a Staged mode while other world sounds are held](story-031-performers-play-through-a-staged-mode.md) | Logic | Complete | 3 | ADR-0012, ADR-0004 |
| 032 | [In the combat room, the pause menu silences the world's groups within 0.1 s and they go on from where they were](story-032-pause-holds-the-combat-rooms-sounds.md) | Integration | Ready | 3 | ADR-0012, ADR-0004 |
| 033 | [The combat room's automated run ends the same with a sound device and without one, and asks for no warning loop when idle](story-033-the-same-run-with-or-without-a-device.md) | Integration | Ready | 3 | ADR-0012 |
| 034 | [In each of the three slowed moments, a tell's crest lands on the release](story-034-slowed-tells-land-on-the-release.md) | Visual/Feel | Ready | 3 | ADR-0012 |
| 035 | [App wires World structure's `area_left` to Sound, so leaving a place ends its world and stage sounds in that frame while interface sounds play on](story-035-area-left-is-wired-to-sound.md) | Integration | Complete | 2 | ADR-0012, ADR-0006, ADR-0008, ADR-0005 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/sound-playback-and-mix.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Tests run with no audio device and read levels through the recording `VoiceOutput`
