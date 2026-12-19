# The checks of M04

The checks of the grapple gun's line are not here: the gun is a hook thrower (GUN-01 to GUN-07, ITM-04), and `tests/acceptance/m17/` holds its checks.

* [US-013-1 The shot carries about 50 m](US-013-1-the-shot-carries-about-50-m.sqf) - The fire mode plays agh_snd_gun, whose every shader carries 40 to 60 m.
* [US-013-2 AI hear the shot less than a suppressed rifle, and no landing](US-013-2-ai-hear-the-shot-less-than-a-suppressed-rifle-and-no-landing.sqf) - The hook's audibleFire is below a suppressed 6.5 mm round's, the gun takes no muzzle device, and a hook's catch or miss leaves an AI soldier at ease where a rifle shot does not.
* [US-018-1-2 The short hook misses an edge beyond its rope and the long one catches](US-018-1-2-the-short-hook-misses-an-edge-beyond-its-rope-and-the-long-one-catches.sqf) - With the short rope at 5 m, a throw at an edge 6 m off misses out of reach and the long hook catches it.
* [US-029-1 A holder who leaves frees the rope for the next player](US-029-1-a-holder-who-leaves-frees-the-rope-for-the-next-player.sqf) - A rope's holder who leaves frees it within 2 s and the next player gets on.
* [US-030-1-3 A late joiner sees every rope as it is and can use it](US-030-1-3-a-late-joiner-sees-every-rope-as-it-is-and-can-use-it.sqf) - A player who joins with a held rope up reads and draws it as the server has it, with its holder, and uses every rope action and key.
