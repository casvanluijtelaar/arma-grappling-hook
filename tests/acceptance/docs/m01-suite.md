---
type: Documentation
title: The acceptance suite of M01
description: "How the test developer's checks of M01 throw the hook as the player, aim it, find a balcony's lip themselves, forge landing reports as a modified client, judge the log after the run, what goes to G7, and what building them learned."
---

# The acceptance suite of M01

The checks in `tests/acceptance/m01/` hold US-061 with AUTH-03, the throw of THR-01, and of US-025 criterion 3 (ROPE-03) the front of a balcony's floor. M01's other stories and requirements have no check until M14's test round (`tests/acceptance/coverage/index.md`). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/thrown-hook.md`, `docs/placed-rope.md`, the stories and `spec/04-functional-requirements.md`. The helpers are the test developer's own library file, `tests/_lib/acceptance_m01.sqf`, called as `call skd_lib_acceptance_m01`, a map of helpers by name.

Every check is tagged `acceptance`, `acceptance-m01` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m01` runs the milestone and `--tag US-025` a story.

## Setups

- A throw and its decision: `sp-*` and `dedicated-hc-*`, the server deciding on a machine with no player.
- A modified client (US-061, AUTH-03): `dedicated-hc-*` only. In singleplayer the player's machine is the server, so there is no client to forge from.

## Throwing as the player

A check throws with the game's own throw, `forceWeaponFire` on the hook's muzzle of `Throw`, as the player's throw key does ("throw"). The hook is the only magazine p1 carries ("kit"), so the game's throwable selection holds it. The game throws only a frame or more after the magazine was added and once the unit is ready, so the helper waits two frames and presses the throw again, at most five times, until the hook leaves the hand.

A one-shot `Fired` handler on p1 ("arm") logs where the hook left the hand and its velocity, follows the projectile each frame, and keeps its first `HitPart`, `Deflected` or `Deleted` as the contact, as the mod's own report does (`docs/thrown-hook.md`).

## Aiming

A check cannot set where the player looks up or down. To hit a chosen point, the `Fired` handler turns the hook in the frame it is thrown onto the low arc to the target, at the speed THR-01 gives a throw at every elevation, the launch speed setting `agh_throwSpeed`, 14 m/s by default (M17-019). With an elevation in degrees in place of a target, `arm` turns the throw to that elevation the way the player faces, at the speed the hook has, which `THR-01` uses for the throw at 45 degrees. That is the speed and the arc a player who aimed there would throw, and the mod sets the speed from the direction a frame later, so the aim stays THR-01's. The thrower stands 6 m out on a VR block sunk into the ground ("stand"), feet 1 to 1.5 m below the target, because a hook aimed level at a narrow top skims over it.

THR-01's speed at a player's own aim above the game's, and the look of a throw, need the player to aim up: the user throws at 45 degrees and straight up in M01's G7, as `docs/milestones/m01.md` lists.

## Finding lips without the mod

The checks never call the mod's edge finder. "lips" is the check's own reading of ROPE-03, a column of level rays every 0.05 m up an object's side. A lip is where a face that faces the thrower ends, with a level top the top depth deep behind it, met by a ray down the top depth and 0.05 m behind the lip, or a floor 0.2 to 0.6 m behind it less than the catch height minus 0.15 m below (a railing, parapet or sill), or, behind a top too shallow to be one, no more than the catch height and its 0.05 m below; nothing within 1.5 m below the point 1 m out, and open space 0.12 m above out to 1 m. A top shallower than the top depth with no such floor behind it is no top by ROPE-03 part 1 and gives no lip: the 0.1 m sill of `Land_Cargo_Patrol_V1_F`'s west window on the geometry LOD, 1.127 m above the floor behind it (the fire and view geometry close the window with a shutter, which a hook touches), the 0.09 m top of its east wall, 2.5 m above the floor behind it, and the 0.1 m tops of `Land_Cargo_Tower_V1_F`'s lower beams, with nothing within 3 m below behind them. The rays down start 0.15 m above the lip, so a plate leaning over a top, as over `Land_Cargo_Tower_V1_F`'s gratings, does not hide it. A lip with neither a top nor a face to aim at gives no throw, and the search goes on to the next column.

Only a throw that touches within 0.6 m of where it was aimed is judged. One that touches further on is the check's aim, not the mod's: it is listed in the evidence and not judged. The game names no object for a hook that hits some buildings (`HitPart` gives a null object on the houses, the shop and the cargo buildings), so a touch is judged by where it is, never by the object alone.

The bar is ROPE-03's: at least 95 in 100 of the judged throws catch (US-025 criterion 3), and the check asks for 20 judged throws, so that the rate does not turn on a single one. A throw's aim and its touch barely scatter, so the same throw decides the same way run after run: a repeat does not widen the sample, and the rate is not pooled across runs.

Below the parapet of the balconies of `Land_i_House_Big_02_V1_F` the front of the floor itself faces the thrower, some 0.1 m of it a hook can touch, the parapet's top 0.93 m to 1.05 m above. `US-025-6-2` throws at it a centimetre apart, since which of two throws a centimetre apart catches can differ (M06-017), and holds the throws that touched it with the parapet's top within the catch height, 1.0 m, above to ROPE-03's bar of 95 in 100. Touches with the top 1.00 m to 1.05 m above mostly miss, and are not judged: M06-017 asks which reading of "judged to 0.05 m" holds.

Every thrower stands: `stand` stands a player up who is not, and says so in the evidence. A stance key that reaches the game from the machine's keyboard lowers the hand by up to 1.5 m, and a hook thrown from there touches elsewhere than the check aims, more than the catch height below the balcony's parapet among others (`r-20261227-161441-1`).

## A modified client

US-061 and AUTH-03 assume a debug console on a client. "forge" sends `agh_fnc_srvLanding` a report of the player's own with `remoteExecCall` to the server, as any client may. To race a real throw, "forgeCode" sends it at the apex of a real throw, before the hook touches anything: the forged report answers the throw and the mod's own report then finds no throw left. US-061-3 holds a control, a true report sent the same way, which the server decides a catch, so a forged report that makes nothing is the server's refusal and not a report that never arrived. "nothingComes" waits 4 s for any rope, missed hook or decision more than the server had, the dropped report's wait of 2 s with room.

## Logs

That each dropped request is logged once, `AGH|refused|agh_fnc_srvLanding|<sender>`, is read after the run, as a check cannot read the server's log: `shakedown logs --machine server --run <run> --check acceptance/m01/AUTH-03-a-malformed-landing-report-is-dropped --grep "AGH|refused"`. The coverage of M01 records the count.

## What goes to G7

- THR-01 straight up: a default throw straight up rises about 10 m above the hand. A check cannot aim the player up, and the check's stand-in for the aim turns a throw after the mod has set its speed, so it shows the flight at that speed and not the speed at that elevation; `THR-01` reads the carry at 45 degrees so, and the rise straight up is the user's in G7.
- THR-01 with ACE's advanced throw and Animated Grenade Throwing's throw: the check drives the game's throw only.
- FB-01 and FB-02 as seen and heard: how the hook flies, how the missed hook falls and lies, and that the two sounds sound different and carry. The checks hold the classes, the files, the counts and the places.
- US-025 criterion 3 for the window sill: on the houses the lip finder's rays find the parapets and the eaves, and no sill, so a check cannot aim at one.

## What building the suite learned

- A vehicle made where an object was deleted in the same second is thrown by the engine's physics and wrecked, killing a unit beside it. A check that needs one builds it 25 m from the others.
- `call` without arguments passes the caller's `_this`; a helper with `params` called from code sent to a machine gets that machine's arguments. Pass the helper its own arguments.
- The projectile's track ends with frames after the contact, at rest. THR-01 measures the flight before the contact only.
- THR-01 reads the fall at g over the mission time (`time`), the clock the engine simulates the flight in, which the track keeps with the machine's clock and the frame. In the first check of a fresh session the mission time ran about 6 % ahead of the machine's clock over the flight (0.851 s against 0.803 s, `r-20261221-160857-3`), and the fall read over the machine's clock was 5 % to 8 % faster than g in each of three fresh starts (`r-20261221-160601-1`, `r-20261221-160857-3`, `r-20261221-161008-4`); over the mission time it was within 1 %.
- A forge passed to a machine as code arrives as a map; it goes as a string and is compiled there.
- A unit placed into a rope's bottom by a face is pushed out by the engine and `skd_fnc_place` times out; "takeDown" stands 1 m out from the bottom, falls back to the top behind the lip for a rope whose bottom is out of reach, and then moves p1 40 m off, where its body does not block the next target's rays.
- A wait's arguments go to its machine once. An object that has not reached that machine yet arrives as `objNull` and stays so for the whole wait, so "stand" sends the block by its net id and looks it up there at each try.
- A VR block made with `skd_fnc_create` on a dedicated server is made at [0, 0] and then moved into place. Now and then the player's machine keeps it at [0, 0] for over 10 s while the server has it in place (r-20261209-130812-7). "stand" waits 5 s for a ray down through the feet to meet the block's top on the player's machine, and else has the server put the block in place again, at most three times.
- The engine pushes a unit put against a rock or a building out of it. With ACE's medical a unit hurt so falls unconscious and throws no more: at `Land_BluntRock_spike` p1 lay `INCAPACITATED`, `ACE_isUnconscious` true, and the throw key did nothing ten times (r-20261210-070941-8). A check that moves the thrower from target to target therefore keeps it from taking damage while it stages its throws, and "cleanup" gives damage back; it holds the hook's decision, not the thrower's health.
- On a dedicated server a target the server has made can reach the player's machine late, and a throw made before it has arrived flies past it: a hook once touched 14 m beyond a roof's lip (r-20261210-073655-11). A check waits, with a ceiling, for a ray on the player's machine to meet the target where it aims.
- The oracle's railing allowance is the catch height less 0.15 m, three ray steps, so a railing within a step of the catch height does not make a target whose decision turns on centimetres.
