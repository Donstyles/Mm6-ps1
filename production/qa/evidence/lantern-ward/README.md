# Lantern Ward playtest

Use Godot 4.7.2 on Linux and run `python3 tools/market/build.py --test --play`. The chapter has its own save in the Folded Kingdom user directory. The test runner isolates saves through a temporary data directory.

![Formation before descent](form.jpg)

## Routes to check

1. Walk to Sable at the red awning. Accept the coal. Ward the shade and light the burial fire while it recoils. Light the other two bowls and ring the uphill bell.
2. On another watch, select the ring route, travel downhill to the south well and return the ring at the graves. Check that the second bell answers and the shade never attacks.
3. At the formation screen, rename a hero, cancel and use the temple bell again. The draft should be discarded. Choose a new party, descend, win a seal and reload. The party and the first seal should persist at the lift.
4. Test combat in both orders. Guard a blow, dodge another, then let a hero fall and use Mercy. Confirm that depleted mana blocks a skill while attacks remain available. Stand on the lift for recovery.
5. Present both seals at the northern Heart, return to town and reload. The lift should remain available.

![Sunfire lands during the keeper’s warning](sunfire.jpg)

## Coverage

The headless tests exercise the market routes, first-party and customized formation data, malformed and legacy saves, controller and touch events, real movement over the town and court collision, and completion after reloading between keepers. The screenshots are from Godot running under Xvfb. Hardware controller, phone and native Windows behavior still need direct testing.
