---
type: Documentation
title: The acceptance suite of M01
description: "How the test developer's checks of M01 throw the hook as the player, aim it, find the lips themselves, forge landing reports as a modified client, judge the log after the run, what goes to G7, and what building them learned."
---

# The acceptance suite of M01

The checks in `tests/acceptance/m01/` hold M01's stories US-001, US-025 and US-061 and its requirements AUTH-03, FB-01, FB-02, ROPE-01, ROPE-02, ROPE-03, THR-01 and THR-02 (`plan/milestones/m01.md`), and THR-03 as far as US-025 criterion 2 brings it in: a hook that misses falls as a missed hook, and no thrown hook disappears. They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/thrown-hook.md`, `docs/placed-rope.md`, the stories and `spec/04-functional-requirements.md`. The helpers are the test developer's own library file, `tests/_lib/acceptance_m01.sqf`, called as `call skd_lib_acceptance_m01`, a map of helpers by name. The M00 suite is unchanged.

Every check is tagged `acceptance`, `acceptance-m01` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m01` runs the milestone and `--tag US-025` a story.

## Setups

- A throw and its decision: `sp-*` and `dedicated-hc-*`, the server deciding on a machine with no player.
- What every player sees (the rope drawn, the missed hook falling, the rope count): `sp-*` and `dedicated-two-*`, p2 watching.
- A player who joins later: `dedicated-late-*`, p2 joined by the check with `skd_fnc_join`.
- A modified client (US-061, AUTH-03): `dedicated-hc-*` only. In singleplayer the player's machine is the server, so there is no client to forge from.

## Throwing as the player

A check throws with the game's own throw, `forceWeaponFire` on the hook's muzzle of `Throw`, as the player's throw key does ("throw"). The hook is the only magazine p1 carries ("kit"), so the game's throwable selection holds it. The game throws only a frame or more after the magazine was added and once the unit is ready, so the helper waits two frames and presses the throw again, at most five times, until the hook leaves the hand.

A one-shot `Fired` handler on p1 ("arm") logs where the hook left the hand and its velocity, follows the projectile each frame, and keeps its first `HitPart`, `Deflected` or `Deleted` as the contact, as the mod's own report does (`docs/thrown-hook.md`).

## Aiming

A check cannot set where the player looks up or down. To hit a chosen point, the `Fired` handler turns the hook in the frame it is thrown onto the low arc to the target, at the speed THR-01 gives a throw up to 45 degrees, `sqrt (g x agh_throwReachHorizontal)`. That is the speed and the arc a player who aimed there would throw, and the mod sets the speed from the direction a frame later, so the aim stays THR-01's. The thrower stands 6 m out on a VR block sunk into the ground ("stand"), feet 1 to 1.5 m below the target, because a hook aimed level at a narrow top skims over it. A top is aimed 0.1 m into its surface, a roof from a hand 1 m above it.

THR-01's speed above 45 degrees, and the look of a throw, need the player to aim up: the user throws at 45 degrees and straight up in M01's G7, as `docs/milestones/m01.md` lists.

## Finding lips without the mod

The checks never call the mod's edge finder. "lips" is the check's own reading of ROPE-03, a column of level rays every 0.05 m up an object's side. A lip is where a face that faces the thrower ends, with a level top the top depth deep behind it, met by a ray down the top depth and 0.05 m behind the lip, or a floor 0.2 to 0.6 m behind it less than the catch height minus 0.15 m below (a railing, parapet or sill), or, behind a top too shallow to be one, no more than the catch height and its 0.05 m below; nothing within 1.5 m below the point 1 m out, and open space 0.12 m above out to 1 m. A top shallower than the top depth with no such floor behind it is no top by ROPE-03 part 1 and gives no lip: the 0.1 m sill of `Land_Cargo_Patrol_V1_F`'s west window on the geometry LOD, 1.127 m above the floor behind it (the fire and view geometry close the window with a shutter, which a hook touches), the 0.09 m top of its east wall, 2.5 m above the floor behind it, and the 0.1 m tops of `Land_Cargo_Tower_V1_F`'s lower beams, with nothing within 3 m below behind them. The rays down start 0.15 m above the lip, so a plate leaning over a top, as over `Land_Cargo_Tower_V1_F`'s gratings, does not hide it. A lip with neither a top nor a face to aim at gives no throw, and the search goes on to the next column. Each lip gives a top aim point 0.3, 0.2 or 0.1 m behind it and a face point 0.3 m below it. A throw is listed as `[target, dir, approach, kind, aimed at, contact, decision, origin]`: `dir` is the way the hook travels, so `dir` 180 is the target's north side, and the thrower stands 6 m from the aim the way `dir` + 180 + `approach`, outside the target: north-east of the aim for `dir` 180 and `approach` 45, north-west for -45. "catchRound" throws at the first lip on each side, onto the top and onto the face, straight on and 45 degrees either way, and every throw is made before the check judges, so a failure lists every throw that went wrong.

Only a throw that touches within 0.6 m of where it was aimed is judged. One that goes through a railing's gap or a window and touches further on is the check's aim, not the mod's: it is listed in the evidence and not judged, as is a side where the check finds no lip. Every target must have throws that were judged, or the check fails on its own aim. The game names no object for a hook that hits some buildings (`HitPart` gives a null object on the houses, the shop and the cargo buildings), so a touch is judged by where it is, never by the object alone.

A throw that touches where ROPE-03 gives no edge whatever lies near ("noEdge") is not a throw at a lip either: a face running on higher than the catch height above the touch, which ROPE-03 counts the flat wall face, a miss target, an underside, a surface facing more than 30 degrees below level, and a touch just above a top, up to 0.2 m, whose arrival, the hook's velocity at the touch, runs on 1 m and meets nothing on the geometry LOD ("flies on"): ROPE-03 counts it on no surface, a miss, as a hook thrown level that grazes the sill of `Land_Cargo_Patrol_V1_F`'s north window, open on the geometry LOD, flies on into the cabin (M17-005). The first happens where a lip is a narrow ledge with a wall rising behind it, as on `Land_Cargo_Patrol_V1_F`: a hook aimed onto the ledge that strikes the wall just above it; the second where a rock overhangs below its lip, as on `Land_BluntRock_wallH`. The touch is on a top when a ray down just in front of it finds a level surface within 0.05 m; on an underside when a ray up and in through it meets a surface facing down there; and on a face that runs on when level rays 0.3 m, 0.6 m and the catch height plus 0.15 m above the touch meet a face within 0.1 m, along the hook's way, of the face a level ray at the touch's height meets, so a face set back behind a ledge is not taken for the one touched. The face is found by that ray on the geometry LOD rather than taken at the touched point, because the game reports a touch on the fire geometry, which on `Land_Cargo_Patrol_V1_F`'s north face lies 0.17 m behind the geometry LOD's face (run r-20261209-221754-2). Such throws are listed apart, and none may catch.

The bar is ROPE-03's, per kind of target: of each kind's judged throws in the run, at least 95 in 100 catch (US-025 criterion 3). The check reads the rate on the throws of the one run, so with fewer than 20 judged throws of a kind every one must catch. US-025-4 and US-025-5, whose kinds catch short of every throw, throw at every side of each target, as ROPE-03 asks for landings from every side a hook can arrive, so that each kind has 20 judged throws or more and the rate does not turn on a single throw. A throw's aim and its touch barely scatter, so the same throw decides the same way run after run: a repeat does not widen the sample, and the rate is not pooled across runs. The kinds are the flat roof, the tower platform, the rock cliff, the container, the wall top, and the balcony or window sill, one kind on the houses of US-025-6, where the check cannot tell a sill's lip from a parapet's.

The rock cliff is held at its real lips only ("realLip", US-025-5): the top is level, at least the top-normal setting, and at the same height within 0.05 m at 0.05 m, 0.1 m and the top-depth setting behind the lip, so it meets the face at a corner; and nothing lies within the drop setting below the lip 0.3 m out, so the face drops sheer. Each side takes the lowest real lip of the first column that has one. A lip that fails either is a rough rounded rock (`plan/deferred/06-rough-rounded-rocks.md`) and is not thrown at; `Land_StoneSharp_small`, whose every lip is rough, is not a target.

The flat roof and the tower platform are held at lips with a top under the hook's way back from each of the three approaches ("topEachWay", US-025-4): from where the hook is aimed back to the lip, straight on and 45 degrees either way, rays down every 0.05 m meet the target within 1 m above and 0.3 m below the lip, but for a gap of one ray, narrower than 0.1 m (ROPE-03). The column at the middle of the south side of `Land_Cargo_Patrol_V1_F`'s platform runs along a 0.06 m beam beside the ladder hatch, with 0.1 m of floor at the lip and the hatch behind it; a hook from 45 degrees meets the beam's side over the hatch, where ROPE-03 gives no top, so that side is thrown at the next column (M01-007). The rock cliff is not held to it: a hook from 45 degrees can leave a rock's narrow top at a corner and still touch where it was aimed.

The window sill has no throw of its own. On `Land_i_House_Big_01_V1_F` and `Land_i_House_Big_02_V1_F` the check's rays find the balcony parapets and the eaves, and no sill; on `Land_i_Stone_HouseBig_V1_F` they find lips whose every throw goes past into the house (run r-20261209-060924-34), so US-025-6 does not throw at it. The sill waits for an aim the check can make, and is in M01's G7 for the user.

## A throw always ends

That a thrown hook is decided and then is a rope or a missed hook (THR-02, THR-03, `docs/thrown-hook.md`, "The server's decision") is held apart from whether it catches. `THR-03-a-thrown-hook-never-disappears` throws 30 times, at a wall face and onto a container top, and judges each throw only by its decision within 8 s and what the decision leaves, never by which way it went. A check that judges catches would keep a finding about a lost hook open on a finding about missed catches, so the catch targets' checks of US-025 carry no finding about lost hooks, though they still list a throw left undecided.

## Trees, bushes and wire fences

The hook passes through the tree, bush and wire fence models on its way, as the game's projectiles do through thin plants and mesh. US-025-1 aims at them on the `FIRE` geometry and asserts the miss and the missed hook; it does not ask the hook to touch them.

## A modified client

US-061 and AUTH-03 assume a debug console on a client. "forge" sends `agh_fnc_srvLanding` a report of the player's own with `remoteExecCall` to the server, as any client may. To race a real throw, "forgeCode" sends it at the apex of a real throw, before the hook touches anything: the forged report answers the throw and the mod's own report then finds no throw left. US-061-3 holds a control, a true report sent the same way, which the server decides a catch, so a forged report that makes nothing is the server's refusal and not a report that never arrived. "nothingComes" waits 4 s for any rope, missed hook or decision more than the server had, the dropped report's wait of 2 s with room.

## Logs

That each dropped request is logged once, `AGH|refused|agh_fnc_srvLanding|<sender>`, is read after the run, as a check cannot read the server's log: `shakedown logs --machine server --run <run> --check acceptance/m01/AUTH-03-a-malformed-landing-report-is-dropped --grep "AGH|refused"`. The coverage of M01 records the count.

## What goes to G7

- THR-01 above 45 degrees: a throw at 45 degrees lands the horizontal reach away, one straight up rises the vertical reach. A check cannot aim the player up.
- THR-01 with ACE's advanced throw and Animated Grenade Throwing's throw: the check drives the game's throw only.
- FB-01 and FB-02 as seen and heard: how the hook flies, how the missed hook falls and lies, and that the two sounds sound different and carry. The checks hold the classes, the files, the counts and the places.
- US-025 criterion 3 for the window sill, which the check cannot aim at (above).

## What building the suite learned

- A vehicle made where an object was deleted in the same second is thrown by the engine's physics and wrecked, killing a unit beside it. US-025-1 builds the vehicle 25 m from the other targets.
- `call` without arguments passes the caller's `_this`; a helper with `params` called from code sent to a machine gets that machine's arguments. Pass the helper its own arguments.
- The projectile's track ends with frames after the contact, at rest. THR-01 measures the flight before the contact only.
- A forge passed to a machine as code arrives as a map; it goes as a string and is compiled there.
- A unit placed into a rope's bottom by a face is pushed out by the engine and `skd_fnc_place` times out; "takeDown" stands 1 m out from the bottom, falls back to the top behind the lip for a rope whose bottom is out of reach, and then moves p1 40 m off, where its body does not block the next target's rays.
- A wait's arguments go to its machine once. An object that has not reached that machine yet arrives as `objNull` and stays so for the whole wait, so "stand" sends the block by its net id and looks it up there at each try.
- A VR block made with `skd_fnc_create` on a dedicated server is made at [0, 0] and then moved into place. Now and then the player's machine keeps it at [0, 0] for over 10 s while the server has it in place (r-20261209-130812-7). "stand" waits 5 s for a ray down through the feet to meet the block's top on the player's machine, and else has the server put the block in place again, at most three times.
- The catch targets' checks move the thrower from block to block beside rocks and buildings some 70 times, and the engine pushes a unit put against a surface out of it. With ACE's medical a unit hurt so falls unconscious and throws no more: at `Land_BluntRock_spike` p1 lay `INCAPACITATED`, `ACE_isUnconscious` true, and the throw key did nothing ten times (r-20261210-070941-8). "catchTargets" therefore keeps the thrower from taking damage while it stages its throws, and "cleanup" gives damage back; these checks hold the hook's decision, not the thrower's health. A throw that does not leave the hand lists the thrower's state as evidence.
- On a dedicated server a target the server has made can reach the player's machine late, and a throw made before it has arrived flies past it: US-001-1 once touched 14 m beyond the roof's lip (r-20261210-073655-11). "seen" waits up to 10 s for a ray on the player's machine, on the geometry or view LOD and the fire or geometry LOD, to meet the target where the check aims, and lists what the ray meets when it does not. "catchAt" fails on it as its staging; "catchRound" throws anyway and lists it, since a throw that touches away from its aim is not judged.
- Each throw lists where the hook left the hand, the origin the server pulls the hook toward, so a reading that turns on where the thrower stood can be checked against the run.
- The oracle's railing allowance is the catch height less 0.15 m, three ray steps, so a railing within a step of the catch height does not make a target whose decision turns on centimetres.
