---
type: Documentation
title: The acceptance suite of M04
description: "How the test developer's checks of M04 fire the grapple gun as the player, aim it, time the ride and the reel, forge the gun's reports as a modified client, which setups they run in, what goes to G7 and to DEF-07."
---

# The acceptance suite of M04

The checks in `tests/acceptance/m04/` hold M04's stories US-003, US-004, US-013, US-017, US-018, US-028, US-029, US-030 and US-049 and its requirements FB-02, GUN-01 to GUN-07, ITM-04, MP-01, MP-02, PLAT-08, PLAT-09, ROPE-02, ROPE-05 and SIG-01 (`plan/milestones/m04.md`). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/grapple-gun.md`, `docs/multiplayer.md`, `docs/placed-rope.md`, `docs/climbing.md`, `docs/thrown-hook.md`, `docs/milestones/m04.md`, the stories and `spec/04-functional-requirements.md` and `spec/06-non-functional-requirements.md`. The helpers are the test developer's library file `tests/_lib/acceptance_m04.sqf`, `call skd_lib_acceptance_m04`; the checks call M00's to M03's helpers directly (the cleanup, the throw and the decision, the frame log, the settings, `agh_refused` listening, the other on a rope, the rope's state, every rope key). The M00 to M03 suites are unchanged.

Every check is tagged `acceptance`, `acceptance-m04` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m04` runs the milestone. A requirement held inside a story's check carries that check's tag: GUN-04 the misses of US-017 and US-018, GUN-05 US-049, GUN-07 US-003-3-2, ITM-04 US-028, MP-01 and ROPE-05 US-013-3 and US-030, MP-02 and PLAT-09 US-029, PLAT-08 US-030, ROPE-02 US-018-1-2, SIG-01 US-013.

## The scene

One VR block, `Land_VR_Block_04_F`, at [100, 130], made with M02's `make`: a face 9 m high whose top and face plane (y ≈ 124.75) `scene` reads by rays. `begin` cleans up, records `agh_decided` on the server, rests `p1`, makes the scene and gives `p1` the gun alone (`kit`). `standAt` stands `p1` a given distance south of the face, facing it. The rope checks of US-029-1 and US-030-1-3 use M03's rope on M00's face instead.

## Firing as the player

`fire` waits for the server to have the gun `LOADED` and `p1`'s machine one round in it with the gun in hand, then pulls the trigger with the engine's own `forceWeaponFire` on the fire mode `agh_single`, as the trigger does, until the gun fires. A player aims with the mouse, which a script cannot; `arm` stands in for the aim: a one-shot `Fired` handler for `agh_ammo_gun` sends the projectile on the low ballistic arc to the target at its own speed, notes the shot (`acc_m04_shot`: tick, muzzle, velocity, magazine, hands, feet, then the track and the first touch) and runs, in the shot's own frame, the forge a check gives it. The mod's decision is the server's from the hook's flight from there on.

- `onLine` fires at the face 0.3 m below the lip from 6 m, expects a catch and `p1` on the line.
- `skyShot` stands `p1` 12 m south facing away and fires 46.5 m up and 25 m out, where nothing lies within 51 m: a miss beyond the range.
- `trigger` pulls the trigger four times a second and notes each pull's gun state, rounds and climb state, and each shot (US-028-1).

## Timing the ride and the reel

The bars are `spec/04-functional-requirements.md`, section 1, "The grapple gun as a check times it".

- `ride` holds a CBA key by name for a time, or until `AT_TOP` or off the line, with M02's frame log running; `rate` reads the motor speed from the log from 0.3 s after the start, within 10 %, and how far a frame strays from the straight line.
- `gsWatch` logs on the server each change of the gun's `agh_gunState` and of the line anchors; `reel` reads the `REELING` and `LOADED` ticks; `reelHolds` holds the reel to the line out over `agh_reelSpeed`, capped at the range, within 0.5 s. The line out is read on the server just before the event that frees it: the line anchor to `agh_fnc_ropeHands`, or to `agh_bottomASL` for a ride to the ground, or the muzzle to the touch for a miss.
- `nothingLeft` holds the server to no line anchor, no rope beyond those staged and no missed hook, and each player's machine to no line and no rope segment drawn within 20 m of the face.
- `drawn` compares a machine's `agh_ropeDrawn` with the server's pose of the line (`agh_fnc_ropePose`), its ends with the anchor and the rider's hands as that machine draws them, and looks for a point at the map's origin.

## What the game does that a check allows for

- **The engine passes over an action asked for while another plays out.** A `DropWeapon` or a `forceWeaponFire` asked for while the weapon is still being raised or the unit's last move ends is not done, as a player's second click is not. A check asks again each 0.5 to 1 s until it is done. The hook is out only some seconds, so US-028-4 asks for the drop only while it is out, and fires again, up to three shots, where the hook is back first.
- **The line anchor lingers about 2 s after the hook is back**, as a rope's anchor waits for its own event. The reel and the line's freeing are timed by the gun's states, `REELING` to `LOADED`, and by the anchor's holder or the anchor going null, never by the anchor's deletion (US-004-2-4, US-029-3).
- **A side's knowledge of a unit outlives a session reset.** `east knowsAbout p1` stays as a run before left it, so US-013-2 holds its own soldier to learn nothing and its side to learn nothing new, rather than to an absolute 0.
- **A rifle takes up a magazine the unit already carries when it is added.** The magazine goes in before the weapon, or the rifle stays empty.
- **A soldier behind the 9 m block does not stir at a rifle fired on its far side** within 20 s. US-013-2's control fires in the open beside the soldier.
- **A number read on another machine can differ from the server's in its last digits.** `sameLine` compares the line's state field by field, the length and the bottom within 0.01 m, and names what differs.

## Forging the gun's reports

A modified client is `p1`'s own machine sending section 6.5's server functions itself. A forged landing goes in the frame of a real shot, before its hook has touched anything, through `arm`'s forge (GUN-06); reports with no shot to answer, on the line, and malformed misses go from the body (AUTH-03). A forged get on and retrieve for a line come from the other's machine, and a get on from a soldier the headless client made (US-049). These run on `dedicated-hc-*`: in singleplayer the player's machine is the server. That each dropped request is logged once, `AGH|refused|<function>|<sender>`, is read after the run with `shakedown logs --machine server --run <run> --check <check> --grep "AGH\|refused"`.

## Setups

- `sp-*` and `dedicated-hc-*` for every promise one player shows.
- `dedicated-hc-*` alone for a death and a respawn (US-004-2-4; singleplayer has none), forged reports (GUN-06, AUTH-03) and players who leave (US-029-1, US-029-3).
- `sp-cba` and `dedicated-hc-cba` alone for the stamina on the line (US-003-3-1): with ACE's advanced fatigue ACE keeps the stamina (DEF-02).
- `dedicated-two-*`, run on this machine since 2026-12-22 (DEF-07; tests/acceptance/coverage/), where `p2` takes the other's or the enemy's part: US-013-3, US-028-4, US-029-1, US-029-3, US-049-1-2.
- `dedicated-late-*`, run on this machine since 2026-12-22 (DEF-07; tests/acceptance/coverage/): US-030-1-3 and US-030-2.

## What goes to G7

The key hint of the line, which SQF cannot read; how the shot, the catch and the miss sound and how far a player hears them (US-013-1, with a second client listening on DEF-07); the dry click of a trigger pulled while the hook is out (US-028-1); the line's look from near and far; a crash while holding a rope or riding a line (US-029, DEF-05's fallback).
