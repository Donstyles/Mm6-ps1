# Lantern Ward playtest

Use Godot 4.7.2 on Linux and run `python3 tools/market/build.py --test --play`. The chapter has its own save in the Folded Kingdom user directory. The test runner isolates saves through a temporary data directory.

![Campaign title with the moon over the temple](campaign-title.jpg)

Add `--campaign` to test the project title. Check New game with an empty slot, Load after lighting a fire and both choices on the restart prompt. A save with an unknown version must disable Load and survive cancelling a restart.

![Formation before descent](form.jpg)

## Market Cross at night

![The street from the south approach](night-market.jpg)

Walk north between the braziers. The paving should stay readable through the gap between the fires. Watch the stairs as the nearest lamps change. Pools of light should fade at the edge of the lit area. Cold bowls stay blue until kindled. Smoke should rise only above burning braziers and stop when the watch is paused.

![Temple steps during a 4∶3 walk](temple-approach.jpg)

Turn left to Sable. The panes should be brighter at the wick and dark along the cap. Check that the red awning and Sable’s face are still visible. The 3D view targets 640×360 at widescreen while parchment and lettering use the display resolution.

![Lantern glass at the clothier’s counter](lantern-glass.jpg)

## Parchment review

Use the [second interface study](../../../../prototypes/interface-mockup/README.md) and [art bible](../../../../design/art/art-bible.md) alongside these in-engine captures. Earlier playtest images below document individual encounters and may show older interfaces.

![Pause sheet at Market Cross](parchment-pause.jpg)
![Sable’s counter](parchment-shop.jpg)
![The journal opened to the first watch](parchment-journal.jpg)
![Preferences on the General page](parchment-preferences.jpg)

With the market prepared by the build command above, run `bash tools/market/check_stationery.sh /tmp/ward-frames` on Linux with Xvfb, xauth and Mesa installed. Omit the output directory to check without keeping images. Each resolution uses its own temporary save. The CI check samples 28 screens and gameplay states at 1152×648 and 960×720 and fails on missing frames, engine errors, loss of light paper or too little dark ink. A separate check on the district frame samples shadows, lit paving and amber highlights below the interface.

Inspect the images for clipped names, notes crossing rules, key legends covering labels and pale text on vellum. Check that the pointer and underline follow focus with the keyboard and controller. Check oak edges and brass mounts against the camp study and health and mana against the plaque study. The color samples cannot check typography, positioning or focus behavior.

The shared drawing helpers live in `src/market/display.gd`. Use the paper board for menus, slips for field notes and brass for physical keys. To regenerate the surfaces, run `godot --headless -s tools/market/stationery.gd` followed by `godot --headless --import`.

### Focus and restart

![Keeping progress selected when restarting](parchment-restart.jpg)

1. Press Pause and use Up to wrap from Resume to Preferences. Check that the pointer moves, then press Enter. Press Esc to return.
2. Select Restart watch with the D-pad and A. Move the mouse over Start a new watch and press A without clicking. The watch should survive and the game should return to Pause.
3. Talk to Sable. Use Up and A to leave, then speak again. Down and A should take the coal and track the ring. Repeat on keyboard with Down and Enter in a fresh watch.

### Leaving a watch

Choose **Save watch** on the pause sheet. Verify the destination matches the checkpoint after reopening. E, Enter or A defaults to **Keep playing**. Use Down and confirm to exit on desktop or return to the title in the browser or campaign. Verify that cancelling or a failed write never exits the game.

![Manual checkpoint with the market as the destination](parchment-saved.jpg)

### Interrupted checkpoints

![Retrying a write from the pause sheet at 4∶3](parchment-retry.jpg)

The walkthrough blocks temporary writes in an isolated profile. It checks that failed staging preserves the prior primary and backup, that retrying identical data replaces the old watch, and that resuming from pause clears the warning only after a successful write. The rendered check forces the warning for layout review. These are separate checks. Two file renames are still separate operations, so this does not simulate power loss between them.

### Following a journal entry

![Watchfire list with the first bowl lit](parchment-fires.jpg)
![Seals recovered in the Cistern](parchment-seals.jpg)

Open the book immediately after starting. Once the first survey appears, use View map, then close the map and check that the same page stays open. Repeat with a controller using X then B. After reaching Rillbank, check that Tab changes sections and tapping Watch returns to the first page. Open the Cistern page after each victory and verify the check beside the matching seal.

### Reading combat and the last bell

![Merren’s warning and party conditions](parchment-warning.jpg)
![Touch controls and the expanded map at 4∶3](parchment-touch.jpg)

At the west court, look at Merren until his name appears. Stay outside the hammer ring and check the countdown. Step inside and check that the warning changes to red ink. The test captures use simulated conditions on two heroes to exercise stacking. Check that the labels stay over the right hero and leave the attack controls clear.

<details>
<summary>Ending screen after ringing the bell</summary>

![The four heroes beneath the bell](parchment-homecoming.jpg)

Check that the bell remains visible through the reveal and that the four portraits match the party. Use the ring route to hear Iven’s answer. Tap Return to the market to finish.

</details>

## Finding the watchfires

![The cold bowl at Market Cross](blue-moths.jpg)

![Moths dispersing as the flame catches](flight.jpg)

1. Start a watch with default settings. The bowls at Market Cross and the temple should both be visible from the street. Follow the cold light and check Sable’s directions against the journal.
2. Light a fire, pause while the wings scatter and resume. Only the other two bowls should retain the blue light. Reload and verify the first fire burns without replaying the flight.
3. In Exploration, enable the compass and larger corner map. Check that the touch buttons work independently of the map at 4∶3. Disable hints, reload and verify that the district name remains visible.

## Routes to check

1. Walk to Sable at the red awning. Accept the coal. Ward the shade and light the burial fire while it recoils. Light the other two bowls and ring the uphill bell.
2. On another watch, select the ring route, travel downhill to the south well and return the ring at the graves. Check that the second bell answers and the shade never attacks.
3. At the formation screen, rename a hero, cancel and use the temple bell again. The draft should be discarded. Choose a new party, descend, win a seal and reload. The party and the first seal should persist at the lift.
4. Test combat in both orders. Guard a blow, dodge another, then let a hero fall and use Mercy. Confirm that depleted mana blocks a skill while attacks remain available. Stand on the lift for recovery.
5. Present both seals at the northern doors, walk across the span and ring the last bell. Return to town and reload. The lift should remain available.

![Sunfire lands during the keeper’s warning](sunfire.jpg)

## Coverage

The headless tests exercise the market routes, first-party and customized formation data, malformed and legacy saves, controller and touch events, real movement over the town and court collision, and completion after reloading between keepers. The screenshots are from Godot running under Xvfb. The [Windows workflow](../../../../.github/workflows/ward-windows.yml) launches the export headlessly and runs simulated controls and chapter tests in the editor. Visible Windows graphics, physical controller and phone behavior still require [direct testing](../../lantern-ward-playtest.md).

## Trade and equipment

![Sable’s counter](shop.jpg)

Open the oak chest beside the blue awning and confirm that it stays open after reloading. Each new watchfire adds eight coins. Speak to Sable again and buy an accessory. Confirm that you can sell a spare but cannot sell the only copy while a hero wears it. Defeat a keeper, return to market and sell the amber. The other chest stands east of the temple near its front pillars.

![Satchel with the mantle on Aldith](bag.jpg)

## Rillbank

![The closed north gate from inside the ward](port.jpg)

Try the gate before climbing the timber walk. Walk up the middle of the arch to check collision. Backtrack to the fork and take the ramp.

![The wall walk under the moon](walkway.jpg)

Open the sluice at the crest and follow the flume downhill. At the foot of the walk, turn toward the illuminated windows. Check that the wheel is turning and the water grows louder as you approach.

![Working waterwheel and the second lever](wheel.jpg)

Pull the lever twice. The gate rises and the party receives one pin and fourteen coins in total. Walk uphill through the gate, reload and walk back down through it. Restart watch should close it and empty the satchel.

## Amber Glen

![Bell bridge seen from the lower road](span.jpg)

At the bottom of the mill ramp, keep walking downhill. Listen for the bell theme on the approach. Check for an unobstructed view along the bridge and a waterfall on your left.

![Crossing from the ravine to the grove](cross.jpg)

Rest at the spring twice and check that all four heroes still receive only eight additional mana apiece. Close and reopen the game. The watch should resume beside the lit spring. The pause menu can still return the party to the market.

![Resting at the spring](rest.jpg)

Create a party after resting and check the increased mana in formation and in the Cistern. Restarting the watch clears the blessing.

![The lit shrine after dawn](autumn.jpg)

## Cinder Ring

![The hart at the start of its charge warning](challenge.jpg)

Walk around the spring and continue north. Before forming the party, try backing out of the roster and walking back in. Confirm a party with a Warden. The next time you visit the Cistern the same party should be present.

![Stepping away from the locked course](profile.jpg)

Step sideways during the warning. Check that the warning stays fixed and the charge misses. Try a second charge with Guard. Retreat south, return, then allow the party to fall and check the return to the spring if you rested there.

![The lowered antlers and the locked lane](charge.jpg)

Defeat the hart, check the bracer and thirty coins in the satchel and reload. The clearing should stay quiet. A new watch restores the hart.

## Rowan of the Ash

![Rowan beside the east trail](rowan.jpg)

Walk around the spring, then turn east before the Cinder Ring. The candles lead to Rowan. Approach before choosing a party to open formation. Backing out should leave you beside the teacher. With an existing roster the lessons open directly.

![Training menu with individual pupils](lessons.jpg)

Train the first hero in Fleet Hand. Check the recovery time after release. Switch to Oak Stance and check incoming damage and the unchanged purse. Select a different pupil and check that the twelve-coin price returns. Reload to verify individual styles.

## Party journal

Open with J, D-pad Up or Log. A fresh watch should show only Lantern Ward. Check both versions of the graveyard entry and the closing lines after bringing both seals to the Heart. Opening the book during a charge should pause the warning until the book closes.

![The watchfire record](book1.jpg)

Meet Rowan, close formation without training, then reload. The account of Rowan should remain. A save from before the journal was introduced can infer Rowan from a learned style and the Cistern from a seal or an underground save.

![Rowan’s teaching recorded in the journal](book6.jpg)

## Survey map

The screenshots below show the opening view and a staged local survey to check scale, orientation and terrain colors. The walkthrough separately follows the streets on foot, checks that the glen starts hidden, reloads the wall walk and opens both sheets from the lift.

![The optional guide and large corner map with touch controls](parchment-bearing.jpg)

Open with G, D-pad Down or a tap on the corner map. Pan to the edge, try each scale and recenter. Check that the arrow points up when facing north. The survey sketches nearby streets even across walls. Only a visit underground makes the second sheet available.

![Hill Country at the closest scale with a red cross](parchment-survey.jpg)

Place a cross with F or RB. Move the cursor off surveyed ground and try again. The original cross should remain. Check drag release, the wheel at each zoom limit and the edge pointer with the mark outside the map. Visit the lift and put a second cross on the Cistern sheet. Checkpoint, reload and verify that each sheet still has its own mark. Erase one with R or LB and check that the other survives.

## Rowan’s school

Talk to Rowan east of the spring. Leave without inviting the teacher and check that the terrace stays empty. Invite with R, controller Y or the banner, then reload or cross the bridge toward town.

![Invitation at the glen](invite.jpg)

Climb the market steps and turn left on the landing. Check that the practice racks and teacher have collision. Resetting the watch should clear the school and put Rowan back in the glen.

![The new school at dawn](terrace.jpg)

After defeating the hart, select a trained hero and start Three Cuts. Try an early strike, a timeout and a cancellation. A successful attempt changes only that hero’s mastery. Switch styles and reload to check the improved bonuses. The walkthrough uses keyboard, simulated controller and touch events for the three parries.

![The parry window](drill.jpg)

## The Bower Lift

From the glen, follow the turquoise lights west of the shrine trail. Inspect the chain to read the clue. The lever should be unreachable through the back wall.

![The chain seen from above](chain.jpg)

From the Cistern, face the dial among the organ pipes and use the lift. The ride should finish even if a menu key is pressed midway. Taking this route before visiting the spring should leave maximum mana unchanged.

![The dial in the east court](organ.jpg)

Reload at the upper landing. Open The Bower Lift in the journal and press G. Look for the lift name above the diamond. Zoom in and use Y to see the Glass Court. Tap View Amber Glen to return. The party, scale and both crosses should stay put. Before the chain comes off there should be no way to trace this shortcut.

![Upper landing near the spring](upper-lift.jpg)
![Lower landing beside the Glass Court](lower-lift.jpg)

Take the lift down again. A cleared court should remain empty. Walk west from the landing to reach the central crossing. The walkthrough follows this route with both seals before visiting the Heart.

![Path from the birches](bowerpath.jpg)

## The two courts

The frames here use staged positions and attack timings. The walkthrough fights both keepers with party actions. It backs out of the second toll, flees the west court, returns to rest and defeats Merren before reloading at the lift.

![Merren on his wheeled chest](collector.jpg)

The larger ring should appear after the hammer lands if Merren has half his health or less. Check that the warning changes when the party steps clear.

![The wider second toll](shock.jpg)

Orra’s pipes open as the organ chord builds. Her first ring remains where the party stood when the chord began. Check the warning, open the journal during the windup and close it again.

![Orra conducting the first note](canticle.jpg)

Sidestep, then watch for the close-range chorus around Orra. The walkthrough also retreats to the crossing, takes a direct hit on the next attempt and checks armor mitigation.

![Stepping clear of a glass note](sidestep.jpg)

## The Drowned Choir

![East path from the spring](choirpath.jpg)

Follow the paired paving stones and turquoise lights east from the spring. Walk all the way through the aqueduct. Check that the closed bars keep you out of the eastern chamber. Use the green stone beside the entrance and watch the four names appear. Try with the sound off. Compare the number of diamonds hanging above each bell.

![Three bells and two notes of the hymn](nave.jpg)

The walkthrough tries a wrong note, rings Rain and reloads. It then completes River, Reed, River, walks through the raised gate, claims the crown and uses the font to reach the spring. The health increase must survive formation, the Cinder Ring and a trip down to the Cistern. Restarting the watch must reset the puzzle and reward.

![Rain beside the waterfall](rain.jpg)

These views use staged camera positions and note counts. The walkthrough uses normal movement and interaction for the route from the spring to the crown.

## First-person combat

The safe Cistern crossing is the test floor. The walkthrough rehearses each weapon there, pauses during windup, checks release and drops the active hero to zero health. The camera should switch to a living hero. It also checks that commanding a second hero leaves the first action running.

![Guard raised against Merren](wardenhit.jpg)

![The Hewer preparing Sunder](hewerwind.jpg)

![Longshot drawn](outriderwind.jpg)

These shots use a staged first slot and a reset keeper for each calling. Compare the drawn string before and after firing, the edge of the shield while guarding and the axe head in mid-swing. The forearm should stay connected throughout.

## Painted portraits

![Face and calling choices at formation](faces.jpg)

Use F, controller X or Next face. Change calling without changing the portrait. Cancel once, then confirm a selection and reload after earning a seal. Existing formations without a portrait field use the original four faces.

![Ready in the west court](facesbattle.jpg)

An acting face lasts until release. A blow that costs health interrupts the expression for 0.4 seconds. At a quarter health, a battered portrait replaces the resting face. A fallen hero stays down until raised. The first shot uses the default four, the second stages four different states to check their legibility.

![Down, battered, hurt and acting](states.jpg)

The runtime copy of the atlas matches `design/art/reference/generated/sheets/portraits-plate-size-1080p.png`. The design directory is excluded from Godot imports. If the sheet layout changes, check the cell dimensions and spacing in `src/market/portraits.gd`.

## Checkpoint recovery

The walk uses an isolated user directory. It blocks the temporary file, verifies the previous checkpoint still loads, removes a required final section, recovers from the backup and checks that a newer version is protected. The project launch test also checks recovery through Load and cancellation without rewriting the file.

Run `python3 tools/market/check_web_storage.py` with the Web export template, Python Playwright and Chromium installed. It builds a small Web project with the chapter's actual save modules. The first page writes one and then two watchfires. A reload checks both fires and simulates a damaged checkpoint. The last reload must recover the first fire. The test only serves temporary files on a random loopback port and uses a fresh browser profile.


## Silk Weir

![West across the rope walk](weirwalk.jpg)

Walk through the falls, cancel party creation and re-enter. Watch the first three shadows, pause in mid-flight and dodge across the line. The second volley should turn 90 degrees. Face a net and use it. Reload before cutting the second net. The first young moth should be free and the other should still be caught.

![The Veilwing before the first volley](veilwing.jpg)

On the rescue route, check for both young flying and the Silkward indicator. A lethal hit should leave one health. Another should drop the hero. Rest to restore the protection. In a separate watch, take the bounty instead and check the purse, amber, journal and empty chamber after loading.

## The Heart and the homecoming

![The final causeway](heart.jpg)

Try the gate before earning both seals. After clearing both courts, place the seals, pause halfway through the opening and resume. Reload before reaching the bell and walk north from the lift. The road should remain open and the journal should still distinguish the crossing from a completed ending.

![The bell swings over the city](peal.jpg)

Use the bell, close the scene with Back and check that the camera returns to the party. Use the bell again. The ending shows the chosen portraits, names and callings. Return to the market. A watch reconciled with Iven should have paired handbells on every cord.

![Homecoming in Lantern Ward](homecoming.jpg)

Decline Sable’s invitation once and speak to her again. Resting should restore every hero and open the shop. Check that the journal remembers the visit, the counter offers rest after reloading and a new watch clears the decorations.

## Device settings

![Gamepad sensitivity and dead zones](settings.jpg)

Pause with a warning active, open Settings and try each page. Change look speed and invert one axis on just one device. Save, resume and check the warning has not advanced. Reopen, reset one page and confirm the others keep their values. Drag a slider with one finger while dragging elsewhere with a second. Only the first finger should change its value.

Check the lantern and weapons at 55° and 90°. Disable camera motion and full-screen flashes. Walking should leave the view level, incoming hits should still show wounds and the ending should keep a fixed camera. Reload and restart an expedition to check the preferences survive both.

## Stoneleaf Quarry

Ride the bell lift down and turn south. The tunnel should open into the quarry without a loading screen. Check the rails on the map. All three creatures must keep moving when you turn away.

![Ore hoists above the quarry track](quarry.jpg)

1. Face Needlejaw. Let one bite through without armor. Check the poison clock and the first tick after three seconds. Let a second bite refresh the timer. Back through the tunnel and check the poison follows you. Walk to the lift to clear it.
2. Follow the line from the Hedge-slinger. Change direction after the line locks, then stand still for a second throw. Check the movement penalty and pause with the journal. Both the timer and the drums should stop.
3. Approach Mossback. A charge should interrupt the front hero without preventing the other heroes from attacking. A second daze during the six seconds of Steadied should fail. Check the visible weapon follows the remaining heroes.
4. Take the Stoneleaf under the wheel and reload. The gift stays on the party. Clear the quarry for 18 coins and one amber. Rest and clear it again to check that the pack returns and the bounty does not.
5. The automatic walk also places the seals, reloads the open Heart, rings the last bell and returns to town with the quarry rewards.

![Needlejaw on the tracks](needlejaw.jpg)

![The Hedge-slinger with a loaded sling](hedge.jpg)

![Mossback beneath the winding wheel](moss.jpg)

## The Sunken Ford

Follow the blue lights east from the middle of the quarry. Approach from the west, stop at the entrance and look at the Fordbeast. Check the danger estimate with the starting party, then with better equipment. Turn away for two seconds and look back. Pause during the estimate and check that its timer stops.

![First view from the western pier](ford.jpg)

* Let the beast rear up and stamp. Check a guard, a retreat out of the ring and a hit against all four heroes. The last case should use each hero’s own armor.
* Move in close. Step back from a sweep, then close again and strike the exposed jaw. Check the different damage against the closed shell.
* Try walking through before defeating the beast. The crossing opens after the fight and stays open if you leave first and claim the shell on the next visit. Reload and verify the bonus applies to all heroes exactly once.

![The stamp threatens the entire party](stamp.jpg)

![The tusks turn toward the side of the bridge](tusks.jpg)

## The company

Inspect the same hero before and after equipping an accessory, learning a style or earning mastery. Check recovery times on Fleet Hand and spell costs with a sapphire pin. The screens below show a trained company and a party in trouble.

![A trained Warden at the lift](company.jpg)

![The company records the current wounds of a Hewer](conditions.jpg)

1. Select the second hero and move them forward at the lift. Reload and verify their name, face, calling, item and training moved together.
2. Enter a court. Inspect a wounded hero and try to change the order. The fight must stay still and the formation must be unchanged.
3. On touch, select a hero through the satchel and go back. The satchel must highlight that same hero. Check controller bumpers as well as keyboard Q and E for adjacent moves.

## Tarn’s forge

![Tarn at his stall](smith.jpg)

![The amber quote before committing to an upgrade](forge.jpg)

1. Walk east from Sable’s stall and talk to Tarn. An undiscovered pattern should give directions and leave the purse alone.
2. Collect the Stoneleaf and equip a mantle. Offer coins and cancel. Offer amber and confirm. Check the satchel, journal and Company screen, then reload. The mantle and Stoneleaf together grant eleven armor before training.
3. Sell the last bracer after working Mill chain and buy it back. Check its damage bonus is still nine. Check that the sapphire pin discount with Choir wire never lowers the mana cost below zero.

## Remedies in Amber Glen

![Glassreed by the bridge path](glassreed.jpg)
![Sunlace toward the Drowned Choir](sunlace.jpg)
![Starbells on the path to the lift](starbells.jpg)
![The journal after all three harvests](remedies.jpg)

1. With only Glassreed, treat a poisoned and hobbled hero. Expect poison to end and movement to remain slow.
2. Harvest the other flowers. Check one cup per harvest, bare stems after reloading and three entries on the herb page. A new watch restores all the plants.
3. In the quarry, use one cup to treat two conditions. Check the right hero, then try another dose at full health. The second cup should remain in the bag.

## Iven’s brew

![Sable offers Iven’s book](herbal.jpg)
![All three plants identified and stronger tea learned](brew.jpg)

1. Leave the book at the counter, then take it by touch. Read the page in the satchel and verify that the book takes no inventory space.
2. Collect the flowers and reload. Check the three cures. The party can only learn the brew at Sable’s counter.
3. Learn the brew, reopen the page and check that no cups were spent. Reload and give tea to a living hero missing at least 60 health. Expect 60 health restored.
4. Repeat with all flowers picked before taking the book. Check that the lesson is available immediately.

## Controller hardware check

![Controller monitor with synthetic input](controller.jpg)

The automated test sends synthetic events through Godot. It cannot certify hardware. For a hardware run, record the controller model, connection type, operating system, game build and any unmapped or stuck input.

1. Pause and open Preferences, Gamepad, Test controller. Check both axes of each stick at rest and through a full circle. Compare raw input with the response after the dead zone.
2. Tap each of the 13 buttons once, including a short B tap. Check that each label highlights independently. Move both triggers slowly through the two thresholds, separately and together.
3. Hold B to leave. Verify the page values did not change. Play, disconnect the active controller, verify pause, then connect a second device and press Start. Verify walking, sprint, turning and both combat triggers on the new device.
