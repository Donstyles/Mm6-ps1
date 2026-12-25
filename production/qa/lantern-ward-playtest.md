# Lantern Ward • Playtest week

**Scope** — The standalone chapter from the night market to the last bell. The campaign title has its own entry and cancellation tests. Use the same export for each participant on a given platform. Each export’s [feedback card](../../tools/market/PLAYTEST.txt) carries a platform and a short digest of the playable files. Rebuilding can change that ID.

## Decisions for this session

| Earlier question | Working decision | Evidence that would reopen it |
|---|---|---|
| Market, torch and spell light, shadow softness | Keep the cold night, warm local light and current shadows. Preserve full resolution parchment. | Someone can’t distinguish an unlit bowl, Sable’s awning, a hazard or a step during normal play. |
| Creature shading and shadows | Keep the existing figures for this session. [ADR-0014](../../docs/architecture/adr-0014-figures-light-shadow-and-animation.md) remains proposed. | A tester loses a moving enemy against the ground or misses a warning because the pose is unreadable. |
| Map design | Keep the north-up ink survey, drawn bearing, journal links and player cross. | The player repeatedly walks the wrong way after consulting a discovered landmark. |
| Permanent death | Keep knockdown, Mercy and rest. | A tester cannot understand who is down, how to recover or what was lost. |
| Gorge, castle and waterfall studies | Defer those concept choices. The playable falls route still needs traversal checks. | A route or landmark in the chapter itself is blocked or unreadable. |

These are playtest defaults. No new story branches, progression currencies, visual overhaul or save format change is needed to run this session.

## Before players arrive

- **This week** — Run the [build and controls guide](../../README.md) with all three exports. Retain the previous working ZIPs and the IDs from the new ones. Use a disposable OS account or separate browser profile for each fresh run. The desktop builds share the same watch in the user directory. A different extraction folder does **not** isolate saves.
- **Two days before** — Rehearse on the intended machines. On Windows, extract the ZIP, launch the executable with a visible window, test keyboard, mouse capture, Alt+Tab, sound, resizing and reload. On a physical controller use [Gamepad diagnostics](../../src/market/README.md#checking-a-controller), release both sticks, test each trigger, unplug in play and reconnect. Expect pause, no drifting and a deliberate resume. For a phone session check landscape, audio unlock, movement while turning and a full browser relaunch. Record model, OS, input and ID per run.
- **Day before** — Keep the rehearsed ZIPs together. Repeat the first fire, close and reload, a keeper fight and the final return on any replacement build. The host can use the [route guide](evidence/lantern-ward/README.md#routes-to-check). Keep the guide out of the participant’s first attempt.

Hold an affected build for a crash, lost progress, an unavoidable progression block, a control failure with no usable exit, or a required cue that cannot be read. Reproduce in a separate profile before restarting a tester’s watch. Switch to a rehearsed build with a separate profile if necessary. Keep cosmetic notes for after the session.

## Observe without giving away the route

1. **Opening** — Ask the player to begin a watch and describe their next goal. Record time to Sable and the first fire, the first wrong turn and any hint the host gives. After the first fire, ask the player to close and reopen. Check that the lit bowl persists. A checkpoint may move the player.
2. **Navigation** — Ask them to find the next objective using the journal or survey. Note which landmark they use and whether they can return to it. Split the ring and direct confrontation across separate watches. Keep both outcomes.
3. **Combat** — Record a first attempt without coaching. Ask what signalled the incoming blow, which hero was ready and why they chose to act or wait. On a repeat, ask them to try guarding or stepping clear. Compare hits taken and whether they can identify the cue by sound. Record what they actually recognize in the portraits and brass marks.
4. **Return** — On a longer session, check formation, recovery at the lift, both seals, the last bell and a reload after coming home. Mark skipped sections as untested. Do not infer completion from an opening-only session.

## Record one row per issue

| Build ID and platform | Save state and location | Input and last actions | Expected and observed | Repeats | Severity and follow-up |
|---|---|---|---|---|---|
| | | | | | |

Keep player notes separate from engineering results. Record the first point of confusion before suggesting a fix. No automatic telemetry or report submission is required.

## Candidate record

The first local candidate comes from [73fd3b4](https://github.com/Donstyles/Mm6-ps1/commit/73fd3b4) with Godot 4.7.2. These IDs identify the locally packaged files. A separate CI build can have a different ID.

| Export | Local build ID | Verified here | Still needs a person |
|---|---|---|---|
| Windows | `windows-1c67c83a7807` | ZIP and executable identity. [Windows job](https://github.com/Donstyles/Mm6-ps1/actions/runs/51806190317) passed packaged startup on `windows-f12dcb435fda` plus the editor controller simulation and chapter walk with zero failures. | Visible window, frame pacing, audio and real controller |
| Linux | `linux-5ccd56de2d6a` | ZIP, executable identity and extracted startup under Xvfb with software rendering | Hardware rendering, audio and real controller |
| Web | `web-2dafe167a2e9` | ZIP, file identity, full automated pack walk and Chromium entry into the market. Separate browser storage fixture passed seven checks. | Phone controls and persistence on the actual playtest host |

The release command produced 1,700 passing assertions across the campaign launch, systems, simulated controller, source walk and packaged walk. The two walks repeat checks. Both finished with zero failures. Six packaging tests passed. The [render checks](evidence/lantern-ward/README.md#parchment-review) passed 26 checks at each of 1152×648 and 960×720.

To reproduce the release checks, use Godot 4.7.2 with the three export templates and run from the project root on Linux. The browser fixture requires Python Playwright and Chromium. The rendered checks require Xvfb, xauth and Mesa.

```sh
python3 -m unittest discover -s tools/market
python3 tools/market/build.py --test --campaign --export windows linux web
bash tools/market/check_stationery.sh
python3 tools/market/check_web_storage.py
```

**Architecture follow-up** — Running `bash tools/ci/spine_check.sh` against the source from `731684e` reproduced the 17 earlier failure categories. The same check returned zero on `73fd3b4`, as did `bash tools/ci/persistence_call_check.sh .`. The two revisions have identical `tools/ci` trees. This closes the old automated findings independently of the creature design decision. Recheck with the [branch suite](https://github.com/Donstyles/Mm6-ps1/actions/runs/51806190267) after code changes.

**Visibility sample** — `CULLING_EYES=2 bash tools/ci/culling_check.sh` passed 165 checks on a fresh bake. The arrival view and two seeded views matched with culling on and off at all nine places. The test detected a deliberately hidden piece in Hill Town. This samples the place pipeline under software rendering. It does not cover the default 500 seeded views per place or measure physical GPU performance.
