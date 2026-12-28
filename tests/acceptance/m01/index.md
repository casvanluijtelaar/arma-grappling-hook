# The checks of M01

* [US-025-6-2 The edge of a balcony's floor below its parapet](US-025-6-2-the-edge-of-a-balcony-s-floor-below-its-parapet.sqf) - Of the hooks that touch the front of a balcony's floor, the parapet's top above it by no more than the catch height, at least 95 in 100 catch.
* [US-061-1 A landing beyond reach is a miss](US-061-1-a-landing-beyond-reach-is-a-miss.sqf) - A forged landing further from the origin than the hook's reach is a miss.
* [US-061-2 An origin far from the player puts no rope up](US-061-2-an-origin-far-from-the-player-puts-no-rope-up.sqf) - A forged origin more than 5 m from the player puts no rope up.
* [US-061-3 An edge the server does not find puts no rope up](US-061-3-an-edge-the-server-does-not-find-puts-no-rope-up.sqf) - A forged landing on open ground reported as an edge puts no rope up, against a true report that does.
* [US-061-4 A report without a throw, or repeated, makes nothing](US-061-4-a-report-without-a-throw-or-repeated-makes-nothing.sqf) - A report for a hook never thrown, or sent again, makes no rope, no missed hook and no decision.
* [AUTH-03 A malformed landing report is dropped](AUTH-03-a-malformed-landing-report-is-dropped.sqf) - Malformed reports make nothing and raise no script error, while the throw they raced is still decided once.
* [THR-01 A throwable with the launch speed](THR-01-a-throwable-with-the-launch-speed.sqf) - The hooks are throwables of the game's Throw, picked by its selection, leave at the launch speed setting, 14 m/s by default, with no air friction, and a default throw at 45 degrees carries about 20 m.
