# The Folded Kingdom • Lantern Ward

It is the last watch before daybreak. Seek out Sable beneath the red awning, take her coal and tend three cold braziers. The bell waits uphill. Your watchfires and ending are saved automatically on this device. On launch you resume at the market, spring, falls, aqueduct, Bower Lift or Cistern lift.

## Keeping your progress

Open **START-HERE.txt** in the extracted folder for the build ID. Include it when reporting a problem.

Pause with Escape, Start or the menu button and choose **Save watch**. The confirmation shows where you will resume. Choose **Keep playing**, **Quit game** on desktop or **Return to title** in the browser or campaign. Unfinished fights begin again on reload. The game also saves automatically at checkpoints.

![Saving before leaving](../../production/qa/evidence/lantern-ward/parchment-saved.jpg)

A watch resumes at a checkpoint. Progress between checkpoints may be lost when closing the game. If a write fails, open the pause sheet. **Resume and retry save** tries again without restarting. Keep the game open until you see **Watch saved**. If the warning persists, check available storage and write access. Returning to the market changes your location. Restarting replaces the watch.

The game can restore the previous checkpoint if the latest one is damaged. If you see **Cannot read this watch**, choose **Keep file and go back** to avoid overwriting it. On desktop, close the game before copying both `lantern_ward.cfg` and `lantern_ward.cfg.bak` from `%APPDATA%\folded_kingdom` on Windows or `$XDG_DATA_HOME/folded_kingdom` on Linux (normally `~/.local/share/folded_kingdom`). The browser keeps progress in site storage. Use the same browser profile and address and avoid clearing site data.

## Play

![Pausing in the market](../../production/qa/evidence/lantern-ward/parchment-pause.jpg)

Extract the archive. Open LanternWard.exe on Windows or LanternWard.x86_64 on Linux. For the web version, serve the extracted directory over HTTP (for example, run `python3 -m http.server 7777` inside it) and visit http://localhost:7777. Click or press Enter to begin. Touch works best in landscape.

| Action | Keyboard / mouse | Controller | Touch |
|---|---|---|---|
| Move / turn | WASD / mouse or arrows | Left / right stick | Left pad / drag right |
| Speak, light, ring, confirm | E or left click | A | Use |
| Track the ring during Sable’s offer | F | Y | Second choice |
| Repel the shade | Space or right click | X | Ward |
| Inspect heroes | C | D-pad Right | Bag then Company |
| Run | Shift | Left bumper | |
| Pause / back | Esc or P | Start or B | II |
| Return to market | Pause then H | Pause then Y | Menu |
| Restart watch | Pause then R, confirm | Pause then Back, confirm | Menu |
| Preferences | Pause then O | Pause then X | Menu then Preferences |
| Mute | M | Preferences | Preferences |

In conversations and the pause menu, move the brass pointer with Up and Down or the D-pad. Press E, Enter or A on the controller to choose. You can also click or tap a line. Restart prompts start on the option that keeps your watch. Move up to choose a new watch.

Look for the cold blue glow and the moths above each bowl. There is one near Tarn’s stall, one up the temple steps and one west of the market among the graves. Lighting a bowl scatters the moths and turns the light gold. The journal keeps a list of the fires you’ve lit.

![Moths over the market brazier](../../production/qa/evidence/lantern-ward/blue-moths.jpg)

Watchfires heal you. Repel the shade when it comes close and light the burial fire while it recoils. For a peaceful ending, recover Iven’s ring from the well downhill before lighting the burial fire. A failed watch sends you back to Sable and preserves the fires you have lit.

## Checking a controller

Pause, choose **Preferences**, switch to **Gamepad** and press **Y** or **T**. The test shows the active device, both sticks, triggers and all 13 buttons used by the game. A tapped button gains a red diamond. A held button lights gold. Hold **B** for three quarters of a second, press **Esc** or tap **Back** to return.

Release both sticks. **Move** and **Look** should read zero even if the raw readings move a little. If either stays above zero, go back and raise its dead zone. Pull each trigger past the gold marks and release it. In play, unplugging the active controller pauses the game. Connect another and press **Start** to resume.

![Controller test awaiting a device](../../production/qa/evidence/lantern-ward/parchment-controller.jpg)

## Preferences

Pause and select **Preferences**. Use **Q / E** to change pages, Up and Down to select a control and Left and Right to adjust it. On a controller use the bumpers for pages and the D-pad to adjust. With a mouse or touchscreen, select a page and drag a slider or tap a switch.

* **General** controls volume, mute and vertical field of view. Switch off camera motion to remove walking bob and keep the last scene’s camera still. Switch off screen flashes to keep the damage markers without the full-screen tint.
* **Exploration** lets you enlarge the corner map, switch off the short travel hints or turn on the quest compass. The compass tracks your next destination during the watch and on the mill road. It also shows a heading between fights in the combat areas. The compass starts off.
* **Mouse**, **Gamepad** and **Touch** each have their own sensitivity and inversion for both axes. If the view turns or the party moves on its own, raise the corresponding dead zone under Gamepad.

Reset just the current page with R or controller X. Use **Save & back**, Esc or controller B to keep changes. The device saves these preferences in `lantern_settings.cfg` and keeps them when you restart a watch.

## Saving a watch

The game writes `lantern_ward.cfg` and keeps the previous checkpoint in `lantern_ward.cfg.bak` in the Godot user directory. The web build uses this browser’s storage for the site. Keep both files together if moving a desktop watch. A missing or incomplete save can resume from the backup. You may lose progress since that checkpoint.

A watch from an unsupported version stays protected. Choose **Keep file and go back** to leave it untouched. **Replace and restart** begins a new expedition and replaces both generations.

## Build from the repository

Use Godot 4.7.2 on Linux. Run `python3 tools/market/build.py --test` from the root to import the assets, bake hill town if absent, assemble the portable scene and walk the entire quest with a temporary save. Use `--bake` to refresh a stale town. Add `--play` to launch directly. Open `src/market/market.tscn` or run `godot --path . src/market/market.tscn`.

Run `python3 tools/market/build.py --campaign --test --play` to prepare the gate court as well, test the project title and start at The Folded Kingdom. New game asks before replacing an existing watch. Choose Keep my progress to resume it. If the file is unreadable, Load stays unavailable and cancelling a restart returns to the title. Desktop campaign and portable builds share the watch under the same OS account and user data directory. Portable builds open directly on Lantern Ward.

Install matching export templates and add `--export windows linux web` to produce the archives. The output folder defaults to `../lantern-builds` for playtests. Add `--release` for player packages in `../lantern-release`. The shipped sounds are ready to use. Regenerate them with `python3 tools/market/sound.py` using NumPy and FFmpeg.

## Beneath the bell

Choose four callings at the lift, at the entrance to the Cinder Ring or with Rowan, whichever you reach first. Use 1–4 or Up and Down to select a hero, Left and Right to change calling, and N to rename. F cycles the four painted faces independently of the calling. On controller use the D-pad, X for the next face and A to confirm. You can also tap the name and calling fields. Each hero can have any calling. The first living hero takes the next hit. Confirming formation locks the party for this expedition.

| Calling | Attack | Skill |
|---|---|---|
| Warden | Bash | Guard protects the party for 1.55 seconds |
| Hewer | Cleave | Sunder adds 7 damage to follow-up hits for 3.8 seconds |
| Outrider | Arrow | Longshot reaches 23 metres |
| Wayfarer | Thrust | Drain restores health equal to damage dealt |
| Tender | Sling | Mercy raises the first fallen hero or mends the worst wound |
| Scrivener | Spark | Sunfire deals 52 damage |

E or left click attacks with the next ready hero. Space or right click uses that hero’s skill. Scroll to change the ready hero. Press 1–4 to attack with a specific hero, or hold Shift with the number for their skill. Controller triggers fire attacks on the right and skills on the left. Bumpers change the ready hero. On touch, tap the upper half of a hero card to attack or the lower half for a skill. Aim at release. Step outside the warning ring or guard before impact.

In a fight, the weapon shows which hero is ready. During an attack you see the last hero you commanded. You can start a second hero’s attack while the first is still winding up. Watch the cards for each hero’s timing. Portraits react to attacks and wounds. One notch marks half health, two mark a quarter or less. A fallen hero stays on the board until revived.

Merren rolls toward you in the west court. The ratchet clicks as his hammer rises. At half health or below he strikes a second time in a wider circle. Keep backing away until the second toll passes.

In the east court, Orra’s first note marks the ground at your feet. Sidestep the orange shards. She then approaches and sings a chorus centered on herself. Back away or guard. The blue “Outside the ring” cue confirms that you are clear of the current attack.

Defeat the keepers in either order. The west court holds copper and the east court holds glass. Bring both seals to the Heart in the north. Returning Iven’s ring adds four damage to each hit and changes the closing scene. Stepping back into the crossing resets an undefeated keeper. Returning to the south lift restores health and mana. Use at the lift returns you to town.

Party choices, seals and completed expeditions persist. Reloading underground starts you at the lift rested. Restart watch resets both the market and the Cistern.

### Stoneleaf Quarry

Ride the bell lift down and turn south. The rails run through a timber tunnel to a quarry. Hold your aim on a creature for a moment to read its name and danger. Aim when the attack lands. All three creatures can attack at once. The warnings change to **Clear** when you step out of a creature’s path.

* **Needlejaw** bites along a green line. Sidestep as its jaw opens. Poison costs one health every three seconds for 24 seconds. Another bite refreshes the timer.
* **Hedge-slinger** aims ahead of you. Change direction after the blue line stops moving. A stone slows the party for six seconds.
* **Mossback** lowers its horns and charges. Step sideways or guard. A dazed hero loses the current attack and cannot act for three seconds. The blue **Steadied** timer shows how long that hero can resist another daze.

Grab the green leaf under the far wheel for two permanent armor on each hero. You can run past the pack to take it. Defeat all three together for 18 coins and temple amber. Retreat through the tunnel to escape, then rest at the lift to clear wounds. The pack returns after rest or reload. Each reward is yours only once.

### The Sunken Ford

Follow the blue lights east from the middle of the quarry. The Fordbeast stays on the bridge. You can leave by the same arch without being chased. The lift restores an undefeated Fordbeast along with the rest of the pack.

Its stamp hits the whole party. Retreat beyond the circle or guard just before its front feet come down. If you get close to its tusks, back away from the sweep. After either attack the beast opens its jaw. Time your blows to land in that short opening and they will bypass the hard shell. Cross to the far bank for the river shell, which adds three damage to each hero’s attacks and spells. The ford stays open once the beast falls.

### Reading a fight

Look steadily at an enemy to see how dangerous its strongest single blow is to this party. From easiest to hardest the words are **Slight**, **A fair fight**, **Dangerous** and **Not today**. The estimate uses each hero’s maximum health and armor. It stays the same when you are wounded. Check your portraits before deciding to fight, especially when you face a pack.

**Hurt** and **Failing** describe your enemy. Hurt means it has at most three fifths of its health left. At a quarter or less the word changes to Failing.

### The last bell

Use the crystal at the north end of the Cistern to set the copper and glass seals. Once the plinth sinks, walk through the open doors. A lamp-lined causeway crosses the town hidden underneath Lantern Ward. Use the hanging bell in the middle of the round platform to finish the expedition.

The doors stay open if you leave or reload before ringing the bell. Once you finish, you can return to the market or press Back to stay inside the Heart. Visiting the bell again replays the ending. Earlier saves that already recorded an ending keep their progress and have the doors open.

On your return, follow the flags to Sable’s stall. Her welcome and the bells above the street reflect the choice you made at the graves. After sharing her table you can rest for free whenever you trade in town.

### The Bower Lift

In the east court, look for a glowing dial between the organ pipes. Face it and use the lift to release its chain and ride up to Amber Glen. The spring lies east of the upper landing. If you have reached the glen first, the lift stays chained until you free it from below.

The shortcut stays open in both directions. Reloading after the ascent starts you at the upper landing until you rest at the spring or return to town. Reloading underground still starts you at the south lift. Surviving keepers recover when you leave.

## The company

Once your party is formed, press **C** or D-pad Right. You can also open **Company** from the satchel. Select a hero with 1–4, the D-pad or a portrait. When you return to the satchel that hero stays selected.

The sheet shows the selected hero’s current wounds, armor, weapon damage, skill, timing, training and accessory. Damage includes the party’s permanent gifts and the chosen hero’s equipment. Enemy armor and the temporary Sunder bonus can change the final hit. The displayed mana cost includes any sapphire pin. Fleet Hand shortens recovery after the blow.

Use **Q / E**, the controller bumpers or **Move forward / Move back** to change the marching order one place at a time. The first living hero takes single blows. Your party keeps its equipment, training and injuries when moving. Change order outside combat areas or when rested at the Cistern lift. Each move saves the new formation.

## Sable’s counter and the satchel

After accepting the coal, speak to Sable again to shop. Each restored watchfire pays eight coins. The two chests and both keepers have one-time rewards. Temple amber can be sold to Sable. The satchel holds sixteen purchases including worn items. Found rewards always fit.

Open the satchel with **I**, **Tab**, controller **Y**, or the Bag button on touch. Up and Down select goods. Left and Right select a hero. At the counter, E buys and F sells one spare. On controller use A to buy and X to sell. Select Equip or Remove to change the hero’s accessory. In the satchel use Enter or controller A for the selected item. You can also click or tap the item, hero and action.

Each hero can wear one accessory after the party forms. A mantle absorbs damage, a bracer improves damage dealt, and a sapphire pin reduces spell costs. In the Cistern, Silk Weir and Cinder Ring, tea restores health and cordial restores mana. Neither works on fallen heroes. The satchel pauses combat while open.

## Tarn’s forge

Find Tarn under the green awning opposite Sable. Bring at least one piece of the gear, even if a hero is wearing it. The price is one temple amber or sixteen coins per pattern. You pay once and all copies gain a **+**, including pieces you buy later.

| Pattern | Where to learn it | Effect |
|---|---|---|
| Stoneleaf scales | Collect the Stoneleaf in the quarry | Mantle absorbs 9 damage, up from 6 |
| Mill chain | Raise the north gate at Rillbank | Bracer adds 9 damage, up from 5 |
| Choir wire | Take the crown in the Drowned Choir | Sapphire pin saves 4 mana per spell, up from 2 |

Choose a pattern with Up or Down. Offer amber with Space or controller A, or pay coins with F or controller X. Confirm with E or controller A. Esc or B cancels a quote, then leaves the stall. On touch, tap a pattern, choose payment and tap Confirm. The journal keeps a list of Tarn’s work.

![Tarn at his anvil](../../production/qa/evidence/lantern-ward/smith.jpg)

## Rillbank and the north gate

Follow the uphill street beyond the bell. You can make this detour in darkness or after dawn. At the signpost, take the timber walk on your left. Pull the blue lever on the wall to send water down the flume. Descend to the valley and turn right at the foot of the ramp. Work the second lever beside the wheel to raise the north gate and collect a sapphire pin and fourteen coins.

The gate stays open in both directions. Return uphill through the arch to reach the temple. The sluice and gate each save independently. Restart watch closes both.

## Amber Glen

From the foot of the timber walk, head downhill between the trees. Cross the ravine under two rows of brass bells. The birches on the far bank shelter a spring beneath a tiled roof.

Use the spring to restore the party and save there. The first rest grants eight extra maximum mana to each hero, including heroes you choose later. A surface defeat returns you to the spring. Going back to market and saving moves your next load back to town. The Cistern keeps its own lift checkpoint.

### The herb walk

After taking the coal, speak to Sable again. Select **Herb book** with **R**, **RB** or a tap. Choose **Take the book** with **E**, **A** or a tap. Open it again from your satchel to check Iven’s drawings and directions.

![Iven’s drawings at Sable’s counter](../../production/qa/evidence/lantern-ward/parchment-herbal.jpg)

Three plants in Amber Glen add permanent remedies to thorn tea. Each harvest also gives the party a cup. You can learn them in any order, even before forming a party.

| Plant | Where it grows | What tea cures |
|---|---|---|
| Glassreed | Turquoise spikes on the right as you walk from the bridge to the spring | Poison |
| Sunlace | Pink flowers beside the east path to the Drowned Choir | Hobble |
| Starbells | Violet bells along the west path to the Bower Lift | Daze |

Open the journal to see what you’ve learned. In a combat area, open the satchel and select thorn tea, then a living hero. The satchel lists the conditions that cup can clear. A standard cup restores up to 40 health and treats every matching condition together. A healthy hero at full health keeps the cup. Curing a daze gives the hero the normal period of immunity.

Once you’ve found all three, open the book at Sable’s counter and choose **Learn the brew**. Each cup now restores up to **60 health**, including tea you already carry. Sable counts plants picked before taking the book, and the lesson costs no tea or coins.

![Sunlace on the way to the choir](../../production/qa/evidence/lantern-ward/sunlace.jpg)

## Silk Weir

Turn west at the middle of the bridge and take the rope walk through the waterfall. The Veilwing spreads three scales in a line. Each red circle marks a landing point. Move across the line before the rings close, or use Guard. The direction changes after every volley. Retreat east through the falls to leave the fight.

* **Cut the nets.** Face a trapped young moth on either side of the chamber and press E, controller A or Use. The first rescue survives retreat. Cut both nets to calm the Veilwing and earn Silkward. Once per rest, the first hero who would fall survives with one health. The whole party shares this protection.
* **Claim the bounty.** Defeat the Veilwing to take 36 coins and a piece of temple amber. This ends the chance to earn Silkward for this watch.

The journal records the outcome. Loading a checkpoint made here puts you on the rope walk outside the falls.

## The Drowned Choir

Head east from the spring along the trail of turquoise lights. Inside the aqueduct, use the green stone on the left to hear a hymn. The journal keeps a copy of the words. Each bell has its own pitch, name and number of diamonds. Follow the center aisle and the dry paths between the pools to ring the bells in order. A mistake lets you try again immediately. Each note saves your progress, and reloading inside starts you at the aqueduct.

Beyond the raised gate, take the crown. Each hero gains twelve maximum health, including heroes chosen later. Use the empty font to travel back to the spring.

## The Cinder Ring

Go north past the spring and follow the paired lanterns through the rocks. You can form the party here before dawn. The same heroes will travel with you to the Cistern.

When the Cinder Hart bows its antlers, the red lane marks its charge. Step to one side or use Guard before impact. Attack as it recovers. Retreat south to break off the fight, then rest at the spring to restore the party. A defeated hart stays down and awards thirty coins and an archer’s bracer.

## Rowan of the Ash

Off the northern trail in Amber Glen, look for candles leading east between the birches. Rowan teaches one fighting style to each hero for twelve coins. Return to switch that hero’s style at no cost.

Fleet Hand shortens the recovery after every action by a quarter. Oak Stance absorbs seven damage on each hit, in addition to armor. Use Up and Down to select a pupil and Left and Right to select a style. Confirm with E or controller A. On touch, select a pupil and a lesson, then tap Train.

### A school in Lantern Ward

Press **R**, controller **Y** or the invitation banner while speaking to Rowan to offer a permanent home in town. Rowan finishes the current lessons in the glen and opens a school under a striped canopy west of the temple steps when you head back across the bridge or reload. Leave the invitation alone to keep training in the glen.

After defeating the Cinder Hart, take a trained pupil to the school. Select that hero and start **Three Cuts** with R, Y or the banner. Press E, Space, controller A or tap when the moving ring meets the gold ring and turns it blue. Each cut arrives faster. Missing a parry ends the attempt. Practice is free.

Three successful parries give that pupil mastery in both styles. Fleet Hand then shortens recovery by 35% and Oak Stance absorbs ten damage. Switching styles keeps mastery. Each hero must pass separately.

## Party journal

Open the log during play with **J**, D-pad Up or the **Log** button on touch. Select an entry with arrows, the D-pad, the mouse wheel or a tap. Close with J, Escape, controller B or Close. Reading pauses combat.

The book adds **Watch**, **Roads**, **Company** and **Below** tabs as you make discoveries. Tap a tab, use Tab or Shift+Tab, or press a controller bumper. Browsing past the last entry opens the next section. Sable’s page shows the three watchfires and the Cistern page tracks the two seals.

![Sable’s watchfire list in the journal](../../production/qa/evidence/lantern-ward/parchment-fires.jpg)

When a page refers to a place you have surveyed, choose **View map** with G, controller X or a tap. The sheet opens at that place. You can mark the spot with a cross. Closing the sheet returns you to the same entry and keeps combat paused.

The journal records the places and people the party has encountered. Its account of Iven changes with your actions. Older saves recover entries from recorded events, including learned styles and collected seals. Visits without a saved outcome can only be recorded on a new visit.

## Survey map

The square map is north-up. The red arrow turns with your party. Ground fills in as you explore and saves at normal checkpoints. Older saves start surveying from the first place you resume.

Press **G**, D-pad Down or tap the map to open the full sheet. Pan with arrows, the D-pad or a drag. Space or controller A cycles three scales. C or X centers the map. After riding the bell lift, Tab or Y switches between Hill Country and the Cistern. Center a gold lift diamond and switch sheets to see the other landing. The Bower Lift connects Amber Glen to the Glass Court once you release its chain from below. Close with G, Escape, controller B or Close.

![A cross in the market on the Hill Country map](../../production/qa/evidence/lantern-ward/parchment-survey.jpg)

To remember a spot, pan the survey until it sits between the four short strokes in the middle. Select **Mark cross** with F, the right bumper or a tap. Each sheet holds one cross. Marking again moves it. Use R or the left bumper to erase it. A small red triangle at the map edge points toward a distant cross. The cross becomes a ring when the party arrow covers it. Marks persist at the next normal checkpoint.

You can also drag with the left mouse button and roll the wheel to zoom. The survey sketches the ground within twelve metres, including ground across walls. Landmarks appear as you discover them. A cross gives a straight-line bearing and distance. Walls, changes of elevation and locked gates can still block the way.
