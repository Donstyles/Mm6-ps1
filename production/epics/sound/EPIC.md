# Epic: Sound playback and mix

> **Layer**: Core
> **GDD**: design/gdd/sound-playback-and-mix.md
> **Architecture Module**: `src/audio/` (`Sound`, the AudioRoot Node; `SoundRequests`; `VoiceOutput`, `EngineVoiceOutput`, `VoiceBusPool`)
> **Milestone**: 1 (Technical setup) for requests, voices, the mix and the kit's cues; 2 (The walk) for placed sound, walls and the bed of sound; 3 for a fight's sounds
> **Status**: Ready (parts Blocked: ADR-0001)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories sound`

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

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/sound-playback-and-mix.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Tests run with no audio device and read levels through the recording `VoiceOutput`
