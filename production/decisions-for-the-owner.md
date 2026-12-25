# Decisions and playtest questions

## Current position for the Lantern Ward playtest

The [playtest plan](qa/lantern-ward-playtest.md) records the current choices and how to judge them in play. The individual records in [architecture](../docs/architecture/) now list 17 accepted decisions, including saves and place culling. ADR-0014 on creature rendering remains proposed. The history below predates several of those decisions.

## Original design notes

Already yours: no hero is ever caught exposed; no front and back rows; fall damage grows exponentially; full-screen picture with four portraits at the bottom and a map top right; oak, brass and vellum, smooth, not pixelated; the party carries a light and spells and shots give light; soft wide shadows; old-master portraits; a resting portrait blinks and glances now and then.

If you read only three lines, read these: no numbers for health, mana or damage on the screen; a heavy blow makes a hero lose the act they were winding up; no hands and no weapon are drawn at the bottom of the screen.

## Technical plan history

The technical plan is written as seventeen records (how a frame runs, how the systems talk, input, sound, collision, saving and so on). On 2026-12-13 they were checked against all thirteen design documents: each of the 270 technical needs of the design has a written answer, nothing is missing, and the records fit together. (`docs/architecture/architecture-review-2026-12-13.md`)

The project's rule is that a record only counts as accepted when you say so yourself. The technical director would not take "you have free reign" as that word, so none is accepted yet. (`docs/architecture/acceptance-decision-2026-12-13.md`)

- **Thirteen are accepted, by your "Yes" on 2026-12-13.** (ADR-0004 to ADR-0013, ADR-0015, ADR-0017, ADR-0018.) The fourteenth, how creatures are lit, shadowed and animated (ADR-0014), is held back while a new way of making creatures is tried.
- **Three wait for something real.** The record for how the picture is drawn waits for two things: you look at one real creature in the game's look (its warning move, its shadow, a spell's light, a hit) and do not turn it down; and one run on a real graphics card. The first creature was turned down on 2026-12-13 and a new one is being made. The run is done: you ran it on 2026-12-13. The records for how places are made and what a save holds follow it. (ADR-0002, then ADR-0001, then ADR-0003) **Update 2026-12-14:** ADR-0002 was accepted on 2026-12-13, and ADR-0001 (how places are made) on 2026-12-14 by your words "I want you to build a pipeline so you will build environments like ico or dark souls 1 or shadows of the coloosus yourself" and "I approve everything that leads to these goals". The place pipeline is being planned as its own epic.
- **The run on a real graphics card: done, all passed.** You ran the measuring program on your own PC on 2026-12-13 (an NVIDIA GeForce RTX 4070 SUPER). All 16 checks passed and none failed; the other 4 only record figures. On your card the whole test scene draws in about a tenth of a millisecond, so speed there is no worry. Speed on an ordinary laptop is still unknown until the benchmark later on. Nothing for you to do. (`prototypes/real-card-kit-spike/results/`)

Until you answer, design, tests and the build setup go on. What waits is the building of the game proper.

## The creature is ready for you to look at (2026-12-13)

**Your answer, 2026-12-13: turned down.** In your words: "The creature looks like shit. Probably have to do a different pipeline for animated characters or creatures." The rest of this part is kept as it was written. A new way of making creatures is being tried; the next creature is shown to you the same way.

This is the first of the two things the picture record waits for. It is a clip of 16 seconds with four stills beside it: `prototypes/owners-look-spike/shots/owners_look_540.mp4`. You stand in a stone corridor by torchlight, a Needlejaw comes in from the sunlit court, you cast fire at it, it bites, you follow it out and kill it in the sun. The clip shows its warning move, its shadow, a spell's light and a hit.

**The one question: is this the look?** If you do not turn it down, that condition is met. Say what you dislike in your own words.

Keep in mind while you look:

- This is the smallest creature in the game, seen from the distance it really fights at. Bigger ones will fill more of the picture.
- The corridor and the court were dressed quickly to stand behind the creature. They are not a finished place. The court from the earlier look test is still the standard for places.
- The creature's feet are not made yet.
- It was drawn by software and not by a graphics card, so nothing about speed can be read from it.

Decided for you around the clip (strike what you dislike; ruling R100 in `design/gdd/reviews/cross-document-rulings-2026-12-12.md`):

- A spell's fire lights the walls from the first instant you see the fire. Before, the light came a blink late and the fire looked pasted onto the picture.
- Close up, the spell's hit is drawn dim on purpose. A design rule keeps a bright flash from hiding the creature's next warning move. It reads weakly in the clip. Tell us if you think so. The full flash is the one at the far end of the corridor.
- A heavy blow throws chips that fly, fall and lie for a moment, and a short puff of dust (a third of a second). Neither is ever bright.
- The creature's skin was made lighter so it can be read under the torch.
- When the creature bites at your feet, you look down at it. The game does not push you back.

Two things here need your yes. For these two, silence does not count:

- **The party's light gives way to the sun.** It fades by itself as you step into sunlight and comes back in shade, over about a third of a second. You never switch it and the game never puts it out. You see it at the doorway in the clip. Without it the torch washed out the creature's shadow in sunlight and turned the near stone tan.
- **How dark a creature's skin may be.** The art director proposes a floor: a creature's main colour is never darker than about a third of the way from black to white, so that every creature can be read by torchlight. It goes into the art bible only when you say yes. A truly dark creature would then need its own answer.

What did not come out as asked, plainly: the puff of dust is fainter than the art director wanted; one wall at the doorway brightens in a visible step as the torch passes close to it; for about a second on the way out you see mostly wall; at the bite the creature's back touches the top of the picture. The full list is at the end of `prototypes/owners-look-spike/README.md`.

## You decided (2026-12-13)

- Creature skin: **B** (`prototypes/creature-route-spike/shots/for_owner_moody.jpg`, the middle row). Next you see that creature moving, with its warning move, its shadow, a spell's light and a hit, all in one clip.
- Creature clip (skin B, `prototypes/creature-route-spike/shots/for_owner_skin_b_clip.mp4`): **no**. In your words: "no animation is too stuttery". Next you see the same creature moving more smoothly, side by side at a few speeds, and pick one.
- Creature smoothness (`prototypes/creature-route-spike/shots/for_owner_smoothness_abc.mp4`): **B, 20 a second**. In your words: "20 a second is good". Next you see the whole creature clip again at 20 a second.
- The start-up line that makes "pause when the window loses focus" take effect: **yes**. Added.
- The whole creature clip at 20 a second (`prototypes/creature-route-spike/shots/for_owner_look_20_a_second.mp4`): **yes**. In your words: "Yes, smooth enough". The way the game draws its world (ADR-0002) is now settled.
- Putting the game's own start-up stand-in for world questions in place: **yes**. Done.

## You decided (2026-12-14)

- **Huge layered places (ADR-0020): yes.** In your words: "i auto approve everything". Places are split into pieces, and the bake works out which pieces can see which. Rooms, lights and creatures that cannot be seen are not drawn. Only creatures with a path to you or a sight of you think: 24 thinking, 24 more standing ready, and the rest asleep for free, so a place can hold 256. Opening a gate, dropping down a floor or a fight's noise wakes the creatures there. A creature on another floor hears you only along a path, and comes to you along it. Far landmarks are simple shapes out to 8 km, under the haze. Each place gets 192 MiB of textures.
- **You approve everything automatically.** From now on the agents stop asking you to approve things. They decide, write the decision on this page, and build. Strike anything you dislike.
- **Saves (ADR-0003): accepted under your standing approval.** A save keeps each thing by a lasting name, never by where it sits in memory. It never keeps which creatures are awake: that is worked out again when you load. A puzzle gets its own lasting name, so its state survives a save. Strike this and the record goes back to waiting.

## Earlier visual and recovery questions covered by the playtest plan

- Shadow softness: three choices sent; the middle one is in use, an edge about a hand wide (24 cm).
- Pictures of a torch and a flying spell lighting a corridor, with no shadows from those lights.
- Creature shading, sent 2026-12-13 (pictures 50, 52, 53, 54 in `prototypes/figure-route-spike/shots/`): moving creatures are softly shaded at a mild strength (picture 52, panel B). The difference from flat (panel A) is small, and it is one number, changed in a minute. Say A, B or C if you care; otherwise B stays.
- A creature's shadow in sun is as dark as a wall's shadow beside it, never darker, with a soft edge. Under a roof it throws no shadow, only a faint dark smudge under its feet.
- Look tests 5 and 6: the gorge with the stone bridge, the castle and the two waterfalls.
- The redrawn map: an inked sheet on an oak board, north as a drawn compass rose.
- A hero is never dead: they are knocked down and get up, or are brought back at a shrine. So your gravestone picture has no use yet. If you want death in the game, say so and we add a use for it.

## Accepted for you at the design gate

The design was judged at two gates on 2026-12-12. The first passed. The second ended with concerns and nothing blocking, and the project moved on to technical setup. Normally you would be asked to accept each open point yourself. You told the agents not to ask, so they accepted these for you. Say so if you want any of them handled first, or the move undone. (`production/gate-checks/gate-technical-setup-2026-12-12.md`)

- No creature is approved yet. The first one made lost its long jaw when seen from the front; a second pass fixed that (the head is held turned, the teeth are kept). The art director judged the second pass: it proves the way of making creatures works, but it is not the creature's look yet, because the body is lit flat and looks cut from card, and its shadow is faint. It is reworked with soft shading and shown to you in a real place before anything is built on it. Done on 2026-12-13: see "The creature is ready for you to look at" above.
- Your five answers above are still open. The choice in use stands until you answer.
- The art bible is one text now (see the next part). One portrait (Tobin, ailing) reads too close to his resting face and is looked at again in the HUD's frame.
- The estimate for technical setup (four to six working sessions) may be too low. It is checked again halfway.
- Nobody has played the fight. The real test is the combat room; if it is not fun there, the fight is reworked before anything else is built.
- One contradiction between two design documents got past four cross-checks and was found by an engine test (the party's body had two shapes; it is now a plain cylinder). More like it may exist; the next full reading is the architecture review.

## Decided for you in the art bible

On 2026-12-12 the art bible was brought into one text. Nothing you ruled was lost. In seven places two parts of it disagreed; the art director ruled each, and the agents applied the rulings without asking you. (`design/art/art-bible.md`)

- Haze: the tested warm grey haze of the spring wood stands. A season only leans the haze a little toward its colour.
- Lettering has no drawn shadow, hard or soft: ink on vellum and letters cut in brass throw none.
- Portraits are painted smooth, like small panel paintings. The rule about faces painted coarsely covers figures in the world only.
- The health and mana tubes sit in no trough. The level must stand out clearly from the empty glass beside it, measured on the final art.
- A lattice or grille is built from bars with thickness, never a flat cut-out sheet.
- Smoothed textures are something the game takes from its references, no longer something it avoids. What it avoids is one tiny texture smeared over a large surface.
- For players who cannot tell red from brown or yellow from cream: a tube's level, its tide mark and its cap shape carry the meaning, and "ready" is told by the action piece's shape, never by its brass colour alone.

Decided for you, from the pictures sent on 2026-12-13 (see "Waiting for your answer"): moving figures are softly shaded at a mild strength. Flat stays one number away.

## The fight

- No roll to hit: a blow lands if it touches; one roll only decides glancing, solid or telling. (Hits, rules 12, 15, 24)
- A heavy blow on a hero who is winding up breaks it: the hero loses that act, but takes no extra harm. (Hero actions)
- A press that cannot act does nothing and shows why; it never turns into a plain attack. (Hero actions)
- Each hero has a second act; the Warden's is a shield. The two buttons are called "Strike" and "Art". (Hero actions)
- A spell's mana is paid when it goes off, not when you start it. (Hero actions)
- Swinging at empty air makes the hero wait a quarter longer before the next act. (Hero actions)
- The Warden's shield is the heroes' only guard. Unsure: may be too safe. (Hero actions)
- Getting up after being knocked down takes 3 s. (Hero actions)
- Using an item from a menu with the world stopped costs that hero 2 s; three uses at most. Unsure: maybe it should be refused in a fight. (Hero actions)
- In the test room you start with 2 healing draughts, used from the pause screen, one row per hero. (R37)
- "Try again" after the whole party falls starts the room fresh: full health, full mana, draughts back. (R69)
- Drawing a bow slows the party's step by a quarter until the arrow flies, so you shoot between a creature's blows, not through them. Unsure: walking backwards while shooting may still be too strong. (Hero actions, R92)

## Creatures

- Nothing is left to chance: a creature picks its blow by where the party stands. (Creature behaviour)
- Once a creature's warning move has begun it cannot stop or re-aim; creatures never dodge, block or read you. (Creature behaviour)
- If you step out of a blow, the creature stays open longer. A sleeping or ambushed creature is open. (Creature behaviour)
- A heavy blow breaks a creature's warning move, but never twice in a row. (Creature behaviour)
- A creature that gives up keeps its wounds, and you may shoot it from beyond the ground it guards. (Creature behaviour)
- The fastest creatures cannot be outrun; you escape by going past how far they follow. (Creature behaviour)
- Some creatures block a road: they do not chase, stand so you cannot squeeze past, and never block the only way out. (Creature behaviour; R45)
- Dropping onto a creature does not soften a fall, and you cannot get past a blocker by jumping on it. (R71)
- A creature's health is never a bar or a number: its body shows three states, plus one word. (Creature roster)
- Look at a creature for a third of a second: you get its name and one word, slight, a fair fight, dangerous or not today. (Creature roster)
- That word counts only its heaviest blow against your party now; it says nothing about packs or long fights. (Creature roster)
- Creatures never grow stronger to match your party, and killing gives no reward by itself. (Creature roster)
- No small deadly creatures: size follows strength. A creature too strong for you is never fast and never ambushes. (Creature roster)
- The heavier the blow, the longer its warning move. No single blow knocks down a fresh party. (Creature roster)
- A creature that blocks a road cannot be put to sleep, dazed, frightened, silenced or blinded. (Creature roster)
- Unsure: a too-strong creature can be worn down from safety, about 300 arrows from out of its reach. (Creature roster; Creature behaviour)
- Unsure: the fast creature leaves only a tenth of a second to step aside; the slow one is easy to back away from. (Creature behaviour)

## Getting hurt

- Falls: nothing up to 3 m, 5% of health just past it, 20% at 8 m, 80% at 13 m, all of it from 13.8 m. (Hits, fall figures)
- So a fall of about 14 m knocks the whole party down from full health. The agents chose to allow that. (Hits, Open Questions)
- Conditions (poison and the like) use no dice: a clean blow lays one, a glancing blow does not; toughness or spirit makes it shorter. (Conditions)
- Only one of each kind at a time; the stronger one wins. (Conditions)
- Poison and other harm over time can knock a hero down. (Conditions)
- A condition can stop one hero from acting for 8 s at most, only after a blow you could have stepped away from, never twice running. (Conditions)
- No condition stops you walking, and none changes the picture. (Conditions)
- Ten kinds; Fevered and Cursed end only with a cure. Cursed hits heroes only, for now. (Conditions; R47)
- When the whole party is down you watch for 1.5 s, then choose "Try again" or "Quit". (R36)
- If the party gets stuck or falls out of the world, it is put back on safe ground: the screen is black for one frame and clears in 0.15 s, and you can move at once. (R53)
- However many things slow the party at once (water, a crowd, walking carefully), the stick held fully over still moves it at a slow creep, never slower. (R87)

## What you see in a fight

- Nothing of the party is drawn: no hands, no weapon at the bottom of the screen, no body, no shadow. (Combat presentation)
- No blood in the world: a struck creature throws off bits of what it is made of: scales, rags, moss, mud. The battered and knocked-down portraits you asked for keep their cuts and bruises. (Combat presentation)
- Nothing is drawn on or over a creature; its conditions show on its body (a drip, a limp, a sway). (Combat presentation)
- The side a blow came from: an iron wedge on the left or right edge, high from ahead, low and barbed from behind; no red, no flash. (Combat presentation)
- The view kicks a little when the party is hit. Option, starts On. (Combat presentation)
- The world slows for a moment only when a hero falls, a "dangerous" or "not today" creature dies, or a telling blow lands on an open creature; at most once in 3 s. Option, starts On. Unsure: slowing on a big hit is close to the freeze-on-hit the design avoids. (Combat presentation)
- Damage numbers are an option that starts Off. Switched on, a glancing blow's number stands in brackets and a telling blow's is in the larger title lettering. (Combat presentation, R93)
- Your arrow leaves from the hero's side and joins its true path within the first 3 m. (R33)
- Fire and magic light up the place around them; arrows and stones do not. At most 6 at once; your own light is always on. They never pop on: they rise over a tenth of a second. (R77, R78)
- A spell's or a torch's light stops at walls, with one exception: when a doorway to the next room is within its reach, it also shows on that room's floor and walls behind the shared wall. Unsure: it may look wrong beside a thin wall; the art director judges it in the first real rooms. (Rendering record)
- Walking into a cave, the air does not change on a line at the mouth: over the first 4 metres inside, the ground, the walls and anything standing there pass from the day's pale haze to the cave's own dark haze. Measured in a test scene; not yet seen at a real cave mouth, which is part of the look test you judge. (Rendering record)
- Fight effects (dust, fire, sparks, the streak of a swing) are soft and blend in; they appear at once and may fade in about a tenth of a second; nothing hard-edged or dithered. (R79)
- Thin flying things like arrows cast no shadow (the soft shadow makes it too faint to see), and nothing is drawn under them instead. (R80)
- The 1999 rule now reads: effects, how many, and their light may be modern; each object keeps its 1999 limits; moving lights are allowed. (R81)

## What you hear

- Every warning-move sound, yours or a creature's, is exactly as long as the move, so you can time the strike by ear. (Combat presentation)
- In a slowed moment those warning sounds slow with the world so they still line up; other sounds stay normal. (R20)
- Heroes cry out when hurt, at most two voices per blow. (Combat presentation)
- The sound for a hero near death plays once when it starts, not at every blow. (Combat presentation)
- Each change of whose turn it is plays a short tick, the same note as that hero's "ready". It can be turned off for automatic changes. (R38)
- A warning sound heard only faintly from far away does not push the other sounds down. (R85)

## The screen

- The party is four separate oak boards at the bottom, together less than half the screen width. (HUD)
- No numbers for health, mana or damage on the screen. Unsure: the old party games did show numbers. (HUD)
- Health shows as bites broken out of the board's top edge. A hero with no mana has no mana tube. (HUD)
- Each hero's action state is a small brass diamond with seven looks. Unsure: may be hard to tell apart at a glance. (HUD)
- Whose turn it is: a brass yoke carrying the two act buttons. (HUD)
- Words in three fixed places: why a press failed (above the party), game messages (top left), the creature you look at (top). (HUD)
- A permanent rise in a hero's stats shows only as one passing line of text. (HUD)
- No picture of this screen layout exists yet; one will be made and shown to you. (HUD)
- A hero at very low health shows the bruised but awake portrait you made, in place of the resting one. (R82)
- The interface looks made of the world's things but is not placed in the 3D scene; text size choice (three) is for reading text only. (Interface foundation)
- A hero's board dips when hit, jolts on a refused press and reels when staggered, never more than three movements in a second. (R83)
- With the mouse pointer free, a hero's board shows nothing until you click it, and a corner button brightens under the pointer. The brass hand only ever marks whose turn it is. (R95)
- The game is laid out for screens from 4:3 to 32:9. A taller or wider one still runs, with no black bars, but is not laid out for. (R88)

## Menus and pausing

- Behind a panel the stopped world stays bright, not darkened; the hero boards stay in view. (Interface foundation; HUD)
- A notice may stop the running game only when you pressed something. (Interface foundation)
- With a controller you type on a letter board: a second button erases, the shoulder buttons turn the page. (Interface foundation; R30)
- On a keyboard, a typing key always types in a text box, even if it is bound to something; Space is a typing key. (R55)

## Decided for you while the technical foundation was written (2026-12-13)

These came up while the agents wrote the technical records (the rules the code is built on). The records are in `docs/architecture/`.

- The game aims for 60 pictures a second on an ordinary 2019 laptop with no games graphics card, at 1920 by 1080, and must never fall under 30. Every time and memory limit is a guess until it is measured on such a machine. (ADR-0013)
- Later you get a second small program to double-click, for speed: it plays a few scenes of the game by itself and writes one text file, which you send back. The file holds the machine's processor, graphics chip and timings; no user name and no folder names. It needs the game's first scenes, so it comes after the measuring program at the top of this page. (ADR-0013)
- At most 24 creatures are awake around you at once. A place that would need more is refused when it is built. This too is a guess until measured. (ADR-0013)
- A creature takes the light of the ground it stands on. Walking into a wall's shadow it darkens in about a sixth of a second. (ADR-0014)
- "Mushy wide" shadows: a creature's sun shadow has a wide soft rim. Only the 16 creatures nearest you get the soft rim and the dark smudge at the feet; those further off keep a plain shadow, and the change fades in. (ADR-0014)
- A creature does not take another creature's shadow, and a creature under a moving light is lit but casts no shadow from it. (ADR-0014)
- An attack pose snaps in at once, so a wind-up is seen from its first moment. Walking and standing blend smoothly. (ADR-0014)
- A creature flinches only when a blow really staggers it. A solid blow that lands in the middle of its wind-up shows by flying bits, the sound and the short hold, never by a flinch that would hide the wind-up. (ADR-0014; Creature behaviour rule 35)
- A message box cannot be answered by a key you pressed before it appeared. The first press that counts is one made after you could see it. (R97)
- A held arrow key does not move the selection when a menu opens. You press again. (R97)
- Attack and quick spell pressed in the same instant happen in the order you pressed them. (R97)
- In a text box Backspace and Delete always erase, and those two keys cannot be given to another erase key. On a controller the erase button can still be changed. (R97)
- Walking off a ledge, you slide clear of the lip before you fall, so you never hang half on the edge. It is at most half your body's width and takes a tenth of a second. (ADR-0010; R98)
- Deep water is a wall, for you and for creatures. Arrows, spells and sight pass over it. If you fall onto deep water from above you are put back on safe ground and that fall does no harm. (ADR-0010; R98)
- A creature that ends up on deep water (it fell in from above) dies, the same as one that falls out of the bottom of the world. (R98)
- A door or a lift pushes a creature the way it pushes you. If the creature cannot be pushed, the door or lift stops. (ADR-0010; R98)
- A creature that chased you far from its home walks back in stretches. On the way it can end in a dead end; it then stands there and tries again later. It is never moved home in one jump, because you could see that. This only matters for creatures given a very long chase distance (over 64 m), and building a place warns about those. (ADR-0010; R98)
- Only creatures and townspeople get the soft dark smudge at their feet. A lift, a gate or a thrown stone keeps a plain shadow in sunlight and has none in shade. (ADR-0002; R98)
- Far ground and wall pictures are smoothed with distance so they do not sparkle. Close up they look as before. Pictures on the screen's own panels are not touched. (art bible Section 8; ADR-0002)
- A creature that lunges or is shoved always travels its full distance, however slowly the game is running. In a very slow moment it only arrives a blink later. (ADR-0010; ADR-0013)
- Each place knows its own lowest point; nobody marks it by hand. Anything that falls below it has fallen out of the world: you are put back on safe ground, a creature dies. (ADR-0001; ADR-0008; ADR-0010)
- A staged moment, such as the party's defeat, can keep the four hero plates on the screen when it asks for them. (Game flow; ADR-0011; R99)
- When a blow kicks the view, shots and spells still fly where you were aiming, never where the kick threw the picture. (ADR-0017)
- After a staged moment the view glides back to your eyes in a third of a second. For that moment the aim mark in the middle of the picture is hidden, because the middle is not yet where a shot would fly. (ADR-0017; R99)
- If you move the mouse while the view glides back, your hand wins at once and the picture jumps to where you look. Only playing will tell if that jump feels right. (ADR-0017)
- You can set how wide the view is (50 to 75 degrees, 60 to start), and turn the walking bob and the view kick off. (ADR-0017; ADR-0015)
- Your options and your key bindings are kept in two small files beside the saves, never inside a save. If one is damaged the game uses the copy from before your last change; if that is gone too it starts from the standard values and tells you once. Damage to one file never costs you the other. (ADR-0015)
- An options file written by a newer version of the game is never thrown away by an older version; it is put aside. (ADR-0015)
- A changed option is stored half a second after you stop changing it, and at once when the game closes. (ADR-0015)
- Which hero a blow falls on is drawn the same way whether four heroes stand or one. So a fight replayed from the same starting number plays out the same, however many of your heroes have gone down. (Hits rule 14; ADR-0018; R99)
- If a save holds a condition the game can no longer put back on a hero, that one condition is left off and reported. The rest of the party loads as saved. (Conditions rule 25; ADR-0018; R99)
- The world picture always fills the whole window, whatever its shape. There are never bars. I first ruled bars at the sides on windows wider than four to one and took that back the same day, because your interface design already says never. (Interface foundation rules 3 and 5; ADR-0002; ADR-0017)
- The game's own code must write down what kind of thing every value is, and the engine refuses code that does not. This catches a class of mistakes before the game ever runs. One kind of slip still gets through (a plain list handed where a list of one kind is wanted), so every module is also tested through a stand-in that would trip on it. (ADR-0005; ADR-0018)

## Not judged yet, only playing will tell

- How a fight feels: whether waiting for the right moment beats pressing as soon as a hero is ready. This decides if the game works.
- Whether timing by ear works, with sounds nobody has made yet, alone or four at once.
- Whether seven looks of one small brass shape can be told apart from the corner of the eye.

## 2026-12-14: decided for you from your references (strike any you don't want)

- **Water** looks like your waterfall-and-pond picture: dark, softly mottled, still, with reeds and lily pads. It is not a flat band of colour.
- **Waterfalls move**, with a slow downward streak. Water may drift just as slowly. Nothing else in the scenery moves.
- **Skies are mostly overcast**, as in your references, but not every one. A clear evening sky stays allowed where a place calls for it (the sanctuary, and the blue-sky gorge of your waterfall picture), and even a clear sky keeps at least a third of it in cloud.
- **The style guide now follows your references' level of detail** (2026-12-14): skins of 256 to 512 px with painted ribs and grime, hands with fingers, separate clothing pieces, glowing eyes on unnatural creatures, photo-like tiled ground and rock, trees made of leaf cards, props, painted skies and coloured haze. The sizes and counts are starting figures read from your pictures.

- **Shadows have a set depth** (2026-12-14): in the open, a full shadow is about half as bright as sunlit ground, matching each region's shadow colour. Corners and wall feet may go about a fifth darker; covered passages go darker still; nothing is ever pure black. Gate court, the first lit scene, was the test, and the art-director signed it.
