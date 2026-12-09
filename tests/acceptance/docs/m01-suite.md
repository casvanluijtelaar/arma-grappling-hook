---
type: Documentation
title: The acceptance suite of M01
description: "How the test developer's checks of M01 throw the hook as the player, aim it, find the lips themselves, forge landing reports as a modified client, judge the log after the run, what goes to G7, and what building them learned."
---

# The acceptance suite of M01

The checks in `tests/acceptance/m01/` hold M01's stories US-001, US-025 and US-061 and its requirements AUTH-03, FB-01, FB-02, ROPE-01, ROPE-02, ROPE-03, THR-01 and THR-02 (`plan/milestones/m01.md`). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/thrown-hook.md`, `docs/placed-rope.md`, the stories and `spec/04-functional-requirements.md`. The helpers are the test developer's own library file, `tests/_lib/acceptance_m01.sqf`, called as `call skd_lib_acceptance_m01`, a map of helpers by name. The M00 suite is unchanged.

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

The checks never call the mod's edge finder. "lips" is the check's own reading of ROPE-03, a column of level rays every 0.05 m up an object's side. A lip is where a face that faces the thrower ends, with a level top 0.08 to 0.6 m behind it, or a floor less than the catch height minus 0.05 m below (a railing, parapet or sill), nothing within 1.5 m below the point 1 m out, and open space 0.12 m above out to 1 m. Each lip gives a top aim point 0.3, 0.2 or 0.1 m behind it and a face point 0.3 m below it. "catchRound" throws at the first lip on each side, onto the top and onto the face, straight on and 45 degrees either way, and every throw is made before the check judges, so a failure lists every throw that went wrong.

A throw that touches some other object than its target is the check's aim, not the mod's: the step "every throw touches the object it is aimed at" fails then.

## Trees, bushes and wire fences

The hook passes through the tree, bush and wire fence models on its way, as the game's projectiles do through thin plants and mesh. US-025-1 aims at them on the `FIRE` geometry and asserts the miss and the missed hook; it does not ask the hook to touch them.

## A modified client

US-061 and AUTH-03 assume a debug console on a client. "forge" sends `agh_fnc_srvLanding` a report of the player's own with `remoteExecCall` to the server, as any client may. To race a real throw, "forgeCode" sends it at the apex of a real throw, before the hook touches anything: the forged report answers the throw and the mod's own report then finds no throw left. US-061-3 holds a control, a true report sent the same way, which the server decides a catch, so a forged report that makes nothing is the server's refusal and not a report that never arrived. "nothingComes" waits 4 s for any rope, missed hook or decision more than the server had, the dropped report's wait of 2 s with room.

## Logs

That each dropped request is logged once, `AGH|refused|agh_fnc_srvLanding|<sender>`, is read after the run, as a check cannot read the server's log: `shakedown logs --machine server --run <run> --check acceptance/m01/AUTH-03-a-malformed-landing-report-is-dropped --grep "AGH|refused"`. The coverage of M01 records the count.

## What building the suite learned

- A vehicle made where an object was deleted in the same second is thrown by the engine's physics and wrecked, killing a unit beside it. US-025-1 builds the vehicle 25 m from the other targets.
- `call` without arguments passes the caller's `_this`; a helper with `params` called from code sent to a machine gets that machine's arguments. Pass the helper its own arguments.
- The projectile's track ends with frames after the contact, at rest. THR-01 measures the flight before the contact only.
- A forge passed to a machine as code arrives as a map; it goes as a string and is compiled there.
