---
type: Documentation
title: The acceptance suite of M17
description: "How the test developer's checks of M17 fire the grapple gun and throw the bare hook as the player, read the game's loose rope in flight and lying, follow a hook that flies on past its rope, time the launch speed, the load slowdown multiplier and the feet's brake on the face, hang the gun's rope held by nobody, read the motor's and the slide's legs at the rope and the weapon keys, take a climber off the rope onto a ledge or a balcony and stop a climb under one, which earlier checks M17 brought in step, the readings the contract left open, what goes to G7, and how a second player and a late joiner (DEF-07) see the loose rope and share the gun's rope."
---

# The acceptance suite of M17

The checks in `tests/acceptance/m17/` hold M17's stories US-003, US-017, US-028, US-076, US-078 and US-080 (US-077 and US-079 are deprecated, below) and the requirements behind them (`plan/milestones/m17.md`): the loose rope (ROPE-11, THR-03), the grapple gun as a hook thrower (GUN-01 to GUN-07, ITM-04), a catch that ties nobody (GUN-02), the motor's pose (GUN-07), the player's weapon keys on the rope (CLB-03), solid ground under the feet (CLB-16) and a surface over the head (CLB-14). They are written from the contract alone: `spec/04-functional-requirements.md`, `spec/07-tech-stack.md`, section 6, `docs/grapple-gun.md`, `docs/climbing.md`, `docs/thrown-hook.md`, `docs/milestones/m17.md` and the stories. The helpers are the test developer's library file `tests/_lib/acceptance_m17.sqf`, `call skd_lib_acceptance_m17`; the checks also call M00's to M04's helpers (the scene, the placed rope, the cleanup, the pace of a climb, the frame wait).

Every check is tagged `acceptance`, `acceptance-m17` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m17` runs the milestone. Every check runs once, in `sp-cba`, and only GUN-07, which needs ACE's fatigue, in `sp-cba-ace` (the user's rule of 2026-12-16, ORD-09).

## The scenes

- **The wall** (`wall`): a VR block at [100, 130], its top 9 m above the ground, its face at y 124.75. A shot from the ground in front of it at a point 0.3 m under its top catches (`catch`).
- **M00's face** (`placed`, `ledge`): the two 18 m blocks of M00 with the long rope placed from the top and p1 on it from the top. `ledge` adds five 1 m cubes side by side against the face under the rope, x 98 to 102, their tops 8 m above the ground, a ledge the posed rope runs straight through, and climbs (or slides) p1 down until solid ground under its feet takes it off the rope onto them.
- **The balcony beside the rope** (`US-080-1`): M00's face and rope, p1 at rest on it with about 10 m of rope above its hip, and three 1 m cubes against the face to its right, their near side 0.8 m from p1 and their top 0.02 m under its feet. Below.
- **The balcony over the climber** (`US-080-4`, `acceptance/m02/US-072-5`): cubes against M00's face under the rope with their underside 6 m (10 m in US-072-5) above the ground; p1 gets on at the face's foot and climbs up under them.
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
| the primary-weapon and sidearm keys on the rope | `agh_fnc_weaponKey [unit, "primary" \| "handgun"]` | `docs/climbing.md`, "Weapons on the rope": on the rope the hold reads the two keys itself and selects the weapon by it, as the game's own switch waits on a state that never ends; a `selectWeapon` stand-in would pass where the player's key does not, which is the fault the user saw on 2026-12-20 (M17-013). `spec/07-tech-stack.md`, section 6.5, lists it as the press a check makes, answering `true` if it switched (M17-016) |
| dropping the gun | the game's `DropWeapon` action into a ground weapon holder beside p1 | the action the inventory's drop runs |
| the move keys on foot | `playMove` of the game's walking or running state each frame, `AmovPercM<wlk/run>SrasWpstDf` | the game's own movement carries the unit, as a key press does |
| move left and right on the rope | Shakedown's `pressKey` on the CBA keys `agh_moveLeft`, `agh_moveRight` | section 6.7 |
| crouch and stand | `playActionNow "PlayerCrouch"` and `"PlayerStand"` | the actions the stance keys play |
| looking away from the wall | `setDir` | a climber faces the wall, so a hook fired at it from the rope starts inside it; turned away, the shot goes to a block behind |
| climb up, climb down, slide | `agh_fnc_setClimbInput` and, where the key itself is under test, Shakedown's `pressKey` on the CBA key | `docs/climbing.md` names both |

## How the loose rope is read

The loose rope is the game's own rope (ROPE-11, C18): `agh_looseRope` is a rope object, local on the hook in flight, public on the missed hook's holder, and `agh_loose_end` its end object (`docs/thrown-hook.md`). The check reads it with the engine's own rope commands: `ropeEndPosition`, which gives the end at the end object and the free end, in AGL, and `ropeLength`. The bars are section 1's "The loose rope as a check reads it". Its words are read as follows:

- **"In flight the bare hook each machine draws is within 0.3 m of where that machine draws the rope to start, in every frame it draws the rope".** The check records, from the shot or the throw, once in every frame the machine draws (a `Draw3D` handler, `flight`), the hook's `getPosASLVisual`, the bare hook's eye as drawn, the rope's ends and where the rope is drawn to start, `getPosASLVisual` of the first of its `ropeSegments` (`ropeStart`). What the player sees is the drawn frame, so that is where the bar is held; an `EachFrame` handler reads the simulation before the frame's draw, up to a frame's travel off.
- **"In the first frames of a rope, up to some 0.15 s, the engine draws it nowhere ... and the hook waits where its rope starts".** The rope counts as drawn from the first frame whose place is one a rope in flight can start at: within 5 m of the end by `ropeEndPosition`, since it lies some 0.1 s of the travel behind it, up to 4.2 m for the gun's hook (`docs/thrown-hook.md`), and no more than 0.5 m off the way that end has come (`firstDrawn`). The map's origin and the one place on the way from there fail that: with the distance alone, at 12 m, a place 7 m and one 10 m to the side of the throw counted as drawn and the check failed 2 runs in 3 (`r-20261227-112058-4`). Before that frame the hook may not move 0.05 m, and the frame comes within 0.2 s of the shot ("up to some 0.15 s", with some frames); after it the 0.3 m holds in every frame. `expectFlight` holds these with the bars below.
- **"A player sees one hook in every frame, never two, and never one that jumps ahead of its rope"** (`US-076-1-2`; `oneWatch`, `oneRead`). In every drawn frame from the first with a hook until 6 s after it leaves, the hooks the machine shows are counted: the bare hook in flight, any other object of a bare hook's model (the one on the lip) and the missed hook, none of them hidden (`isObjectHidden`). "Flies on with its rope to where it touched ... and only there does the missed hook, or the bare hook on the lip after a catch, show" is read as the last frame of the hook in flight within 0.5 m of the touch, since the end it is tied to is held 0.3 m behind the hook. What the hook flies at its last drawn speed until the next drawn frame counts as flown, as a machine that draws no frame for 80 ms cannot show it come in. A miss shows its missed hook within 0.6 s, the 0.5 s and a frame. That the hook does not go back is held to the same 0.5 m: as the missed hook takes the rope's end, the engine draws the rope up to 0.3 m back for a frame.
- **"And within 2.5 m of the hook itself or, where the hook flew further than 2.2 m since the frame drawn before, within that travel and 0.3 m of it".** The bar is 2.5 m or that frame's travel and 0.3 m, whichever is larger, with 0.01 m for the rounding of positions read in different frames (`flight`, `overBar`); the first drawn frame's travel runs from where the hook left. Section 1 gives the reason: the end is set 0.3 m behind the hook and never ahead of it, so in the next drawn frame it lies that frame's travel and 0.3 m behind the hook ("The loose rope's physics"), and the bar holds the rope to the hook and not the machine's frame rate. On this machine p1 runs at 25 to 28 frames a second, frames of 35 to 40 ms, where the end lies 3.20 m behind the hidden projectile in a frame of 35 ms while the bare hook the player sees is drawn on it, within 0.18 m (`r-20261220-235512-5`); a fixed 2.5 m held the machine's frame rate and not the mod, which finding M17-014 brought to the spec.
- **"As long as the item's rope"** is `ropeLength` within 5% of the item's length (15 m or 30 m).
- **"Lying, its end is within 0.3 m of the missed hook's eye"** (`tiedTo`) is read as the rope one of `ropes` of `agh_loose_end` and its end within 0.7 m of the holder's position: the eye is not a position the contract names, and the hook is some 0.4 m across (`docs/assets.md`), so the 0.3 m bar plus the hook's size bounds it from the holder's centre.
- **"Never both there, nor both gone, for more than 0.1 s"** (`swapWatch`) counts in every frame the non-null `agh_looseRope` objects of the projectile and of every `agh_hook_holder`, and the posed rope's drawn points.
- **"No bar holds the rest"**: where the free part flies and lies, and whether it lies over a roof or through it (the game's rope does not collide with buildings, `research/04-engine-ropes.md`, section 3), is not read; the user sees it in G7.

## A hook that flies on past its rope

ROPE-11: "A hook flies the whole of its throw or shot, whatever its rope's length, and comes down where its flight takes it, its loose rope with it; how far it catches is the server's landing decision (PR-04, outOfReach), not its flight." US-017 criterion 2: "it lies where it comes down with all its rope, nothing of it left where I fired from." `US-017-2-4` fires each gun hook north over open ground at about 45°, where nothing lies, and reads:

- **"Flies on"**: the drawn hook goes further from where it left than its rope's length and the range tolerance, 1.5 m, and its first touch (its `HitPart`, `Deflected` or `Deleted`) lies further than the rope's length from there. At the launch speed, 31.3 m/s by default (GUN-06), and 45° the hook is in the air some 4.5 s and comes down about 100 m away, past either rope; the check waits up to 40 s for the touch and the decision.
- **"Lies where it comes down"**: the missed hook within 3 m across the ground of its touch. THR-03 lays it where it came to rest; a missed hook laid beside another is moved up to 1.5 m aside or 1.2 m further out (`docs/thrown-hook.md`), which the two hooks of the check, fired the same way, may need.
- **"With all its rope"**: `tiedTo` at the item's length.
- **"Nothing of it left where I fired from"**: no missed hook within the rope's length of where it was fired, and neither end of its loose rope within 5 m of there.

The hooks fired again after the pick-up go at the ground 8 m ahead, and the check waits for their decision, so no hook in flight lands in the next check.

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

## A catch from the gun

A catch from the gun hangs a rope held by nobody, the shooter included, and leaves the shooter as they were (GUN-02, section 1, "The grapple gun as a check times it"). The checks read the new anchor as the one that was not there before the shot (`catch`), its `agh_holder` objNull, and the shooter's climb state unchanged: OFF on the ground, on their rope when fired from one (`GUN-02-1`). To climb it, p1 walks to the rope by the game's movement and takes "Get on rope" from the scroll menu (`walkOn`, CTL-02), as a player does.

## The motor's pose and the weapon keys

GUN-07 gives the motor its own pose: `agh_rope_motor` on the wall and `agh_rope_swing_climb_gun` off it, never a hand climb's (`agh_rope_up_*`, `agh_rope_down_*`, `agh_rope_swing_climb*` but `_gun`). Section 1 times it: "in every frame after the first 0.5 s" of a climb by motor. The checks log `animationState` with the climb state in every frame (M05's state log) and read every state in effect from 0.5 s after CLIMBING_UP began to the climb's end (`climbPoses`): all are one of the motor's, none a hand climb's. With another weapon in hand the climb is a hand climb and its states are hand climb states (`US-003-4`).

`US-003-4` switches with the player's weapon keys (CLB-03, GUN-07: "on a rope the player's own keys for the primary weapon and the sidearm switch to that weapon, holding still and while climbing by hand or by motor"): the primary-weapon key while climbing by motor, the sidearm key while climbing by hand, and both while holding still. Each press is read as `agh_fnc_weaponKey` answering `true` and the weapon then in hand.

## Ground under the feet

CLB-16: a climber whose swing or climb puts solid ground under their feet goes onto their feet on it and is "off the rope, OFF, as at the rope's foot (CLB-07): free of it, with every move of a soldier on foot, and nothing of the mod holds them. The rope stays where it was, its anchor, length and bottom as before, free for anyone to get on (PR-02) or retrieve (RET-01)". The checks of US-080 read:

- **Off the rope**: `agh_climbState` OFF before the feet are 2 m under the ledge's top (`downTo` ends at the first frame OFF).
- **"I do not slide, jitter or hang half through the floor"** (`steady`): over 2 s from 1 s after, standing (`stance` STAND), on no rope, the feet within 0.1 m of the top (the 0.1 m of "Ground under the feet"), never more than 0.05 m under it in any frame, and moving less than 0.05 m from the first frame.
- **The rope stays where it was** (`ropeState`): within 2 s the server has `agh_holder` objNull, `agh_length` as before, `agh_bottomASL` within 0.1 m and the anchor within 0.01 m of where they were before p1 got on.
- **"Nothing holds me back as I walk away"**: p1 walks along the ledge by the game's movement, 1 m on the balcony and 1.5 m on the ledge within the time a walk at 1.4 m/s takes and some, OFF in every frame, the feet on the top.
- **"I or anyone else can get on it again"**: p1 takes "Get on rope" at the face's foot (`getOnFoot`), where CLB-16 says the climber who left it gets on again.

### The balcony beside the rope

US-080 criterion 1 is a swing that puts the feet down on a balcony's floor as the climber walks the wall toward it. On a taut rope the climber swings on a sphere about the rope's top (CLB-14), so the feet rise as they walk out to the side, and a balcony beside them is reached by a floor the sphere passes within the 0.1 m of ground under the feet. `US-080-1` puts the balcony's top 0.02 m under the feet of p1 at rest, its near side 0.8 m to p1's right: walking right, the feet rise over its floor and lie within 0.1 m of it from its near side to about 1.2 m out, and never meet its side, which a top above the feet would put in the keep-out's way. The walk is a force on the swing (CLB-11, "The push is one more force on the swing of CLB-14, not a movement of its own"), so walking onto the balcony is criterion 1's swing; a push off adds a force that sends the climber out from the face, past the end of a balcony 1 m deep, and is not staged.

## A surface over the head

CLB-14 and section 1, "A surface over the head or under the feet": "A climb up stops with the top of the climber's head, 0.8 m above the hip, 0.1 m below a surface over it". The hip is 1 m above the feet (`docs/climbing.md`), so the feet stop 1.9 m under the underside. `US-080-4` and `acceptance/m02/US-072-5` hold climb up well past the time the climb takes and read the highest the feet went: no higher than that within 0.1 m, and no lower than it by more than 0.15 m, so the climb stopped there; p1 is on the rope in every frame.

## US-077 and US-079 and the checks they leave

US-077 is deprecated (the user's design of 2026-12-20): a shot ties nobody. US-079 is deprecated for US-080 (the user's decision of 2026-12-20, CLB-16): a climber on solid ground is off the rope, and no state of the mod holds a player tied on foot. Their checks are gone from the suite, and what of them the contract still promises is held where it now stands:

- `US-077-8-1`, a new rope fired from a rope, is `GUN-02-1`. A new rope fired from a ledge is a shot from the ground by a climber OFF, which `US-003-1` holds; `GUN-02-2`, fired while standing tied, has no promise left.
- `US-079-1`, `US-079-5-2` (standing on a ledge climbed down onto, getting on again) are `US-080-2-3`, OFF on the ledge, and `US-080-2` slid down onto it.
- `US-079-3` (switch, shoot and reload while standing tied) has no promise left: a climber on a ledge is a soldier on foot. The weapon keys on the rope are `US-003-4`.
- `US-079-4`, `US-079-4-2`, `US-079-5-1` and `CLB-16` (held back on the ledge, caught when stepping off, put back on the rope at the edge, freed by a vehicle or unconsciousness) have no promise left: nothing of the mod holds a player who is not on a rope. "Nothing holds me back" is read in `US-080-1` and `US-080-2-3`.

The readings of M17-008 (the loose end within 0.5 m of where the hook left) and M17-009 (no point of the lying rope under the surface) held the mod's own drawn rope; the contract keeps neither bar for the game's rope, and the checks read neither.

## The earlier checks M17 brought in step

- **M01's throw** (`tests/_lib/acceptance_m01.sqf`, `arm`): the aim is set in the first frame after the round leaves and not in the check's own fired handler, because the mod's fired handler runs after it and sets the throw speed again. Every M01 check that throws uses it.
- **`agh_fnc_ropePose` with a hip**: M17's exit criteria name its one-argument form. `acceptance/m01/ROPE-01`, `US-001-2`, `US-001-5`, `acceptance/m02/MP-06`, `US-066-1`, `US-067-1` and M03's `seenAlike` call `[anchor] call agh_fnc_ropePose`.
- **`acceptance/m02/US-072-5`** reads US-072 criterion 5 as it stands: sliding down onto a ledge the rope runs through, p1 goes onto its feet on it, OFF, above the cube and within 0.1 m of the rope's line across the ground, not pushed out of it sideways; climbing up under it from the face's foot, p1 stops with its head 0.1 m under it, on the rope (above, "A surface over the head"). A sill too shallow to stand on, which criterion 5 says a climber passes, has no check (below, US-080 criterion 5).
- **`acceptance/m02/US-066-1`** reads the walk at `agh_speedSide`, the setting, so the faster walk of CLB-11, 1.2 m/s, needs no change: the speed on average to 80 % of the way, the hold at 30° within 3° once p1 is at rest with the key held, which a walk that swings past 30° and back before it holds comes to, and the 1 s bound of the speed. The speed is slowed by load with the load slowdown multiplier, and the swing back after the release is read by the feet's brake on the face (above): past the top by no more than 0.25 m, back over at most once, at rest within 10 s, where it read a swing past the top and rest within 15 s. `acceptance/m02/CLB-04` bounds a loaded walk by `agh_speedSide` times the floor, with the multiplier set to 2 (above).
- **The load slowdown multiplier** (M17-017): `acceptance/m00/CLB-02` and `acceptance/m02/US-006-1` time hand climbs by (1 − `agh_loadSlowdown` × load), within the floor and 1.
- **The thrown hook's launch speed** (M17-019): THR-01 gives a thrown hook one setting, `agh_throwSpeed`, 14 m/s by default, at every elevation. `acceptance/m01/THR-01-a-throwable-with-the-launch-speed` reads the default, throws at 14, 20 and 7 m/s, and turns a default throw to 45 degrees, which comes down within 5 % of the range with no air friction and 18 m to 23 m from the hand, "about 20 m" (US-042 criterion 6). M01's `arm` aims at the launch speed, and M01's cleanup sets `agh_throwSpeed` back to 14. `US-076-1-6` throws at the ground `agh_throwSpeed`² / g away, the flat range at 45 degrees (US-076 criterion 6, "as far as its launch speed carries it").
- **`acceptance/m02/US-071`** hangs p1 with 6.85 m of rope above its hip, its feet about 0.25 m above the ledge's top. With 6.6 m the feet hung 0.49 m to 0.51 m above it, at the 0.5 m bound of the reach to step off (section 1): the check failed in three of four runs, once with climb over offered and no refusal after the press, once with it never offered (`r-20261219-023908-76`, `r-20261219-050830-8`, `r-20261219-051510-9`). The lip now lies well inside the reach and well outside the 0.1 m of ground under the feet (CLB-16), and the check keeps p1's state before and after the press as evidence.
- **`acceptance/m01/US-025-3`**: a touch is on a top when the level surface a ray down finds lies from 0.2 m under the touch to 0.05 m above it, since the game gives a touch on the fire geometry, up to some 0.2 m off the geometry LOD (the same allowance the face test makes). With 0.05 m either way, a touch on a container's top 0.07 m behind the lip and 0.1 m above the top the ray found was read as an underside, and the mod's catch counted against it (`r-20261219-020207-75`). With the allowance it passed (`r-20261219-051825-12`).
- **`acceptance/m05/ITM-03`** holds the gun hooks' models and pictures as it holds every item's.
- **M04's line**: the gun's line is removed whole (`plan/milestones/m17.md`, `docs/grapple-gun.md`), so the M04 checks of the line, its reel, its rider and its gun state are not in the suite, and M17's checks hold US-003, US-017, US-028 and the gun's requirements. `acceptance/m04/US-013-2` reads the hook's `audibleFire` from `agh_ammo_hook`, the gun's projectile (`docs/grapple-gun.md`). M04's library stays, as M17's checks use its frame wait and its pace of a climb.

## What goes to G7

The looks the user checks (`plan/milestones/m17.md`, G7): whether a throw and a shot look thrown, the bare hook in flight, on the lip and on the ground, the dry click of an empty gun, the hint, the climb with the gun in hand and the motor's pose, the rifle drawn with the player's own key, the walk along the wall, quick and loose, the loose rope's lie (over a roof or through it, which no bar holds), a balcony swung and climbed onto without slide, jitter or sinking, and a hook thrown and fired at nothing flying on.

## The second player and the late joiner

What needs a second player or a late joiner (DEF-07; `plan/milestones/m17.md`, "What only more machines show") is held by four checks that name `dedicated-two-cba` or `dedicated-late-cba` alone: none of their promises concerns ACE (`spec/07-tech-stack.md`, section 6.7, "A check names the setups it runs in").

- **`US-076-4`** (`dedicated-two-cba`): p2 watches, in every frame it draws (`looseWatch`, a `Draw3D` handler, as `flight` reads p1's own), a thrown hook and a gun's hook fly and miss. ROPE-11's bar holds on every machine: "in flight the bare hook each machine draws is within 0.3 m of where that machine draws the rope to start, in every frame it draws the rope" (`spec/04-functional-requirements.md`, section 1). On p2 the hook in flight is the `agh_hook_flying` p2 draws, of the model `hook_bare_fly`, read at its eye (`bareHooks`, `bareEye`; `spec/07-tech-stack.md`, section 6.1), and the rope is any rope of an `agh_loose_end` p2 has, read where p2 draws it to start (`ropeStart`). A frame is in flight when the bare hook p2 draws moved more than 0.01 m since the frame before: p2 goes on drawing the bare hook where it came down for a second or two before the missed hook takes its place. A bare hook p2 has but hides (`isObjectHidden`) is not one it draws: every machine but the thrower's shows the hook from the first frame it draws the rope there and hides it until then (`docs/thrown-hook.md`, "The loose rope"), so in its first frame or two a gun's hook p2 hides lies tens of metres from the only rope there, the one of the hook that missed before it (`r-20261224-170916-1`, 46.7 m); `looseRead` keeps those frames as `hidden`. "Made once": no end object has more than one rope, and at most one rope is drawn to start within 1 m of the bare hook. Lying, every machine has the missed hook within 0.3 m of the server's place, laid, holding the item, `tiedTo` at the item's length, and one rope of an `agh_loose_end` within 1 m of it (`expectLying`). The flights are held after both lies, so that a flight that fails leaves the lies read.
- **`US-030-2-US-076-4`** (`dedicated-late-cba`): the same lies held on p2 after it joins, for a thrown hook and a gun's hook that missed before it joined, with the server's rope count (US-030 criterion 2, PLAT-08).
- **`US-078-1`** (`dedicated-two-cba`): the gun's rope climbed by its shooter by motor and then by p2 by hand, p2 refused `taken` while p1 holds it, both drawing it within 1 m of the server's rope with the holder the server has (M03's `seenAlike`), and p2 retrieving it. RET-01 gives the gun hook "or, if it does not fit in their inventory, it lies at their feet as a missed hook does": the check reads the game's `canAdd` for the hook on p2 before the retrieve, and holds the inventory when it fits and a holder of the game's or the mod's on the ground within 2 m of p2 when it does not. p2's soldier of the generated mission has no room for it: it lies at p2's feet in a `GroundWeaponHolder` (`r-20261222-223923-11`), which the check's cleanup deletes.
- **`US-080-3`** (`dedicated-two-cba`): M17's ledge, p1 off the rope on it, then p2 gets on at the face's foot from the menu and climbs; p1 on the ledge and p2 draw the rope within 1 m of the server's and read p2 as its holder (US-080 criterion 3, CLB-16, MP-01).

**Putting the second player.** On this machine the three game windows share one display and the one that holds the focus takes the mouse: p2's window held it, and p2's unit turned by itself, 7.9° to 173° within seconds, while no check ran. `skd_fnc_place` waits until the server sees the unit at the place and the facing given, and failed twice on p2 with the facing the mouse had turned it to (`r-20261222-223208-4`, `r-20261222-223513-7`). The checks of this section put p2 with `putAt`, which sets the place and the facing on p2's machine and waits for the place alone; no promise of theirs is about p2's facing.

**PLAT-09 and US-029 for the gun's rope** are held by the placed rope: `acceptance/m04/US-029-1` and `acceptance/m03/PLAT-09` in `dedicated-two-*`. GUN-03: "The gun's rope is a rope in every way these requirements give a rope", and a holder who leaves is the rope's holder, whatever put the rope up.

## What goes to G7 with a second player

How another player sees a hook fly with its rope, a climber step off onto a balcony, and a climb by motor, and M06's G7 by hand with a second player (`plan/milestones/m06.md`): looks, which the user does from a second player's seat.

## What the checks do not hold and why

- **US-080 criterion 2, crouched under a low overhang, and swung in through an opening**: a top with room for a crouch and not for standing lies under an overhang the rope would run through, which stops a climb down onto it from above (CLB-14) and which a climber reaches only by a swing in under it; the swing in through an opening is US-070's scene, a deferred check (DEF-08). Both are G7's.
- **US-080 criterion 4, climbing down onto a surface with no room above it to stand**: the ceiling above such a surface is itself a top the climber stands on coming down from above (CLB-16) unless it is no ground, such as a slope or a rail, and the contract does not size one to build; it is G7's.
- **US-080 criterion 5 and US-072 criterion 5, a sill with no room for a crouch**: M00's face has no sill a cube can make without being a ledge itself, and the contract sizes none to build; it is G7's.
- **US-080 criterion 6, climb over from beside the ledge**, is CLB-15's, held by `acceptance/m02/US-071`; **criterion 7, every rope**: the placed rope stands for every rope, as CLB-16 says it holds on every rope whatever put it up; US-078 holds the gun's rope climbed.
- **PERF-02**, a cost per frame, is not read by these checks: a frame time on this machine with Shakedown attached says nothing a player's machine would show, and the backend measures it (`docs/milestones/m17.md`).
- **THR-03's Take only for a hook that fits** (US-016 criterion 3) and **THR-01's rise of about 10 m straight up**, which M17-017 and M17-019 name, are neither M17's stories nor its requirements: US-016 and THR-03 are M10's and THR-01 M01's (`acceptance/m01/THR-01` reads the launch speed and the carry at 45 degrees), and a throw straight up needs the player to aim up, which a check cannot do (`m01-suite.md`, "Aiming").
- **GUN-02 fired from a vehicle** is not staged: the checks fire from a rope and from the ground; a seat that lets a passenger fire a handgun was not built.
