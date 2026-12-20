# The Folded Kingdom • Lantern Ward

It is the last watch before daybreak. Seek out Sable beneath the red awning, take her coal and tend three cold braziers. The bell waits uphill. Your watchfires and ending are saved automatically on this device. You return to the market on launch.

## Play

Extract the archive. Open LanternWard.exe on Windows or LanternWard.x86_64 on Linux. For the web version, serve the extracted directory over HTTP (for example, run `python3 -m http.server 7777` inside it) and visit http://localhost:7777. Click or press Enter to begin. Touch works best in landscape.

| Action | Keyboard / mouse | Controller | Touch |
|---|---|---|---|
| Move / turn | WASD / mouse or arrows | Left / right stick | Left pad / drag right |
| Speak, light, ring, confirm | E or left click | A | Use |
| Track the ring during Sable’s offer | F | Y | Second choice |
| Repel the shade | Space or right click | X | Ward |
| Run | Shift | Left bumper | |
| Pause / back | Esc or P | Start or B | II |
| Return to market | Pause then H | Pause then Y | Menu |
| Restart watch | Pause then R, confirm | Pause then Back, confirm | Menu |
| Sound | M | | Menu |

The blue compass stone points toward the nearest unfinished objective. Watchfires heal you. Repel the shade when it comes close and light the burial fire while it recoils. For a peaceful ending, recover Iven’s ring from the well downhill before lighting the burial fire. A failed watch sends you back to Sable and preserves the fires you have lit.

## Build from the repository

Use Godot 4.7.2 on Linux. Run `python3 tools/market/build.py --test` from the root to import the assets, bake hill town if absent, assemble the portable scene and walk the entire quest with a temporary save. Use `--bake` to refresh a stale town. Add `--play` to launch directly. Open `src/market/market.tscn` or run `godot --path . src/market/market.tscn`. The campaign boot scene stays unchanged.

Install matching export templates and add `--export windows linux web` to produce the archives. The output folder defaults to `../lantern-builds`. The shipped sounds are ready to use. Regenerate them with `python3 tools/market/sound.py` using NumPy and FFmpeg.
