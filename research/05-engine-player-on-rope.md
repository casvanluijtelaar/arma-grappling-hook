---
type: Research
title: "Engine: the player on a rope"
description: "How Arma 3 can hold and move a player on a rope, which vanilla animations fit, how weapons are put away and a sidearm used, how stamina, damage, unconsciousness and death are read, and how a fall after letting go deals damage."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:51:00+01:00 }
sources:
  - { id: attachto, resource: "https://web.archive.org/web/20250419211229/https://community.bistudio.com/wiki/attachTo (oldid 364428)", read: 2026-10-30 }
  - { id: detach, resource: "https://web.archive.org/web/20250121023112/https://community.bistudio.com/wiki/detach (oldid 369227)", read: 2026-10-30 }
  - { id: svt, resource: "https://web.archive.org/web/20250429071713/https://community.bistudio.com/wiki/setVelocityTransformation (oldid 351316)", read: 2026-10-30 }
  - { id: setposasl, resource: "https://web.archive.org/web/20250313021015/https://community.bistudio.com/wiki/setPosASL (oldid 338286)", read: 2026-10-30 }
  - { id: disablecoll, resource: "https://web.archive.org/web/20250330010812/https://community.bistudio.com/wiki/disableCollisionWith (oldid 370442)", read: 2026-10-30 }
  - { id: switchmove, resource: "https://web.archive.org/web/20250326050412/https://community.bistudio.com/wiki/switchMove (oldid 364117)", read: 2026-10-30 }
  - { id: playmove, resource: "https://web.archive.org/web/20250525033859/https://community.bistudio.com/wiki/playMove (oldid 369266)", read: 2026-10-30 }
  - { id: playmovenow, resource: "https://web.archive.org/web/20250317053830/https://community.bistudio.com/wiki/playMoveNow (oldid 369287)", read: 2026-10-30 }
  - { id: animstate, resource: "https://web.archive.org/web/20250211052230/https://community.bistudio.com/wiki/animationState (oldid 352841)", read: 2026-10-30 }
  - { id: moves, resource: "https://web.archive.org/web/20250321032853/https://community.bistudio.com/wiki/Arma_3:_Moves (oldid 330462)", read: 2026-10-30 }
  - { id: cfgmoves, resource: "https://web.archive.org/web/20250513002306/https://community.bistudio.com/wiki/CfgMoves_Config_Reference (oldid 373260)", read: 2026-10-30 }
  - { id: anims, resource: "https://web.archive.org/web/20241119223417/https://community.bistudio.com/wiki/Arma_3:_Animations (oldid 363836)", read: 2026-10-30 }
  - { id: actions, resource: "https://web.archive.org/web/20250121081828/https://community.bistudio.com/wiki/Arma_3:_Actions (oldid 369863)", read: 2026-10-30 }
  - { id: action, resource: "https://web.archive.org/web/20250524055710/https://community.bistudio.com/wiki/action (oldid 353773)", read: 2026-10-30 }
  - { id: selectweapon, resource: "https://web.archive.org/web/20250308004212/https://community.bistudio.com/wiki/selectWeapon (oldid 370151)", read: 2026-10-30 }
  - { id: allowdamage, resource: "https://web.archive.org/web/20250420065219/https://community.bistudio.com/wiki/allowDamage (oldid 364134)", read: 2026-10-30 }
  - { id: eh, resource: "https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)", read: 2026-10-30 }
  - { id: dmg, resource: "https://web.archive.org/web/20250119065535/https://community.bistudio.com/wiki/Arma_3:_Damage_Description (oldid 363298)", read: 2026-10-30 }
  - { id: lifestate, resource: "https://web.archive.org/web/20241206085045/https://community.bistudio.com/wiki/lifeState (oldid 329358)", read: 2026-10-30 }
  - { id: setunconscious, resource: "https://web.archive.org/web/20250320010837/https://community.bistudio.com/wiki/setUnconscious (oldid 310114)", read: 2026-10-30 }
  - { id: freefallinfo, resource: "https://web.archive.org/web/20250316120852/https://community.bistudio.com/wiki/getUnitFreefallInfo (oldid 364983)", read: 2026-10-30 }
  - { id: freefallheight, resource: "https://web.archive.org/web/20250121130648/https://community.bistudio.com/wiki/setUnitFreefallHeight (oldid 364759)", read: 2026-10-30 }
  - { id: stamina, resource: "https://web.archive.org/web/20250228134900/https://community.bistudio.com/wiki/Arma_3:_Stamina (oldid 364263)", read: 2026-10-30 }
  - { id: movesfatigue, resource: "https://web.archive.org/web/20221003044337/https://community.bistudio.com/wiki/CfgMovesFatigue (oldid 255803)", read: 2026-10-30 }
  - { id: getstamina, resource: "https://web.archive.org/web/20250206221208/https://community.bistudio.com/wiki/getStamina (oldid 363462)", read: 2026-10-30 }
  - { id: setstamina, resource: "https://web.archive.org/web/20250420190521/https://community.bistudio.com/wiki/setStamina (oldid 369292)", read: 2026-10-30 }
  - { id: enablestamina, resource: "https://web.archive.org/web/20221019001746/https://community.bistudio.com/wiki/enableStamina (oldid 321174)", read: 2026-10-30 }
  - { id: isstaminaenabled, resource: "https://web.archive.org/web/20250420202134/https://community.bistudio.com/wiki/isStaminaEnabled (oldid 321931)", read: 2026-10-30 }
  - { id: getfatigue, resource: "https://web.archive.org/web/20210308045951/https://community.bistudio.com/wiki/getFatigue (oldid 246742)", read: 2026-10-30 }
  - { id: setfatigue, resource: "https://web.archive.org/web/20250420202421/https://community.bistudio.com/wiki/setFatigue (oldid 310086)", read: 2026-10-30 }
  - { id: enablefatigue, resource: "https://web.archive.org/web/20250114235937/https://community.bistudio.com/wiki/enableFatigue (oldid 341014)", read: 2026-10-30 }
  - { id: load, resource: "https://web.archive.org/web/20210224185138/https://community.bistudio.com/wiki/load (oldid 247307)", read: 2026-10-30 }
  - { id: getmass, resource: "https://web.archive.org/web/20210227231431/https://community.bistudio.com/wiki/getMass (oldid 246843)", read: 2026-10-30 }
  - { id: animspeed, resource: "https://web.archive.org/web/20250316004845/https://community.bistudio.com/wiki/setAnimSpeedCoef (oldid 353131)", read: 2026-10-30 }
  - { id: ace-moves, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/CfgMoves.hpp", read: 2026-10-30 }
  - { id: ace-localpfh, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeLocalPFH.sqf", read: 2026-10-30 }
  - { id: ace-serverpfh, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeServerPFH.sqf", read: 2026-10-30 }
  - { id: ace-putaway, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/weaponselect/functions/fnc_putWeaponAway.sqf", read: 2026-10-30 }
  - { id: ace-isawake, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/common/functions/fnc_isAwake.sqf", read: 2026-10-30 }
  - { id: ace-af-player, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/advanced_fatigue/functions/fnc_handlePlayerChanged.sqf", read: 2026-10-30 }
  - { id: ace-af-duty, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/advanced_fatigue/functions/fnc_getAnimDuty.sqf", read: 2026-10-30 }
  - { id: ace-af-factor, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/advanced_fatigue/functions/fnc_addDutyFactor.sqf", read: 2026-10-30 }
  - { id: r04, resource: "research/04-engine-ropes.md", read: 2026-10-30 }
  - { id: t-stam, resource: "research/tests/stamina-on-rope/README.md (run 2026-10-31, singleplayer, vanilla and ACE)", read: 2026-10-31 }
  - { id: t-wpn, resource: "research/tests/weapons-on-rope/README.md (run 2026-10-31, singleplayer, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-leave, resource: "research/tests/player-leaves-rope/README.md (run 2026-10-31, singleplayer, no mods; manual run 2026-11-01, singleplayer, with and without ACE, observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-hold, resource: "research/tests/player-hold-methods/README.md (run 2026-10-31, singleplayer and dedicated; manual run 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
---

# Engine: the player on a rope

Wiki pages are read from their latest Wayback Machine snapshots, cited with the page's revision id, because the live wiki answered scripted fetches with HTTP 403 on 2026-10-30. Locality is written as the wiki gives it: arguments global or local, effect global or local. ACE3 is read at tag v3.21.2 to learn how its fast-rope holds a unit; nothing is copied.

## 1. Holding a player on a rope

The rope commands do not hold or move a unit (see `research/04-engine-ropes.md`[^r04]). Three engine commands can:

**`attachTo`** (Arma 2 1.00; arguments global, effect global). Attaches an object to another, at an offset or a memory point; direction commands on the attached object then work in the parent's model space[^attachto]. `detach` (arguments global, effect global) releases it and "only has to be executed on one client"[^detach]. Since 2.18 the `Attached` and `Detached` event handlers fire on these changes[^eh]. ACE3's fast-rope attaches the unit to a hanging helper at an offset of `[0, 0, -1.45]`, after `disableCollisionWith` between unit and helper, and moves the helper, not the unit[^ace-localpfh][^ace-serverpfh]. Community notes on `attachTo`, all `(unconfirmed)`: a unit playing an animation while attached to a static object animates with lag, presumably at the static object's update rate; attaching objects with PhysX to something they intersect can give the parent wild collision behaviour; attaching to small objects and helpers can freeze the attached object, and in multiplayer hide it[^attachto].

**`setVelocityTransformation`** (Arma 2 OA 1.50; arguments local, effect global). Sets position, velocity, direction and up vector by interpolating between a "from" and a "to" set; it is meant to run every frame with a changing interval. The velocity "helps the engine to figure out what the next position of the moving object should be on other clients"[^svt]. The wiki's own Example 2 climbs an agent up an "imaginary stairway" in the ladder state `ladderCivilUpLoop`, raising the target 0.75 m each time the animation loop finishes (`AnimDone`) and calling `setVelocityTransformation` each frame[^svt]. A community note says it cannot be applied to a dead body in ragdoll[^svt] `(unconfirmed)`.

**`setPosASL` each frame** (OFP Elite 1.00; arguments global, effect global)[^setposasl]. The wiki gives no per-frame guidance. Gravity acts between frames, and other clients get no velocity to predict with `(inference)`.

What each does to collision, damage, fall damage and the camera:

| | `attachTo` a moved helper | `setVelocityTransformation` | `setPosASL` per frame |
|---|---|---|---|
| Must run on | any machine (global args) | the unit's owner (local args) | any machine (global args) |
| Collision with walls | no clipping seen, by the climber or a watcher[^t-hold] | "no jumping or clipping" for the climber; no clipping reported by the watcher[^t-hold] | "feels the same as the other two" to the climber[^t-hold] |
| Takes weapon damage | yes: four 6.5 mm hits from another player on a dedicated server fired `HandleDamage` on the climber and killed them[^t-hold] | `(unconfirmed)`: not shot at | `(unconfirmed)`: not shot at |
| Fall damage while held | none: held 10 s at 10 m with no damage[^t-hold] | none: as attach; the engine reports the unit as falling (`getUnitFreefallInfo` `[true,false,100]`)[^t-hold] | none: as svt[^t-hold] |
| Smooth for the climber | "no jerking, no clipping"[^t-hold] | "still smooth, maybe a little stutter between climbing animation loops"[^t-hold] | "feels the same as the other two"[^t-hold] |
| Smooth for a watcher 15 m away (dedicated) | "looks smooth, no clipping"[^t-hold] | "same, smooth"[^t-hold] | "jittery and glitchy"[^t-hold] |

Test `player-hold-methods` held a player 10 m up a cargo tower with each method in singleplayer and on a dedicated server: all three kept the height within 0.04 m and did no damage[^t-hold]. In its manual run the user climbed with each method at 0.5 m/s in singleplayer and found all three smooth from the climber's seat; on a dedicated server a second player watching from 15 m saw `attachTo` and `setVelocityTransformation` move smoothly and `setPosASL` move "jittery and glitchy"[^t-hold]. That fits the wiki's point that the velocity argument lets other clients predict the motion, and `setPosASL` gives them none `(inference)`. Being shot was tried only with `attachTo`; "the getting hit looks realistic" and "hurt but alive looked good" to the user[^t-hold].

Speeds: the user climbed up at 0.3 m/s, down at 0.5 m/s, slid at 3 m/s and rode a motor at 1.0 m/s, found each "feels right", and asked for each to be a setting a server admin can change[^t-hold].

Camera: a community note on `switchMove` says that using it on the player outside a UI context (for example in `EachFrame` or a scheduled script) glitches the camera for one frame; `Draw3D` and `KeyDown` are UI contexts and are not affected[^switchmove] `(unconfirmed)`.

`disableCollisionWith` (0.50; arguments local, effect global) stops collision between two objects, not between PhysX objects, and must run where they are local[^disablecoll].

**Recommendation** `(inference)`: hold the climber with `setVelocityTransformation` on the climber's own machine, every frame, moving toward a target point on the rope's line; the velocity argument gives other clients smooth motion and the wiki's ladder example is this exact use. In the game it held the height without sinking and looked smooth to the climber and to a watcher[^t-hold]. `attachTo` a helper (ACE3's way) looked as smooth and is the alternative. `setPosASL` per frame is ruled out by how it looked to the watcher[^t-hold]. Under MP-04 the server decides who is on the rope and the target height range; the client only moves its own unit within it (see `research/06-engine-multiplayer.md`).

## 2. Vanilla animations for climbing, hanging and sliding

Animation names below are read on the wiki's `Arma 3: Moves` list of all human states[^moves].

- **Ladder states:** `LadderCivilOn_Bottom`, `LadderCivilOn_Top`, `LadderCivilUpLoop`, `LadderCivilDownLoop`, `LadderCivilStatic`, `LadderCivilTopOff`, `LadderCivilDownOff`; and with a rifle: `LadderRifleOn`, `LadderRifleUpLoop`, `LadderRifleDownLoop`, `LadderRifleStatic`, `LadderRifleTopOff`, `LadderRifleDownOff`. Actions classes `LadderCivilActions` and `LadderRifleActions`[^moves]. The config reference shows ladder action entries `default = "LadderRifleStatic"`, `down = "LadderRifleDownLoop"`, and state keys `ladderOff`, `ladderOffBottom`, `ladderOffTop` naming what plays on letting go[^cfgmoves].
- **Fast-rope:** no vanilla fast-rope state is in the list[^moves]. ACE3 ships its own state `ACE_FastRoping` with its own `.rtm`, inheriting the `Crew` state, `disableWeapons = 1`, `canReload = 0`, and an interpolation to `Unconscious`[^ace-moves].
- **Falling:** `AfalPercMstpSnonWnonDnon`, and `..._falling` transitions such as `AmovPercMstpSrasWpstDnon_falling`[^moves].
- **Step over / vault:** `AovrPercMrunSrasWrflDf`, `AovrPercMstpSrasWpstDf` and siblings[^moves].
- **Pistol standing:** `AmovPercMstpSrasWpstDnon`[^moves].

Fit `(inference)`:

- Climb up: `LadderCivilUpLoop` / `LadderRifleUpLoop`. Climb down: `...DownLoop`. Hold: `...Static`. These are the closest vanilla states, but a ladder grip is two hands on rungs, not a rope. The user looked at all 13 ladder states played 10 m up a wall: "none of the poses looked very useful, I think we'll have to make custom animations"; climbing in `LadderCivilUpLoop` is "very much a climbing ladder animation, and not a climbing rope"[^t-hold]. They serve for tests only, and the mod needs the custom states of section 3 `(inference)`.
- Slide fast: no vanilla state. Sliding in `LadderCivilStatic` is "very much for ladders"; the user expects a custom animation[^t-hold].
- One-handed sidearm: no vanilla state in the list combines a ladder or rope grip with a pistol (no `Ladder...Pst` state exists)[^moves]. All six ladder states have `disableWeapons` 1, `enableOptics` 0 and `showHandGun` 0; the standing pistol state has `disableWeapons` 0, `enableOptics` 2 and `showHandGun` 1[^t-wpn]. Held 3 m up by `attachTo`[^t-wpn]:
  - In the standing pistol state `AmovPercMstpSrasWpstDnon` with the P07, and in the standing rifle state with the MX, the user could aim up and down but not turn, and could not aim at all down the sights; firing worked, reloading did not. It "looks like standing still aimed. Gun doesn't move, but crosshairs do". A scripted shot also fired in the unattended run.
  - In `LadderCivilStatic` with the P07 selected, no pistol shows, aiming does not work and firing does nothing, while `currentWeapon` still reports the P07; a grenade could be thrown.
  - Whether the lack of turning comes from `attachTo`, which puts the unit's direction in the helper's model space[^attachto], or from the state, is not shown `(inference)`.
- Action menu: while held in any ladder state or in the standing pistol or rifle state, the scroll menu was not available to the user[^t-hold][^t-wpn]. Both tests held by `attachTo`; whether the hold or the state takes the menu away is not shown.

How to start a state: `switchMove` (arguments local, effect global, JIP-safe when run where the unit is local) applies it at once, with no transition, and resets aiming and gesture state; the 2.18 syntax `unit switchMove [move, time, blend, resetAim]` also runs `playMoveNow`, which the page recommends after `switchMove`[^switchmove]. `playMove` queues a smooth transition; `playMoveNow` replaces the queue; both need a configured link between the states[^playmove][^playmovenow]. `animationState` returns the current state in lower case, is accurate on a dedicated server, and on a client only for a unit in sight[^animstate].

## 3. A custom animation

The wiki's quick start: make the animation in Blender with the ArmaRig plug-in, export to `.rtm` with Armatoolbox, and declare it in an addon `config.cpp` under `CfgMovesMaleSdr` (`skeletonName = "OFP2_ManSkeleton"`, `gestures = "CfgGesturesMale"`) with a state class inheriting a standard one and `file` pointing at the `.rtm`[^anims]. State keys that matter here[^cfgmoves]:

- `disableWeapons`, `disableWeaponsLong`: forbid firing.
- `showHandGun`: shows the pistol.
- `enableOptics`: allows looking down sights.
- `canPullTrigger`: firing allowed but no trigger-finger animation.
- `connectTo[]`, `interpolateTo[]`: the transitions to and from the state.
- `stamina`: per-state stamina drain or regeneration (section 6)[^stamina].

The custom states would be: rope climb up, climb down, slide, hold, hold with pistol (upper body aiming, legs on the rope), and climb over. The license that applies to vanilla animation data and to making new `.rtm` files against the vanilla skeleton is topic 12's (`research/12-rules-and-licenses.md`).

## 4. Putting the primary weapon away and bringing it back

- `unit action ["SwitchWeapon", unit, unit, index]` switches to the weapon/muzzle/mode at `index` in the unit's mode list[^actions]. `action`'s arguments are usually local; it has a global effect[^action]. ACE3 puts every weapon away with index 299, an index past the end of the list[^ace-putaway]; on a held unit it empties the hands (`currentWeapon` empty, unarmed state) and both weapons stay carried[^t-wpn].
- `unit selectWeapon muzzle` (arguments local, effect global) selects a weapon by muzzle name; for weapons with several muzzles the muzzle name is needed; a 2.08 syntax takes `[weapon, muzzle, firemode]`[^selectweapon].
- `"HandGunOn"` readies the pistol and `"HandGunOff"` holsters it and returns to the rifle; the wiki says both "may not work if the unit does not have a primary rifle"[^actions].
- ACE3, at the end of a fast-rope, records `currentWeapon`, puts the weapon away, and after 2 s selects it again if the unit is awake and has not chosen another weapon[^ace-localpfh].

For CLB-09 `(inference)`: on grabbing the rope, remember `currentWeapon`; if the player has a handgun, `selectWeapon (handgunWeapon unit)` (the rifle goes on the back as in a normal sidearm switch); if not, put weapons away with `SwitchWeapon` index 299. On leaving the rope, `selectWeapon` the remembered weapon. Each step did what it says on a held unit: the handgun became the current weapon and stayed so in `LadderCivilStatic`, index 299 emptied the hands, and after `detach` the rifle came back with `selectWeapon`[^t-wpn].

## 5. Climbing over the top

The wiki has no scripted "climb onto a ledge" state. Candidates read on the moves list[^moves] `(inference)`:

- `LadderCivilTopOff` / `LadderRifleTopOff`: the step off at the top of a ladder. Its motion is close to climbing over an edge, but played off a ladder it was among the 13 states the user found not useful[^t-hold].
- A scripted move: `setVelocityTransformation` along a short path from the hang point to a point on the roof, with a hold or step-over state playing, then `switchMove` to a standing state.
- A custom climb-over state (section 3).

The check for room above the edge (CLB-08) is topic 7's (`research/07-engine-edge-detection.md`).

## 6. Stamina and fatigue

Commands (all Arma 3):

| Command | Version | Locality | Notes |
|---|---|---|---|
| `getStamina unit` | 1.54 | none shown | Current stamina, "~ seconds until depletion"[^getstamina]. |
| `unit setStamina n` | 1.54 | arguments local, effect local | Sets stamina in seconds[^setstamina]. A note says it cannot exceed the pool left after load[^setstamina] `(unconfirmed)`. |
| `unit enableStamina bool` | 1.54 | arguments local, effect global | Turns the stamina system on or off for the unit[^enablestamina]. |
| `isStaminaEnabled unit` | 1.54 | arguments global | [^isstaminaenabled] |
| `getFatigue unit` | 0.50 | arguments global | Legacy fatigue 0–1[^getfatigue]. |
| `unit setFatigue n` | 0.50 | arguments global, effect local | 0 rested, 1 exhausted[^setfatigue]. |
| `unit enableFatigue bool` | 0.50 | arguments local, effect global | A note says it resets on respawn[^enablefatigue] `(unconfirmed)`. |
| `load unit` | 0.50 | none shown | Inventory mass as a fraction: `loadAbs / maxSoldierLoad`[^load]. |
| `getMass object` | 1.12 | none shown | Mass of a PhysX object; a note says it returns 0 for infantry[^getmass] `(unconfirmed)`. |
| `unit setAnimSpeedCoef n` | 1.54 | arguments global, effect local | Animation speed multiplier; does not affect upper-body animations[^animspeed]. |

The vanilla model, from `Arma 3: Stamina`[^stamina] and `CfgMovesFatigue`[^movesfatigue]:

- A full pool is 60 s of sprinting (`staminaDuration = 60`). Load reserves the same fraction of the pool as it fills of `maxSoldierLoad` (1000 mass units), so a loaded soldier has less to spend. In the game, a `B_Soldier_F` in its default loadout (`load` 0.472) tops out at 31.68 = 60 × (1 − 0.472)[^t-stam].
- After running out, sprint is blocked for `staminaCooldown = 10` s. The whole pool regenerates in `staminaRestoration = 30` s from empty, whatever its size.
- Every animation state has a `stamina` value: negative drains, positive regenerates, zero holds; its size multiplies the drain time (`staminaDuration`) or the regeneration time (`staminaRestoration`).
- The vanilla values are: sprint (`AmovPercMevaSrasWrflDf`) -1, run (`AmovPercMrunSrasWrflDf`) -0.1, walk and stand 1, and every ladder state 1[^t-stam]. On the ground, sprinting drains 1.00 per second and standing regains 1.09 per second[^t-stam].

How "drains as sprinting" and "recovers as standing still" are expressed `(inference)`:

- Give the rope climb states the same `stamina` value as the vanilla sprint state, and the rope hold state the same value as the vanilla standing state. The engine applies a state's value to a unit held by `attachTo`: a held unit in `LadderCivilUpLoop` (value 1) regained 1.09 per second, the same as standing[^t-stam]. A drain while held was not measured, since no vanilla ladder state has a negative value.
- If a custom state's drain is not applied to a held unit, the script does it: each second while climbing, `setStamina (getStamina unit - 1)`, the measured sprint rate on the ground.
- "A heavier load makes the climb slower": the climb speed is multiplied by a factor that falls with `load unit` (for example `1 - 0.5 * load`), and `setAnimSpeedCoef` keeps the animation in step. The factor is a proposed default, not an engine value.
- "Out of stamina cannot climb further": climb up is refused while `getStamina unit` is at or near 0; hold, climb down and let go stay allowed.
- GUN-07: on the grapple gun's line the script neither drains nor blocks, and the state used has `stamina = 0` or the stand value.

ACE advanced fatigue turns vanilla stamina off for the player with `enableStamina false` and keeps its own reserves (`ae1Reserve`, `ae2Reserve`) and a duty factor per animation, read from the animation name: `idl`, `mov` and `adj` states by stance, swimming and diving by their own factors, and 1 for any other state[^ace-af-player][^ace-af-duty]. Its `addDutyFactor` function is marked not public[^ace-af-factor]. So with ACE, `getStamina` does not track ACE's fatigue, and a custom rope state counts as duty 1 unless ACE's model is fed some other way. In the game, ACE left `getStamina` at 60 with `isStaminaEnabled` false; its `ae2Reserve` fell 16.1 per second while sprinting and rose about 6 per second both standing and held in a ladder state[^t-stam]. How to drive ACE fatigue from a climb is topic 9's (`research/09-cba-and-ace.md`).

## 7. Hit, unconscious or dead

- `lifeState unit` (arguments global) returns, in Arma 3, `"HEALTHY"`, `"DEAD"`, `"DEAD-RESPAWN"`, `"DEAD-SWITCHING"`, `"INCAPACITATED"`, `"INJURED"`; it turns `"INJURED"` at damage 0.1 or more[^lifestate]. `setUnconscious` (arguments local, effect global) puts a unit into `"INCAPACITATED"` and ragdoll[^setunconscious].
- Event handlers[^eh]: `HandleDamage` (arguments global) fires per damaged selection, only on the machine where the unit is local, keeps firing after death, persists through respawn, and its numeric return replaces the selection's damage. `Hit` (arguments local) fires on damage but not always on a killing hit, and not with `allowDamage false`. `Dammaged` (arguments global) fires on damage, possibly several times for one blast. `Killed` (arguments local) fires on death.
- `allowDamage` (arguments local, effect global) does not stop scripted damage and must be re-run when locality changes[^allowdamage].
- ACE3's "awake" test is `lifeState unit in ["HEALTHY", "INJURED"]`[^ace-isawake]; its fast-rope detaches a unit that is not awake[^ace-serverpfh].

For CLB-05 `(inference)`: on the climber's machine, check every frame (already running for the movement) `alive unit && lifeState unit in ["HEALTHY", "INJURED"]`; when false, release the unit so it falls. This covers vanilla incapacitation and ACE's unconscious state: a player made unconscious with `ace_medical_fnc_setUnconscious` read `lifeState` `"INCAPACITATED"`[^t-leave]; other ways ACE knocks a player out are topic 9's. A `Killed` handler covers death between frames. A held unit is not released when it goes down: an agent attached at 6 m and made unconscious stayed attached in `LadderCivilStatic` with `lifeState` `INCAPACITATED`, and one killed stayed attached in `DeadState`[^t-leave]. The release has to come from the script.

What the user saw of units held by `attachTo`[^t-leave][^t-hold]:

- Agents held 6 m up and made unconscious or killed fell and lay on the ground below while the game still reported them attached. Without ACE the body was not drawn, only the head, the rifle and a hand over a full-body shadow, "a bit glitchy"; with CBA and ACE loaded, the same commands left them lying prone with the whole body drawn. An agent with hurt legs stayed hanging.
- The player held 6 m up and made unconscious fell and saw themselves ragdoll, still logged attached. On waking 20 s later they "shoot back up to the place where I was hanging before, but not in an animation", stuck, unable to move or look around, until a console `detach` freed them. With ACE's `ace_medical_fnc_setUnconscious` for 20 s the player was likewise stuck in the air on waking, able to shoot but not move or look, and `lifeState` read `INCAPACITATED` both 3 s and 23 s after: ACE kept the player unconscious past the 20 s asked for.
- The player killed fell and the mission ended.
- On a dedicated server, a climber killed by another player's shots went "flailing, glitching, stretching whilst falling to the floor, then staying on the floor in a stretched-out state", while the game kept the climber attached at 15 m in `deadstate` until the hold ended.

So the ragdoll leaves the hold point while the attachment stays, which draws the body broken or stretched, and a unit that wakes while still attached returns to the helper and is stuck `(inference)`. The release on going down has to be immediate and seen by every machine, not left to the engine.

## 8. Fall damage after letting go

- The wiki's damage description covers projectiles and explosions, not falls[^dmg]; no page read gives a fall damage rule.
- `getUnitFreefallInfo` (2.10, arguments local) returns `[isFalling, isInFreefallPose, minFreefallHeight]`, reliable only on the local unit (community note, `(unconfirmed)`)[^freefallinfo]. A unit takes the HALO freefall pose above 100 m AGL by default; `setUnitFreefallHeight` (arguments local, effect global) changes that per unit[^freefallheight]. Ropes are at most 100 m[^r04], so a fall from a rope stays below the freefall pose by default `(inference)`.
- Letting go is `detach` for an attached unit, or stopping the per-frame `setVelocityTransformation`; the unit then falls under the engine's own physics and takes the engine's own fall damage `(inference)`. Keeping the climb velocity at release (zero when holding, downward when sliding) keeps the fall honest.
- Measured on agents without ACE[^t-leave]: no damage from 2 m; from 3 m, leg damage of about 0.1 per metre (0.10 at 3 m, 0.44 at 6 m, 0.65 at 8 m, 0.99 at 12 m) with overall damage under 0.05; death from 15 m, the next height tried. Releasing from `setVelocityTransformation` at 8 m gives the same as from `attachTo` (legs 0.63 against 0.65), and 3 m/s downward at release adds a little (legs 0.70). Each damaging fall fires `HandleDamage` once per hit point, with no source, and `Hit` once.

## What this means for the spec

- **CLB-01**: the climber is moved by script on their own machine, with `setVelocityTransformation` each frame (fallback: `attachTo` a moved helper, never `setPosASL`, which looked "jittery and glitchy" to a watcher); the server sets who is on the rope and the allowed range. The user's proposed defaults are 0.3 m/s up, 0.5 m/s down and 3 m/s sliding, each a server setting under CFG-01[^t-hold].
- **CLB-02**: letting go ends the hold and leaves the engine's fall and damage to act; no scripted damage. Falls up to 12 m hurt the legs, 15 m kills[^t-leave].
- **CLB-03**: no vanilla state does it. Ladder states show no pistol and do not fire; the standing pistol and rifle states fire while held but cannot turn, use the sights or reload[^t-wpn]. A custom state is needed, and turning while held may need the script to turn the climber `(inference)`.
- **CLB-04**: drain and regeneration follow the vanilla sprint and stand `stamina` values, through the custom states' config or a script; load slows the climb by a factor of `load`; climbing up stops at zero stamina. ACE's fatigue needs its own path (topic 9).
- **CLB-05**: release on `!alive` or `lifeState` not in `HEALTHY`/`INJURED`, at once; a unit left attached when it goes down looks broken or stretched and, on waking, is stuck at the hold point[^t-leave][^t-hold]. Hits that leave the player awake do nothing. With ACE, how long the player stays unconscious is ACE's, not the time a script asks for[^t-leave].
- **CLB-06**: the hold state and the climb over are custom states; the user found none of the 13 vanilla ladder states fit, `LadderCivilTopOff` included[^t-hold].
- **CTL-02**: the scroll menu was not available while held[^t-hold][^t-wpn], so climb over, offered in the interaction menu while the player is on the rope, needs the menu back in the custom states or another route `(inference)`.
- **CLB-07**: the climb's lower bound is the rope's bottom end; hold and let go stay available there.
- **CLB-08**: the room check is topic 7's; the refusal leaves the hold state running.
- **CLB-09**: on grab, switch to the handgun if one is carried, else put weapons away (`SwitchWeapon` 299); on leaving, select the remembered weapon.
- **GUN-02, GUN-07**: the motor moves the player by the same hold, at motor speed, with no stamina change and no load factor. The user found 1.0 m/s right, a server setting under CFG-01[^t-hold].
- **MP-01**: other players see a smooth climb with `setVelocityTransformation` or `attachTo`, not with `setPosASL`[^t-hold].
- **GEN-03**: custom animations are new `.rtm` files, and the manual runs make them necessary (climb, slide, hold, sidearm, climb over); whether building them against the vanilla skeleton has license terms is topic 12's.

## Open questions

- Does a unit held by `setVelocityTransformation` or `setPosASL` take weapon damage as one held by `attachTo` does? Only `attachTo` was shot at (test `player-hold-methods`). Camera glitches were not reported either way.
- Is the scroll menu taken away by being held (`attachTo`) or by the states played? Not shown by tests `player-hold-methods` and `weapons-on-rope`; a custom state, and a hold by `setVelocityTransformation`, are untried.
- Can a held player turn, aim down sights and reload with a pistol in a custom one-handed state, and does a hold by `setVelocityTransformation` let the player turn? Only `attachTo` was tried, where turning, sights and reload did not work (test `weapons-on-rope`).
- Does a release with `detach` at the moment of going down keep the body whole on every machine, and the waking player free? Not yet tried; test `player-leaves-rope` left units attached.
- How long does ACE keep a player unconscious when the mod's release runs, and does a player released by the mod while ACE-unconscious fall as a vanilla one does? ACE kept the player out past the 20 s asked for (test `player-leaves-rope`).
- Fall damage between 12 and 15 m, and with ACE medical, are not measured; test `player-leaves-rope` ran agents without ACE at 2 to 30 m.
- Does a custom state with a negative `stamina` value drain a held unit? Only the ladder states (value 1) were measured while held (test `stamina-on-rope`).
- How is ACE fatigue driven from a custom climb, and do ACE's other ways of knocking a player out also set `lifeState` to `"INCAPACITATED"`? Topic 9; with ACE, a held unit in a ladder state regains `ae2Reserve` as when standing (test `stamina-on-rope`), and `ace_medical_fnc_setUnconscious` sets `INCAPACITATED` (test `player-leaves-rope`).
- The community notes cited `(unconfirmed)` above: lag of a unit animating while attached to a static object, the `switchMove` camera glitch, `setStamina` capped by load, `getMass` 0 for infantry, `enableFatigue` reset on respawn, `getUnitFreefallInfo` unreliable on remote units.
- The `incapacitatedState` wiki page had no Wayback snapshot and was not read; its sub-states are not needed if the check uses `lifeState`.

[^attachto]: https://web.archive.org/web/20250419211229/https://community.bistudio.com/wiki/attachTo (oldid 364428)
[^detach]: https://web.archive.org/web/20250121023112/https://community.bistudio.com/wiki/detach (oldid 369227)
[^svt]: https://web.archive.org/web/20250429071713/https://community.bistudio.com/wiki/setVelocityTransformation (oldid 351316)
[^setposasl]: https://web.archive.org/web/20250313021015/https://community.bistudio.com/wiki/setPosASL (oldid 338286)
[^disablecoll]: https://web.archive.org/web/20250330010812/https://community.bistudio.com/wiki/disableCollisionWith (oldid 370442)
[^switchmove]: https://web.archive.org/web/20250326050412/https://community.bistudio.com/wiki/switchMove (oldid 364117)
[^playmove]: https://web.archive.org/web/20250525033859/https://community.bistudio.com/wiki/playMove (oldid 369266)
[^playmovenow]: https://web.archive.org/web/20250317053830/https://community.bistudio.com/wiki/playMoveNow (oldid 369287)
[^animstate]: https://web.archive.org/web/20250211052230/https://community.bistudio.com/wiki/animationState (oldid 352841)
[^moves]: https://web.archive.org/web/20250321032853/https://community.bistudio.com/wiki/Arma_3:_Moves (oldid 330462)
[^cfgmoves]: https://web.archive.org/web/20250513002306/https://community.bistudio.com/wiki/CfgMoves_Config_Reference (oldid 373260)
[^anims]: https://web.archive.org/web/20241119223417/https://community.bistudio.com/wiki/Arma_3:_Animations (oldid 363836)
[^actions]: https://web.archive.org/web/20250121081828/https://community.bistudio.com/wiki/Arma_3:_Actions (oldid 369863)
[^action]: https://web.archive.org/web/20250524055710/https://community.bistudio.com/wiki/action (oldid 353773)
[^selectweapon]: https://web.archive.org/web/20250308004212/https://community.bistudio.com/wiki/selectWeapon (oldid 370151)
[^allowdamage]: https://web.archive.org/web/20250420065219/https://community.bistudio.com/wiki/allowDamage (oldid 364134)
[^eh]: https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)
[^dmg]: https://web.archive.org/web/20250119065535/https://community.bistudio.com/wiki/Arma_3:_Damage_Description (oldid 363298)
[^lifestate]: https://web.archive.org/web/20241206085045/https://community.bistudio.com/wiki/lifeState (oldid 329358)
[^setunconscious]: https://web.archive.org/web/20250320010837/https://community.bistudio.com/wiki/setUnconscious (oldid 310114)
[^freefallinfo]: https://web.archive.org/web/20250316120852/https://community.bistudio.com/wiki/getUnitFreefallInfo (oldid 364983)
[^freefallheight]: https://web.archive.org/web/20250121130648/https://community.bistudio.com/wiki/setUnitFreefallHeight (oldid 364759)
[^stamina]: https://web.archive.org/web/20250228134900/https://community.bistudio.com/wiki/Arma_3:_Stamina (oldid 364263)
[^movesfatigue]: https://web.archive.org/web/20221003044337/https://community.bistudio.com/wiki/CfgMovesFatigue (oldid 255803)
[^getstamina]: https://web.archive.org/web/20250206221208/https://community.bistudio.com/wiki/getStamina (oldid 363462)
[^setstamina]: https://web.archive.org/web/20250420190521/https://community.bistudio.com/wiki/setStamina (oldid 369292)
[^enablestamina]: https://web.archive.org/web/20221019001746/https://community.bistudio.com/wiki/enableStamina (oldid 321174)
[^isstaminaenabled]: https://web.archive.org/web/20250420202134/https://community.bistudio.com/wiki/isStaminaEnabled (oldid 321931)
[^getfatigue]: https://web.archive.org/web/20210308045951/https://community.bistudio.com/wiki/getFatigue (oldid 246742)
[^setfatigue]: https://web.archive.org/web/20250420202421/https://community.bistudio.com/wiki/setFatigue (oldid 310086)
[^enablefatigue]: https://web.archive.org/web/20250114235937/https://community.bistudio.com/wiki/enableFatigue (oldid 341014)
[^load]: https://web.archive.org/web/20210224185138/https://community.bistudio.com/wiki/load (oldid 247307)
[^getmass]: https://web.archive.org/web/20210227231431/https://community.bistudio.com/wiki/getMass (oldid 246843)
[^animspeed]: https://web.archive.org/web/20250316004845/https://community.bistudio.com/wiki/setAnimSpeedCoef (oldid 353131)
[^ace-moves]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/CfgMoves.hpp
[^ace-localpfh]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeLocalPFH.sqf
[^ace-serverpfh]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeServerPFH.sqf
[^ace-putaway]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/weaponselect/functions/fnc_putWeaponAway.sqf
[^ace-isawake]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/common/functions/fnc_isAwake.sqf
[^ace-af-player]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/advanced_fatigue/functions/fnc_handlePlayerChanged.sqf
[^ace-af-duty]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/advanced_fatigue/functions/fnc_getAnimDuty.sqf
[^ace-af-factor]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/advanced_fatigue/functions/fnc_addDutyFactor.sqf
[^r04]: research/04-engine-ropes.md
[^t-stam]: research/tests/stamina-on-rope/README.md (run 2026-10-31, singleplayer, vanilla and ACE)
[^t-wpn]: research/tests/weapons-on-rope/README.md (run 2026-10-31, singleplayer, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)
[^t-leave]: research/tests/player-leaves-rope/README.md (run 2026-10-31, singleplayer, no mods; manual run 2026-11-01, singleplayer, with and without ACE, observed by human:casvanluijtelaar)
[^t-hold]: research/tests/player-hold-methods/README.md (run 2026-10-31, singleplayer and dedicated; manual run 2026-11-01 observed by human:casvanluijtelaar)
