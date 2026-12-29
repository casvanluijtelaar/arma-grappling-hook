---
type: Documentation
title: The acceptance suite of M01
description: "How the checks throw the hook as the player, aim it, find lips without the mod, and forge landing reports as a modified client."
---

# The acceptance suite of M01

What the checks are and what each holds is in `suite.md`. This is how M01's helpers, `tests/_lib/acceptance_m01.sqf`, throw, aim, find lips and forge.

## Throwing as the player

A check throws with the game's own throw, `forceWeaponFire` on the hook's muzzle of `Throw`, as the player's throw key does (`throw`). The hook is the only magazine p1 carries (`kit`), so the game's throwable selection holds it. The game throws only once the unit is ready, so the helper presses again, at most five times, until the hook leaves the hand. A one-shot `Fired` handler (`arm`) logs where the hook left the hand and its velocity, follows the projectile each frame, and keeps its first `HitPart`, `Deflected` or `Deleted` as the contact.

Where p1 looks as a check starts is not the check's to say, so a throw whose flight is read (`THR-01`) is turned to an elevation of its own.

## Aiming

A script cannot set where the player looks up or down. To hit a point, `arm` turns the hook in the first frame after it leaves onto the low arc to the target at the launch speed setting, `agh_throwSpeed`. In the check's own `Fired` handler would be too soon: the mod's handler runs after it and sets the speed again. The thrower stands 6 m out on a VR block sunk into the ground (`stand`), feet 1 to 1.5 m below the target, because a hook aimed level at a narrow top skims over it. A target with a fourth value, `true`, is lobbed at on the high arc: from 6 m it leaves at about 83 degrees and comes down behind a parapet within 0.1 m of its aim. A flat throw at a floor from its own height touches about 0.15 m past its aim. `stand` also stands a player up who is not: a stance key that reaches the game lowers the hand by up to 1.5 m.

## Finding lips without the mod

The checks never call the mod's edge finder. `lips` is the check's own reading of ROPE-03, a column of level rays every 0.05 m up an object's side: where a face that faces the thrower ends with a level top behind it, or a floor less than the catch height below. `realLip` does the same for a building's roof or a rock. `aimPoint` gives a point on the top or on the face below.

Only a throw that touches within 0.6 m of where it was aimed is judged. One that touches further on is the check's aim, not the mod's, and is listed in the evidence. The game names no object for a hook that hits some buildings, so a touch is judged by where it is. A throw's aim and touch barely scatter, so the same throw decides the same way run after run: a repeat does not widen the sample.

The thirty throws hold at most 2 misses, which is ROPE-03's rate read on a sample. Two misses could be the whole of a kind of edge that does not hold, so each kind, seven of them, is judged on its own too: at least 3 throws judged and at most 1 miss. The backend holds the whole set of targets.

## A modified client

US-061 assumes a debug console on a client. `forge` sends `agh_fnc_srvLanding` a report of the player's own with `remoteExecCall` to the server, as any client may. A control, a true report sent the same way, is caught, so a forged report that makes nothing is the server's refusal and not a report that never arrived. `nothingComes` waits for any rope, missed hook or decision more than the server had. In singleplayer the player's machine is the server, so this needs `dedicated-hc-*`.

That each dropped request is logged is read after the run: `shakedown logs --machine server --run <run> --check <check> --grep "AGH|refused"`.

## What building it learned

- A vehicle made where an object was deleted in the same second is wrecked by the engine's physics and kills a unit beside it. It is built 25 m from the others.
- The fall is read over the mission time, the clock the engine simulates the flight in. In a fresh session it ran about 6 % ahead of the machine's clock.
- A code sent to a machine arrives as a map. It goes as a string and is compiled there.
- An object that has not reached a machine arrives there as `objNull` and stays so for the whole wait. It goes by its net id and is looked up at each try.
- On a dedicated server a target can reach the player's machine late. A check waits for a ray on the player's machine to meet the target where it aims.
- The engine pushes a unit put against a rock or a building out of it and hurts it, so the thrower takes no damage while a check moves it from target to target.
