---
type: Documentation
title: The acceptance suite of M17
description: "How the test developer's checks of M17 fire the grapple gun and throw the bare hook as the player, read the game's loose rope in flight and lying, hang the gun's rope held by nobody, read the motor's pose, stand a climber tied on a ledge, which earlier checks M17 brought in step, the readings the contract left open, and what goes to G7 and to DEF-07."
---

# The acceptance suite of M17

The checks in `tests/acceptance/m17/` hold M17's stories US-003, US-017, US-028, US-076, US-078 and US-079 (US-077 is deprecated, below) and the requirements behind them (`plan/milestones/m17.md`): the loose rope (ROPE-11, THR-03), the grapple gun as a hook thrower (GUN-01 to GUN-07, ITM-04), a catch that ties nobody (GUN-02), the motor's pose (GUN-07) and the holder on foot on a ledge (CLB-16, the length on foot and a fall caught on foot of `spec/04-functional-requirements.md`, section 1). They are written from the contract alone: `spec/04-functional-requirements.md`, `spec/07-tech-stack.md`, section 6, `docs/grapple-gun.md`, `docs/climbing.md`, `docs/milestones/m17.md` and the stories. The helpers are the test developer's library file `tests/_lib/acceptance_m17.sqf`, `call skd_lib_acceptance_m17`; the checks also call M00's to M04's helpers (the scene, the placed rope, the cleanup, the pace of a climb, the frame wait).

Every check is tagged `acceptance`, `acceptance-m17` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m17` runs the milestone. Every check runs once, in `sp-cba`, and only GUN-07, which needs ACE's fatigue, in `sp-cba-ace` (the user's rule of 2026-12-16, ORD-09).

## The scenes

- **The wall** (`wall`): a VR block at [100, 130], its top 9 m above the ground, its face at y 124.75. A shot from the ground in front of it at a point 0.3 m under its top catches (`catch`).
- **M00's face** (`placed`, `ledge`): the two 18 m blocks of M00 with the long rope placed from the top and p1 on it from the top. `ledge` adds five 1 m cubes side by side against the face under the rope, x 98 to 102, their tops 8 m above the ground, and climbs p1 down until it stands on them.
- **M01's stand** for a throw at a top a throw can reach, and open ground for a miss.

p1 carries the gun, the gun hooks a check names and, where a check needs it, the MX with a spare magazine (`kit`), so a rifle reload has a magazine to take.

## The gun hooks

The gun's magazines are its own gun hooks, `agh_gunhook_short` and `agh_gunhook_long`, the user's decision of 2026-12-20 (ITM-04, `spec/07-tech-stack.md`, section 6.1). Every check that loads or fires the gun gives p1 gun hooks, and every check that throws gives it thrown hooks. Three words of ITM-04 are read as follows:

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
| dropping the gun | the game's `DropWeapon` action into a ground weapon holder beside p1 | the action the inventory's drop runs |
| the move keys | `playMove` of the game's walking or running state each frame, `AmovPercM<wlk/run>SrasWpstDf` | the game's own movement carries the unit, as a key press does, and the mod holds it back where it holds a player |
| crouch and stand | `playActionNow "PlayerCrouch"` and `"PlayerStand"` | the actions the stance keys play |
| looking away from the wall | `setDir` | a climber faces the wall, so a hook fired at it from the rope starts inside it; turned away, the shot goes to a block behind |
| climb up, climb down | `agh_fnc_setClimbInput` and, where the key itself is under test, Shakedown's `pressKey` on the CBA key | `docs/climbing.md` names both |

## How the loose rope is read

The loose rope is the game's own rope (ROPE-11, C18): `agh_looseRope` is a rope object, local on the hook in flight, public on the missed hook's holder, and `agh_loose_end` its end object (`docs/thrown-hook.md`). The check reads it with the engine's own rope commands: `ropeEndPosition`, which gives the end at the end object and the free end, in AGL, and `ropeLength`. The bars are section 1's "The loose rope as a check reads it". Its words are read as follows:

- **"In flight its end at the hook is within 0.3 m of the bare hook the same machine draws in every frame, and within 2.5 m of the hook itself".** The check records, from the shot or the throw, once in every frame the machine draws (a `Draw3D` handler, `flight`), the hook's `getPosASLVisual`, the bare hook's visual position and the rope's ends. An `EachFrame` handler reads the simulation before the frame's draw: there the bare hook stood 1.18 m from the rope's end, a frame's travel, on every frame, while in the drawn frame the two were 0.18 m apart (`r-20261220-204010-8`, `r-20261220-204110-9`, then `r-20261220-204204-11`). What the player sees is the drawn frame, so that is where the bar is held. The end at the hook is the rope's first end, the one at `agh_loose_end`.
- **"As long as the item's rope"** is `ropeLength` within 5% of the item's length (15 m or 30 m).
- **"Lying, its end is within 0.3 m of the missed hook's eye"** (`tiedTo`) is read as the rope one of `ropes` of `agh_loose_end` and its end within 0.7 m of the holder's position: the eye is not a position the contract names, and the hook is some 0.4 m across (`docs/assets.md`), so the 0.3 m bar plus the hook's size bounds it from the holder's centre.
- **"Never both there, nor both gone, for more than 0.1 s"** (`swapWatch`) counts in every frame the non-null `agh_looseRope` objects of the projectile and of every `agh_hook_holder`, and the posed rope's drawn points.
- **"No bar holds the rest"**: where the free part flies and lies, and whether it lies over a roof or through it (the game's rope does not collide with buildings, `research/04-engine-ropes.md`, section 3), is not read; the user sees it in G7.

## A catch from the gun

A catch from the gun hangs a rope held by nobody, the shooter included, and leaves the shooter as they were (GUN-02, section 1, "The grapple gun as a check times it"). The checks read the new anchor as the one that was not there before the shot (`catch`), its `agh_holder` objNull, and the shooter's climb state unchanged: OFF on the ground, on their rope when fired from one (`GUN-02-1`), ON_FOOT when fired standing tied on a ledge (`GUN-02-2`). To climb it, p1 walks to the rope by the game's movement and takes "Get on rope" from the scroll menu (`walkOn`, CTL-02), as a player does.

## The motor's pose

GUN-07 gives the motor its own pose: `agh_rope_motor` on the wall and `agh_rope_swing_climb_gun` off it, never a hand climb's (`agh_rope_up_*`, `agh_rope_down_*`, `agh_rope_swing_climb*` but `_gun`). Section 1 times it: "in every frame after the first 0.5 s" of a climb by motor. The checks log `animationState` with the climb state in every frame (M05's state log) and read every state in effect from 0.5 s after CLIMBING_UP began to the climb's end (`climbPoses`): all are one of the motor's, none a hand climb's. With another weapon in hand the climb is a hand climb and its states are hand climb states (`US-003-4`).

## How the run-out is read

US-017-2 and GUN-04 say a hook that runs out of rope falls from there. The hook a machine draws is sampled once a frame, so at 80 m/s it is 1.3 m on between two frames, and the drawn hook overshoots the rope's length before the mod's run-out shows (18 m and 32 m were seen). So the check judges where the hook comes down: across the ground no further from the shooter than the rope's length laid out at 45°, within the range tolerance of 1.5 m. The frames are kept as evidence only.

## The holder on foot

The holder on foot is CLB-16's alone: a climber who comes down onto a ledge the rope passes (US-079). The check reads the length on foot as the distance from the rope's top to the holder's hip, the top 0.71 m out from the anchor along its facing (`docs/climbing.md`, "The swing"), and the hip 1 m above the feet, held within 0.1 m. A step off the ledge is caught when the climber is on the rope (HOLDING or AT_END) before their feet are 3 m under the ledge, never within 0.3 m of the ground, and with no damage (`US-079-4-2`). A vehicle or unconsciousness ends the hold on the server within 1 s (`CLB-16`).

## US-077 and the checks it leaves

US-077 is deprecated (`spec/stories/player/US-077-attached-to-the-grapple-guns-rope-on-foot.md`, the user's design of 2026-12-20): a shot ties nobody. Its checks are gone from the suite, and what of them the contract still promises is held where it now stands:

- `US-077-8-1` and `US-077-8-2`, a new rope fired from a rope or while tied, are `GUN-02-1` and `GUN-02-2`, the second standing tied on the ledge.
- `US-077-1-3`'s switch, shoot and reload while tied is `US-079-3`, on the ledge; its walk and crouch are `US-079-4` and `US-079-1`.
- `US-077-5`, a step off caught unhurt, is `US-079-4-2`, off the ledge.
- `US-077-6`, a vehicle or unconsciousness frees the rope, is `CLB-16`, on the ledge.
- `US-077-4`, the shooter held at the rope's whole length, has no promise left: the length on foot is the length above the hip a climber had (US-079-4), which `US-079-4` holds.

The readings of M17-008 (the loose end within 0.5 m of where the hook left) and M17-009 (no point of the lying rope under the surface) held the mod's own drawn rope; the contract keeps neither bar for the game's rope, and the checks read neither.

## The earlier checks M17 brought in step

- **M01's throw** (`tests/_lib/acceptance_m01.sqf`, `arm`): the aim is set in the first frame after the round leaves and not in the check's own fired handler, because the mod's fired handler runs after it and sets the throw speed again. Every M01 check that throws uses it.
- **`agh_fnc_ropePose` with a hip**: M17's exit criteria name its one-argument form. `acceptance/m01/ROPE-01`, `US-001-2`, `US-001-5`, `acceptance/m02/MP-06`, `US-066-1`, `US-067-1` and M03's `seenAlike` call `[anchor] call agh_fnc_ropePose`.
- **`acceptance/m02/US-072-5`**: CLB-16 stands a climber whose feet come down onto a ledge with room on it, so the slide from the top ends on the ledge, ON_FOOT; climb down at its edge then takes the climber through it to 3 m above the ground and back up through it, held to US-072's criterion 5, not pushed out sideways from the rope's line. US-072's criterion 5 says the same since M17-007: a ledge with room is not passed, a sill too shallow to stand on is. Climbing up from below through a ledge the rope runs through, not over, is read as passing it, since CLB-14's keep-out "does not stop movement up and down" and only a lip the rope lies over is a stop climbing up (CLB-13).
- **`acceptance/m02/US-071`** hangs p1 with 6.85 m of rope above its hip, its feet about 0.25 m above the ledge's top. With 6.6 m the feet hung 0.49 m to 0.51 m above it, at the 0.5 m bound of the reach to step off (section 1): the check failed in three of four runs, once with climb over offered and no refusal after the press, once with it never offered (`r-20261219-023908-76`, `r-20261219-050830-8`, `r-20261219-051510-9`). The lip now lies well inside the reach and well outside the 0.1 m of ground under the feet (CLB-16), and the check keeps p1's state before and after the press as evidence.
- **`acceptance/m01/US-025-3`**: a touch is on a top when the level surface a ray down finds lies from 0.2 m under the touch to 0.05 m above it, since the game gives a touch on the fire geometry, up to some 0.2 m off the geometry LOD (the same allowance the face test makes). With 0.05 m either way, a touch on a container's top 0.07 m behind the lip and 0.1 m above the top the ray found was read as an underside, and the mod's catch counted against it (`r-20261219-020207-75`). With the allowance it passed (`r-20261219-051825-12`).
- **`acceptance/m05/ITM-03`** holds the gun hooks' models and pictures as it holds every item's.
- **M04's line**: the gun's line is removed whole (`plan/milestones/m17.md`, `docs/grapple-gun.md`), so the M04 checks of the line, its reel, its rider and its gun state are not in the suite, and M17's checks hold US-003, US-017, US-028 and the gun's requirements. `acceptance/m04/US-013-2` reads the hook's `audibleFire` from `agh_ammo_hook`, the gun's projectile (`docs/grapple-gun.md`). M04's library stays, as M17's checks use its frame wait and its pace of a climb.

## What goes to G7

The looks the user checks (`plan/milestones/m17.md`, G7): whether a throw and a shot look thrown, the bare hook in flight, on the lip and on the ground, the dry click of an empty gun, the hint, the climb with the gun in hand and the motor's pose, the loose rope's lie (over a roof or through it, which no bar holds), a ledge stood on without slide, jitter or sinking, and every feel of being held back and caught.

## What goes to DEF-07

What needs a second player or a late joiner: MP-01 and MP-02 for the gun's rope, PLAT-08 and PLAT-09 (a late joiner sees a missed hook with its loose rope; a shooter who leaves frees the rope), US-029-3, US-030-2, US-076-4 (every machine has the one loose rope), one holder at a time on the gun's rope (US-078-1), and a holder on foot killed, which a singleplayer game ends.

## What the checks do not hold and why

- **US-079 criterion 7, a sill with no room for a crouch**: M00's face has no sill a cube can make without being a ledge itself, and the room check's crouch height is not in the contract to build one to; it is G7's.
- **US-079 criterion 6, climb over from beside the ledge** and **criterion 9, every rope type**: the placed rope stands for every rope, as CLB-16 says it holds on every rope whatever put it up; US-078 holds the gun's rope climbed.
- **PERF-02**, a cost per frame, is not read by these checks: a frame time on this machine with Shakedown attached says nothing a player's machine would show, and the backend measures it (`docs/milestones/m17.md`).
- **GUN-02 fired from a vehicle** is not staged: the checks fire from a rope and while standing tied on a ledge; a seat that lets a passenger fire a handgun was not built.
