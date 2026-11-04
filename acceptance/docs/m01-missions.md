---
type: Documentation
title: The M01 missions
description: "How the acceptance missions m01-throws, m01-reach and m01-forged aim the game's own throw at the targets of ROPE-03, find their lips independently of the mod, judge what each throw left, and forge landing reports, and what building them learned about the game's throw."
---

# The M01 missions

Three missions hold the checks of M01 (`acceptance/README.md`): `m01-throws` (throws at the catch and miss targets of ROPE-03, and what each catch and miss leaves), `m01-reach` (the throw's speed with the reach settings away from their defaults, and the rope's reach) and `m01-forged` (a modified client's landing reports). Each is `missions/common/` plus its own folder; the M01 missions bring their own `initServer.sqf` and `initPlayerLocal.sqf`, and share `missions/common/acc_throw.sqf` beside `acc_lib.sqf`.

## What runs where

| Machine | File | Does |
|---|---|---|
| server | `initServer.sqf` | Builds the targets by script, each on its own site of VR, set straight with its simulation off; vehicles and the person are locked and take no damage; the trees and bushes are their models as simple objects, as vanilla has no class for them. Records every `agh_decided` and `agh_soundPlayed` with the server's time and sends the list to every machine (`acc_decs`, `acc_snds`, in `acc_throw.sqf`). On a dedicated server, starts the late client `p3` once a rope is up (`m01-throws`) and ends the mission when the thrower is done. |
| `p1`, or the singleplayer machine | `acc_thrower.sqf` | The thrower: every check line but the other players' `US-001-2` lines. |
| `p2`, `p3` | `acc_throw.sqf` | On each `acc_cmpA`, compare their own `agh_ropeDrawn` of each rope named with the server's rope and log `US-001-2` (`acc_fnc_cmp`). |
| `hc1` | none | Runs nothing. |

## A throw

`acc_fnc_throw` stands the thrower at a point, facing a way, and throws with the game's own throw, `forceWeaponFire` with the hook's muzzle (`spec/07-tech-stack.md`, section 6.5). The hooks are the thrower's only throwables, so `currentThrowable` is the hook. A `Fired` handler on the thrower takes the hook in flight: its position and velocity as it leaves the hand, and, through the projectile's own `HitPart` and `Deflected` events, its first contact (time, point, object, normal). The throw is followed every frame until the mod removes the hook, and then the server's decision for the thrower is polled for (6 s), with the sounds the server played and, on a catch, the first frame this machine draws the new rope (`agh_ropeUp` and `agh_ropeDrawn`). A miss's `agh_hook_holder` is the one that appeared after the throw.

## Aiming

The game's throw leaves the hand at about 6° to 11° above level whatever the thrower or an AI looks at (`doWatch`, `lookAt` changed nothing), so a check cannot aim up; it aims by where the thrower stands. The first throw of a mission, on open ground, is fitted to a model in the thrower's frame: the hook's height over the distance flown is a parabola `z(s) = a + b s - c s²` with `c = g / (2 vH²)`, beside an offset to the right and a heading a fraction of a degree off the thrower's. Each of the 2026-11-04 throws met its aim within 0.08 m to 0.26 m. `acc_fnc_solve` then puts the feet where the arc reaches the target point at the azimuth asked: arriving about 25° down onto a top (`top`), at the top of the arc onto a face (`face`), or from a set distance (ROPE-02's `far`). Where the feet would be above the terrain, the thrower stands on a floating 20 ft container, moved so its top is at the feet.

A throw at a catch target that lands more than 0.5 m from the point aimed at is not judged: its line is `AGH_INFO`, and a target with no landing on it fails its summary line. A throw at a miss target is judged wherever it lands, as US-025 criterion 1 promises a miss for any hook thrown at one. This is SPK-03's rule (`docs/milestones/m01.md`: only landings whose first surface was the aimed point count).

## The lips

`acc_fnc_lips` finds a target's lips from the outside, independently of the mod's edge finder: horizontal rays every 0.05 m up three or five columns across each side, on the geometry LOD with the view LOD as fallback. A lip is where a face that faces out ends and the ray 0.05 m higher passes over it, with a level top behind it at the lip's height at least 0.15 m deep, or a level floor up to 1.0 m lower within 0.6 m behind it (a railing, parapet or sill); nothing within 1.6 m below the lip 1 m out; and nothing in front of the lip 0.12 m above it out to 1 m. That is ROPE-03, parts 1 and 2, as the spec states them. A `top` throw aims 0.6 m behind the lip (half the top's depth on a thinner top, 0.03 m on a railing); a `face` throw aims 0.4 m below the lip on the face.

## What building it learned

- Right after a mission starts, and for a few seconds after the thrower is moved, `forceWeaponFire` throws nothing, and a throw asked for too often can still come later as a second hook. The thrower waits for the game's clock to pass 8 s before its first throw and 5 s after the last throw of the same muzzle, asks once a second up to eight times, and throws short and long hooks by turns. A throw takes about 5 s. A throw that let more than one hook go is not judged.
- The velocity in the thrower's `Fired` handler is the magazine's `initSpeed`, 12.13 m/s, whatever the reach settings: the speed THR-01 gives shows from the next frames on (15.66 m/s with a reach of 25 m). The check takes the speed at the hand from the flight: the speed across the ground, and the climb at the hand's height from `v_z² = v_z(t)² + 2 g (z(t) - z_hand)`. Over a flight the speed across the ground stays the same to 0.1 mm/s.
- Singleplayer runs `initServer.sqf` and `initPlayerLocal.sqf` on one machine, so a file both compile must register its server handlers once (`acc_srvRecorded`), or every decision and sound is recorded twice.
- The hook of a throw from 10 m away can fly over a thin wall or through a tower's open floor and land more than 15 m from where it left the hand; the server then decides `outOfReach`, as ROPE-02 has it.
- A wire fence and a bush let most rays and hooks through: a throw at a bush aims through its middle 0.5 m up, and every throw at a miss target is judged, wherever it lands.
- Of the passing catch targets, the lip finder finds no lip on `Land_i_House_Big_01_V1_F` and `Land_i_Stone_HouseBig_V1_F` with three to seven columns a side, so they are not in the mission; `Land_i_House_Big_02_V1_F` gives its balcony railings and its roof. A throw at a balcony railing mostly passes through the railing or lands off the point aimed at.
- The drawn rope's own segments are in the geometry under its bottom: a ray looking for what the rope ends on skips them (`rope.p3d`).
- `removeAllWeapons` takes the game's `Throw` weapon too, after which nothing can be thrown.
- A miss on open ground leaves the `agh_hook_holder` at the touched point; the game's "Take" (`action ["TakeMagazine", holder, item]`) gives the hook back and the empty holder goes.
- A landing on VR's open ground is at 5 m ASL, the terrain's height there.
