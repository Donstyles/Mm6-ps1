# Lantern Ward • Four-day release review

**Recommendation** — Hold a full *The Folded Kingdom* launch. Prepare *Lantern Ward* as a standalone chapter candidate. The campaign scope, advertised duration, supported hardware and distribution channel still need a release decision. Nothing here authorizes public distribution.

## What players can finish

Players can meet Sable, resolve Iven’s story by either route, tend the three fires, ring the dawn bell, form four heroes, defeat Merren and Orra in either order, use both seals, cross the Heart and come home. The mill, Amber Glen, Cinder Hart, Rowan’s school, Silk Weir, Drowned Choir, quarry, Fordbeast, lift shortcut and gear upgrades add optional routes. See the [player guide](../../src/market/README.md) and [walkthrough tests](../../tests/market/walk.gd).

## What the larger game still needs

The [roadmap](../roadmap.md) and [scope tiers](../../design/gdd/game-concept.md#scope-tiers-if-budgettime-shrinks) describe a five-to-eight-hour campaign. A completed chapter run cannot establish that duration. The chapter has one principal dungeon complex, the Cistern, with connected courts and side areas. It does not establish a second independent dungeon, a sanctuary with the sealed Heart visible from the start, or three complete regional loops at campaign scale. The two keepers and other bosses are playable. Their presence does not establish two fully staged villain arcs or the five planned shared creature skeletons. Do not promise those counts or that playtime.

### Coverage of the 47 design systems

The numbers refer to the [systems index](../../design/gdd/systems-index.md). The index tracks design work. This table describes what is in the portable chapter. A playable implementation alone does not establish campaign completeness.

| Systems | In the chapter | Gap or decision |
|---|---|---|
| 1, 2, 5, 6 | Movement, looking, interaction, pause, touch and controller input | Fixed action bindings. No player-facing rebinding in this export. Check controller disconnect and keyboard focus on target hardware. |
| 3, 4, 14, 20, 45 | Baked town, linked routes, lifts, gates, regional hazards, night fog and dawn | No general regional weather cycle. Measure frame pacing on the minimum PC. |
| 7–11, 18, 19 | Four heroes, six callings, skills, conditions, gear, training and mastery | Spells are tied to the available actions. No general spellbook or full school progression. Judge timing and readability in a human run. |
| 12, 13, 17, 39, 47 | Authored encounters, attack cues, threat labels and encounter resets | Broader creature population and staged villain introductions remain campaign work. Creature presentation ADR-0014 remains proposed. |
| 15, 16, 21, 38 | Recovery, the market, returning characters, the Heart and homecoming | The market serves as a local hub. The sanctuary and region-scale story remain incomplete. |
| 22–25 | Trading, forging, equipment, herbs, consumables, loot and resource costs | Player economy pacing across a full campaign remains unmeasured. |
| 26–28, 35 | One watch, backup recovery, restart protection, preferences, manual checkpoint and exit | No multiple save slots. Desktop campaign and standalone share one watch per user data directory. The web build needs persistent site storage. |
| 29–34, 40, 41 | Parchment HUD, combat feedback, party menus, map, service screens, journal and travel hints | Observe a first-time player without prompting. Record the first missed cue or dead end. |
| 36, 37, 42, 43 | Music, sound cues, volume, motion and flash settings, larger map and optional guidance | English text is embedded in scripts and data. Translation, text scaling and separate mix controls are absent. Check cues without audio. |
| 44, 46 | Store integration and set-piece stealth are outside Tier 1 | No store services promised. Pick the actual distribution channel before preparing its listing or installer. |

## Four days out

The strongest visual thread is the shift from amber lamps against blue stone at night to the same amber in the sky at dawn. Keep the parchment and the change of light. Watch distant silhouettes in the dawn haze. In the quarry, ask a player to point out all three threats before the first hit on a dim display. If a cue disappears, lift the local contrast before changing exposure across the chapter.

| Silk Weir | Cistern |
|---|---|
| ![Muted wing borders and lamp-lit enamel](evidence/lantern-ward/weir-light.jpg) | ![Shield in the cold hall](evidence/lantern-ward/vault-light.jpg) |

These are staged views for judging materials. Use the [walkthrough](evidence/lantern-ward/README.md) to check movement and encounter timing.

The north gate closes the loop from Rillbank to town. The Drowned Choir font leads back to the spring. The [Bower Lift](evidence/lantern-ward/README.md#the-bower-lift) makes a second route between the surface and Cistern once released from the Glass Court. The bell lift is the first route. Silk Weir and Sunken Ford are optional branches. Check that a new player can find the way home without being told which map sheet to open.

## Release plan

| When | Action and exit condition |
|---|---|
| D−5 | Freeze chapter content. Keep a working fallback. Hand out candidate IDs and the [host checklist](lantern-ward-playtest.md). |
| D−4 | On each supported machine, use a fresh profile and an existing playtest watch. Verify startup, readable HUD, audio, focus changes, controller reconnect, save, exit and reload. Record hardware and build ID. |
| D−3 | Have a first-time player complete the opening without the guide. Split the ring and confrontation routes across profiles. Verify combat, both seals, the ending and homecoming reload. Record elapsed time and interventions. |
| D−2 | Fix reproducible blockers only. Repeat affected routes and both persistence tests. Verify the final ZIP, credits, platform requirements, store or download instructions and rollback copy. |
| D−1 | Freeze one tested ZIP per supported target. Rehearse a clean install from the exact delivery copy. Record checksums and a release decision. Hold any target with a crash, lost progress, required unreadable cue or blocked route. |

## Build and verification

Run on Linux with Godot 4.7.2 and matching export templates. Keep the two output directories separate. `--release` packages the player guide and START-HERE.txt. Ordinary exports retain the tester card.

```sh
python3 -m unittest discover -s tools/market
bash tools/ci/spine_check.sh .
bash tools/ci/persistence_call_check.sh .
python3 tools/market/build.py --test --campaign --release --export windows linux web
bash tools/market/check_stationery.sh
python3 tools/market/check_web_storage.py
```

Record whether the Windows run was headless. Simulated input cannot establish physical device behavior. A browser walkthrough on a development server cannot establish storage retention on the final host.
