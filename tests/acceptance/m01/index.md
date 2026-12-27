# The checks of M01

* [US-001-1 A catch on a flat roof](US-001-1-catch-on-a-flat-roof.sqf) - A hook thrown onto a flat roof's lip catches, and the rope is drawn hanging from the lip within 1 s of the touch.
* [US-001-2 The rope toward the thrower, alike for all](US-001-2-rope-toward-the-thrower-alike-for-all.sqf) - The rope faces the thrower, hangs as ROPE-01 says on every player's machine, is never attached and stays when the thrower moves on.
* [US-001-3 The catch sound once at the anchor](US-001-3-catch-sound-once-at-the-anchor.sqf) - A catch plays the catch sound once, at the anchor.
* [US-001-4 The hook leaves the inventory, the count one up](US-001-4-hook-leaves-the-inventory-count-one-up.sqf) - The thrown hook leaves the inventory, no missed hook is left and the rope count is one up on every machine.
* [US-001-5 A late joiner sees the same rope and missed hook](US-001-5-a-late-joiner-sees-the-same-rope-and-missed-hook.sqf) - A player who joins later draws the rope and has the missed hook where every other player has them.
* [US-025-1 Misses what is not an edge](US-025-1-misses-what-is-not-an-edge.sqf) - A flat wall face, open ground, a slope, a vehicle, a person, a tree, a bush and a wire fence each miss.
* [US-025-2 A missed hook falls and can be taken](US-025-2-missed-hook-falls-and-can-be-taken.sqf) - A miss falls from where it touched to the ground alike for every player, and "Take" gives it back.
* [US-025-3 Container and wall top](US-025-3-container-and-wall-top.sqf) - Containers and wall tops catch from every side a hook can arrive.
* [US-025-4 Flat roof and tower platform](US-025-4-flat-roof-and-tower-platform.sqf) - The railed flat roof and the tower platforms catch from every side a hook can arrive.
* [US-025-5 Rock cliff](US-025-5-rock-cliff.sqf) - The six rock classes catch at their lips from every side a hook can arrive.
* [US-025-6 Balcony and window sill](US-025-6-balcony-and-window-sill.sqf) - The houses' balconies and window sills catch from every side a hook can arrive.
* [US-025-6-2 The edge of a balcony's floor below its parapet](US-025-6-2-the-edge-of-a-balcony-s-floor-below-its-parapet.sqf) - Of the hooks that touch the front of a balcony's floor, the parapet's top above it by no more than the catch height, at least 95 in 100 catch.
* [US-061-1 A landing beyond reach is a miss](US-061-1-a-landing-beyond-reach-is-a-miss.sqf) - A forged landing further from the origin than the hook's reach is a miss.
* [US-061-2 An origin far from the player puts no rope up](US-061-2-an-origin-far-from-the-player-puts-no-rope-up.sqf) - A forged origin more than 5 m from the player puts no rope up.
* [US-061-3 An edge the server does not find puts no rope up](US-061-3-an-edge-the-server-does-not-find-puts-no-rope-up.sqf) - A forged landing on open ground reported as an edge puts no rope up, against a true report that does.
* [US-061-4 A report without a throw, or repeated, makes nothing](US-061-4-a-report-without-a-throw-or-repeated-makes-nothing.sqf) - A report for a hook never thrown, or sent again, makes no rope, no missed hook and no decision.
* [AUTH-03 A malformed landing report is dropped](AUTH-03-a-malformed-landing-report-is-dropped.sqf) - Malformed reports make nothing and raise no script error, while the throw they raced is still decided once.
* [THR-03 A thrown hook never disappears](THR-03-a-thrown-hook-never-disappears.sqf) - Every thrown hook is decided and is then a rope or a missed hook, whichever way it is decided.
* [THR-01 A throwable with the launch speed](THR-01-a-throwable-with-the-launch-speed.sqf) - The hooks are throwables of the game's Throw, picked by its selection, leave at the launch speed setting, 14 m/s by default, with no air friction, and a default throw at 45 degrees carries about 20 m.
* [ROPE-01 Shorter than the drop hangs its length](ROPE-01-shorter-than-the-drop-hangs-its-length.sqf) - A 15 m rope from an 18 m lip hangs its whole length straight down, alike for every player.
* [ROPE-02 Rope length and reach of the version](ROPE-02-rope-length-and-reach-of-the-version.sqf) - Each hook leaves a rope of its version's length, and a touch beyond that length is out of reach.
* [ROPE-03 The four parts of an edge](ROPE-03-the-four-parts-of-an-edge.sqf) - Catch height, catch depth and the drop decide a catch on a plain block.
* [FB-02 Catch and miss sounds differ, each once](FB-02-catch-and-miss-sounds-differ-each-once.sqf) - The catch and miss sounds are two sounds, each played once at the anchor or the touched point.
