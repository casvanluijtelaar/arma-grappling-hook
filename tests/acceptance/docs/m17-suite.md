---
type: Documentation
title: The acceptance suite of M17
description: "How the test developer's checks of M17 load and fire the grapple gun as the player, time the launch speed, the load slowdown multiplier and the feet's brake on the face, read the motor's and the slide's legs at the rope and the weapon keys, what goes to G7, and how a second player is put in place."
---

# The acceptance suite of M17

The checks in `tests/acceptance/m17/` hold, of M17's stories, US-003 criteria 3 and 4 and US-028, and the requirements GUN-01, GUN-06, GUN-07 and ITM-04 of the grapple gun, CLB-03 for the player's weapon keys on the rope, CLB-04 for the load slowdown multiplier and CLB-11 for the feet's brake (`plan/milestones/m17.md`). US-017, US-076, US-078 and US-080, the loose rope (ROPE-11), a gun's catch (GUN-02) and solid ground under the feet (CLB-16) have no check until M14's test round (`tests/acceptance/coverage/index.md`). They are written from the contract alone: `spec/04-functional-requirements.md`, `spec/07-tech-stack.md`, section 6, `docs/grapple-gun.md`, `docs/climbing.md`, `docs/milestones/m17.md` and the stories. The helpers are the test developer's library file `tests/_lib/acceptance_m17.sqf`, `call skd_lib_acceptance_m17`; the checks also call M00's to M05's helpers (the scene, the placed rope, the cleanup, the pace of a climb, the state log).

Every check is tagged `acceptance`, `acceptance-m17` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m17` runs the milestone. Every check runs once, in `sp-cba`, and only GUN-07, which needs ACE's fatigue, in `sp-cba-ace` (the user's rule of 2026-12-16, ORD-09).

## The scenes

- **The wall** (`wall`): a VR block at [100, 130], its top 9 m above the ground, its face at y 124.75. A shot from the ground in front of it at a point 0.3 m under its top catches (`catch`).
- **M00's face** (`placed`): the two 18 m blocks of M00 with the long rope placed from the top and p1 on it from the top, the gun in hand.

p1 carries the gun, the gun hooks a check names and, where a check needs it, the MX with a spare magazine (`kit`), so a rifle reload has a magazine to take.

## The gun hooks

The gun's magazines are its own gun hooks, `agh_gunhook_short` and `agh_gunhook_long`, the user's decision of 2026-12-20 (ITM-04, `spec/07-tech-stack.md`, section 6.1). Every check that loads or fires the gun gives p1 gun hooks. Three words of ITM-04 are read as follows:

- **"A gun hook is no throwable: the game's throwable selection and ACE's never list it."** The game's selection is read by `currentThrowable`: with gun hooks alone carried it is none, with a thrown hook too it is the thrown hook, and no gun hook shows as loaded in `magazinesAmmoFull` but in `agh_gun` (a throwable carried shows as loaded in the muzzle of `Throw` that throws it). The section 6.1 contract, "of no muzzle of the game's `Throw`", is read from the config, by each muzzle's magazines, magazine wells and `compatibleMagazines`. ACE's selection takes its throwables from `Throw`'s muzzles, so the config holds it too, and no check runs in `sp-cba-ace` for it.
- **"Of no other weapon"** is read over every public weapon of `CfgWeapons` by `compatibleMagazines`, and over every magazine well of `CfgMagazineWells`.
- **"Shows in the Arsenal among the gun's magazines"** (ITM-03) is read as the gun hooks public (`scope` 2) and among `agh_gun`'s magazines; how the Arsenal shows them, and their pictures, are the user's in G7.

`acceptance/m17/GUN-01` reads "the hook leaves in the frame of the trigger or the next" as the Fired event's `diag_frameNo` at most one above the frame of the `forceWeaponFire` that it follows, and "never a throw's" as no `gestureState` or `animationState` naming a throw in any frame from the pull to 1.5 s after, longer than the 0.55 s the game's throw takes (C9).

## The player's keys and the mouse

A script cannot press a key of the game or move its mouse. Each check uses the engine's command that does what the key does:

| The player's | The check's stand-in | Why it stands in |
|---|---|---|
| trigger of the gun | `forceWeaponFire ["agh_gun", "agh_single"]`, asked again until a round leaves | the round leaves the muzzle as a trigger pull fires it |
| the aim | the round's velocity set in the first frame after it leaves, at the speed it left at, along a low arc at the target | the mod's own fired handler runs after the check's, so the check sets the heading one frame later, at the speed the mod gave; the flight from there is the engine's |
| dragging a hook onto the gun in the inventory | the game's `LoadMagazine` action with the hook the unit carries | it is the action the inventory's drag runs; the check waits for the gesture, then for the load |
| the reload key with the gun in hand | the engine's `reload`, asked again each second until the gun holds a hook, at most five times (`load`) | `spec/07-tech-stack.md`, section 6.5, names it as the game's reload a check gives; it reloads every weapon not full, and every other weapon of the kit is full. `agh_fnc_gunReload`, the reload by script, is a function of its own (`scriptLoad`), which no key runs |
| the primary-weapon and sidearm keys on the rope | `agh_fnc_weaponKey [unit, "primary" \| "handgun"]` | `docs/climbing.md`, "Weapons on the rope": on the rope the hold reads the two keys itself and selects the weapon by it, as the game's own switch waits on a state that never ends; a `selectWeapon` stand-in would pass where the player's key does not, which is the fault the user saw on 2026-12-20 (M17-013). `spec/07-tech-stack.md`, section 6.5, lists it as the press a check makes, answering `true` if it switched (M17-016) |
| move left and right on the rope | Shakedown's `pressKey` on the CBA keys `agh_moveLeft`, `agh_moveRight` | section 6.7 |
| climb up, climb down, slide | `agh_fnc_setClimbInput` and, where the key itself is under test, Shakedown's `pressKey` on the CBA key | `docs/climbing.md` names both |

## The launch speed

GUN-06 fires the hook "at the launch speed setting (section 1), 31.3 m/s by default, used as set, so a hook fired at 45° carries about 100 m over flat ground, and with no air friction as far as that speed carries it at any other elevation". `GUN-06` reads it so:

- **The speed it leaves at** is the hook's speed in the first frame after it leaves, where the check aims it (`arm`, `aim`): the game's own Fired event gives the speed of the gun's config, 31.3 m/s whatever the setting, before the mod's handler sets the setting's speed, so the speed is read after it. Within 2 % of `agh_gunSpeed`, at the default and at 20 m/s set.
- **45°**: a target out of reach of the speed has `arm` aim at the elevation to the target, so a target 200 m out and 200 m above the muzzle gives 45° within 1°.
- **"Carries about 100 m"**: the hook's first touch across the ground from where it left within 5 % of the range a flight with no air friction gives from there, v cos θ / g × (v sin θ + √((v sin θ)² + 2 g h)), with h the height it left from above the touch; at the default that range is 90 m to 110 m, "about 100 m". At 20 m/s it is about 42 m.

## Load and the load slowdown multiplier

CLB-04 multiplies hand climb speeds and the sideways speed by (1 − multiplier × load), never below the load factor floor and never above 1, the multiplier `agh_loadSlowdown`, 0.5 by default. Every check that times a hand climb or a walk reads the multiplier with the load and the floor (`US-003-4`, and M00's and M02's below). `CLB-04` times climbing up and down with a load of about 0.6 at the multiplier's default, at 0 and at 1 (factors about 0.7, 1 and 0.4, apart by more than the 10 % each is held to). A load that takes a climber to the floor at the default is 1.4, more than a backpack holds, so `acceptance/m02/CLB-04` sets the multiplier to 2 to read the floor.

## The feet's brake on the face

Section 1, "The feet's brake on the face": "Released at the far side of a walk, a climber swings back under the top, past it by no more than 0.25 m and back over no more than once, and is at rest within 10 s on a rope of 3 m to 10 m". `acceptance/m02/US-066-1` reads it at 6 m of rope above the hip and `CLB-11` at 10 m and 3 m, the ends of the range, from the release of move right held until gravity held p1:

- **Past the top**: the most p1 goes across the face from below the rope's top to the side it did not walk to, at most 0.25 m.
- **Back over once**: the times p1 goes over below the top from one side to the other, a side counted once p1 is more than 0.02 m out to it so the rest under the top is no crossing, at most two: past it, and back over once.
- **At rest within 10 s**: M02's `still`, 1 s under 0.05 m/s, reached within 10 s of the swing's time, within 0.1 m of below the top.

## The legs at the rope

A slide and a climb by motor hold the legs at the rope (CLB-01, GUN-07): the slide "the legs together below the hip and the rope running between the boots ... off the face", the motor "the feet together either side of the rope below the seat and off the face"; CLB-03 keeps the feet on the wall "in every move but a slide and a climb by motor". The contract gives no bar in centimetres, so `GUN-07-CLB-01` reads each foot's drawn joint (`selectionPosition` of `leftfoot` and `rightfoot` through `modelToWorldVisualWorld`, as M02 and M05 read the feet) in every frame from 0.5 s after the move began, the time section 1 gives the motor's pose:

- **Off the face**: more than 0.3 m out from it. M05 reads a foot on the wall as its joint within 0.3 m out of the face (`expectFeetOn`), so a foot beyond that is not on it.
- **At the rope**: nearer the rope than the face, the rope being the line `agh_fnc_ropePose` gives, at the foot's height.
- **Below the hip**: under the hip, 1 m above the unit's origin.

Holding still before and after, the same joints are on the wall by M05's reading, so the check tells the two apart on the same face. On the mod of `3c5c2f0` the feet lay 0.40 m to 0.51 m out from the face and 0.19 m to 0.27 m from the rope while moving, and 0.05 m out at rest. How the poses look is the user's in G7.

## The motor's pose and the weapon keys

GUN-07 gives the motor its own pose: `agh_rope_motor` on the wall and `agh_rope_swing_climb_gun` off it, never a hand climb's (`agh_rope_up_*`, `agh_rope_down_*`, `agh_rope_swing_climb*` but `_gun`). Section 1 times it: "in every frame after the first 0.5 s" of a climb by motor. The checks log `animationState` with the climb state in every frame (M05's state log), and `US-003-4` reads the states in effect while the climber goes up: with the gun in hand all are one of the motor's, none a hand climb's; with another weapon in hand all are hand climb states.

`US-003-4` switches with the player's weapon keys (CLB-03, GUN-07: "on a rope the player's own keys for the primary weapon and the sidearm switch to that weapon, holding still and while climbing by hand or by motor"): the primary-weapon key while climbing by motor, the sidearm key while climbing by hand, and both while holding still. Each press is read as `agh_fnc_weaponKey` answering `true` and the weapon then in hand.

## What M17 settles for earlier milestones' checks

- **M01's throw** (`tests/_lib/acceptance_m01.sqf`, `arm`): the aim is set in the first frame after the round leaves and not in the check's own fired handler, because the mod's fired handler runs after it and sets the throw speed again. Every M01 check that throws uses it.
- **`agh_fnc_ropePose` with a hip**: M17's exit criteria name its one-argument form. `acceptance/m02/MP-06`, `US-066-1`, `US-067-1` and M03's `seenAlike` call `[anchor] call agh_fnc_ropePose`.
- **`acceptance/m02/US-066-1`** reads the walk at `agh_speedSide`, the setting, so the faster walk of CLB-11, 1.2 m/s, needs no change: the speed on average to 80 % of the way, the hold at 30° within 3° once p1 is at rest with the key held, which a walk that swings past 30° and back before it holds comes to, and the 1 s bound of the speed. The speed is slowed by load with the load slowdown multiplier, and the swing back after the release is read by the feet's brake on the face (above): past the top by no more than 0.25 m, back over at most once, at rest within 10 s, where it read a swing past the top and rest within 15 s. `acceptance/m02/CLB-04` bounds a loaded walk by `agh_speedSide` times the floor, with the multiplier set to 2 (above).
- **The load slowdown multiplier** (M17-017): `acceptance/m00/CLB-02` and `acceptance/m02/US-006-1` time hand climbs by (1 − `agh_loadSlowdown` × load), within the floor and 1.
- **The thrown hook's launch speed** (M17-019): THR-01 gives a thrown hook one setting, `agh_throwSpeed`, 14 m/s by default, at every elevation. `acceptance/m01/THR-01-a-throwable-with-the-launch-speed` reads the default, throws at 14, 20 and 7 m/s, and turns a default throw to 45 degrees, which comes down within 5 % of the range with no air friction and 18 m to 23 m from the hand, "about 20 m" (US-042 criterion 6). M01's `arm` aims at the launch speed, and M01's cleanup sets `agh_throwSpeed` back to 14.
- **`acceptance/m05/ITM-03`** holds the gun hooks' models and pictures as it holds every item's.
- **M04**: `acceptance/m04/US-013-2` reads the hook's `audibleFire` from `agh_ammo_hook`, the gun's projectile (`docs/grapple-gun.md`). M17's checks use M04's pace of a climb.

## What goes to G7

The looks the user checks (`plan/milestones/m17.md`, G7): whether a throw and a shot look thrown, the bare hook in flight, on the lip and on the ground, the dry click of an empty gun, the hint, the climb with the gun in hand and the motor's pose, the rifle drawn with the player's own key, the walk along the wall, quick and loose, the loose rope's lie (over a roof or through it, which no bar holds), a balcony swung and climbed onto without slide, jitter or sinking, and a hook thrown and fired at nothing flying on.

## Putting a second player

On this machine the three game windows share one display and the one that holds the focus takes the mouse: p2's window held it, and p2's unit turned by itself, 7.9° to 173° within seconds, while no check ran. `skd_fnc_place` waits until the server sees the unit at the place and the facing given, and failed twice on p2 with the facing the mouse had turned it to (`r-20261222-223208-4`, `r-20261222-223513-7`). M06's checks put p2 with `putAt`, which sets the place and the facing on p2's machine and waits for the place alone.

## What goes to G7 with a second player

How another player sees a hook fly with its rope, a climber step off onto a balcony, and a climb by motor, and M06's G7 by hand with a second player (`plan/milestones/m06.md`): looks, which the user does from a second player's seat.

## What the checks do not hold and why

- **PERF-02**, a cost per frame, is not read by these checks: a frame time on this machine with Shakedown attached says nothing a player's machine would show, and the backend measures it (`docs/milestones/m17.md`).
- **THR-03's Take only for a hook that fits** (US-016 criterion 3) and **THR-01's rise of about 10 m straight up**, which M17-017 and M17-019 name, are neither M17's stories nor its requirements: US-016 and THR-03 are M10's and THR-01 M01's (`acceptance/m01/THR-01` reads the launch speed and the carry at 45 degrees), and a throw straight up needs the player to aim up, which a check cannot do (`m01-suite.md`, "Aiming").
