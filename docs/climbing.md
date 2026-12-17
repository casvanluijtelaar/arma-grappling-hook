---
type: Documentation
title: Climbing a rope
description: "How a player on a rope hangs and swings on it, climbs, slides, walks the wall, pushes off, tires, steps off onto a top beside the rope and climbs over, which keys and scroll-menu actions do it, and which state, functions and events show it."
---

# Climbing a rope

A player gets on a rope as `docs/placed-rope.md` says. Once the server grants it, the player's own machine hangs the player on the rope and runs everything below, one `EachFrame` handler while they are on it (C3, PERF-02).

## For the player: keys and actions

Every key is a CBA keybind under **Grappling hooks** in the game's addon controls (Esc, Options, Controls, Configure Addons), and every action is also in the scroll menu, offered only while it applies (CTL-01, CTL-02, CLB-11, CLB-12). A key acts only while you are on a rope; otherwise it passes through to the game.

| Action | Key, by default | Scroll menu | What it does |
|---|---|---|---|
| Climb up the rope | your move-forward key, held | "Climb up the rope", 1 m | Shortens the rope above your hands at the climb-up speed, slowed by load. |
| Climb down the rope | your move-back key, held | "Climb down the rope", 1 m | Lengthens it at the climb-down speed, slowed by load. |
| Slide down the rope | your move-back key with sprint (Shift), held | "Slide down the rope", until the bottom or a key | Lengthens it at the slide speed, not slowed by load. |
| Let go of the rope | Ctrl+X | "Let go of the rope" | Drops you at once, with the velocity you have. |
| Climb over | Ctrl+C | "Climb over", at the top or with a top in reach | Climbs over at the top, or steps off onto a balcony, ledge, sill or roof within reach of your feet. |
| Move left along the wall, Move right along the wall | your strafe keys, held: the game's "Turn left" and "Turn right", A and D unless you rebound them | "Move left along the wall", "Move right along the wall": 1 m or until gravity holds you | Walks the wall that way. |
| Push off the wall | your jump key, the game's "Step over" (V unless you rebound it); on a rope it pushes off and does not step over or vault | "Push off the wall" | Pushes you off the wall; with a strafe key held, at 45° to that side. |

Your weapon keys, sights, fire, reload and scroll menu are the game's own and work on the rope as below, "Weapons on the rope"; looking up and down and turning on the rope is your mouse, as on foot.

On getting on, a hint shows for 5 seconds with the keys you have bound to each of them (FB-04). How to select and throw a hook with the game is in `docs/thrown-hook.md`, "The items": the hooks are throwables, chosen with the game's throwable selection and thrown with its throw.

## The swing

The climber is one point at their hands, with a velocity, and their body hangs upright below it, the unit's origin, its feet, 1.6 m below the hands and 0.55 m further from the face (CLB-14). The climbing pose (`agh_rope_hold`, `docs/animations.md`) draws the hands and the feet about 0.5 m in front of the unit's origin, so the hands' line is the front of the drawn body. The point swings about the rope's top, 0.31 m out over the drop from the anchor on the lip (`AGH_SWING_OUT`), 1 cm beyond the keep-out, so at rest below a face flush with the lip the front of the drawn body, the hands and the feet, hangs 0.3 m off it, at the top, on getting on and after a push off alike: a push off comes back to rest against the keep-out with no swing back out, and a climber who lets go falls clear of the face's rims and sills. Each frame, on the climber's machine, `agh_fnc_swingStep`:

1. changes the length of rope above the hands by the rate the keys give (climbing up, down, sliding), between 0.2 m at the top and the length at which the feet reach the rope's bottom;
2. adds gravity, 9.81 m/s² down, and the damping, 0.6 of the velocity per second; on a taut rope that is not paying out, the rope takes the part of gravity that pulls the hands away from the top, so only the part along the swing's path acts, and the wall-walk push sees all that gravity takes from the speed along the face (M02-005); and, while walking the wall, the wall-walk push, 4.9 m/s² along the swing's path to that side, while slower that way than the sideways speed slowed by load, and never more in a step than brings the speed that way up to it;
3. steps the point by the velocity, a frame longer than 0.05 s counting as 0.05 s (US-074);
4. stops the body at any surface it moves toward across the ground, 0.3 m off it (the keep-out, `agh_fnc_keepOut`): a ray along the step at the height of the feet, the hips and the hands, from the front of the body, the hands' line, for a ray toward the face's side of the body, started 0.05 m along itself clear of the held rope that hangs through that line, else from its back, the unit's origin, and at the hips rays at 45° and 90° to each side of it too, each surface they meet taken as its plane so that the body is held off a face or a corner it passes beside, on the geometry LOD with the view geometry where a model has none, as the edge finder looks, skipping the climber and the drawn rope. The part of the velocity into the surface goes, with no bounce. Movement up and down is never stopped, and a body already closer is not pushed out, so a climber passes through a ledge the posed rope runs through;
5. holds the point no further from the top than the length above the hands, taking away the velocity that would take it further, so the rope never stretches; and never above the top.

The climber's machine then puts the unit there, facing the face: each frame it moves the unit itself with `setVelocityTransformation` to where the swing has it, with half the swing's velocity (`AGH_DRAW_VEL`), the unit's feet there and attached to nothing (`agh_fnc_holdMove`, C3). A unit attached to nothing turns, aims, uses the sights, reloads and opens the scroll menu by the player's own input, which an attached one does not (`research/05-engine-player-on-rope.md`, section 2), as Advanced Urban Rappelling leaves its player (`research/01-advanced-grappling.md`, section 8.10). Every other machine draws the unit where the climber's machine puts it, run on by the velocity it carries until the next update (MP-06). Half the swing's velocity keeps both a swing and a frame the climber's game holds within the 0.1 m bar: in `dedicated-hc-cba` SPK-08's watcher saw a push off change a frame's step on the server and the headless client by at most 0.077 m, and a frame held 0.54 s mid-swing by at most 0.071 m (US-074); with the whole velocity the held frame was drawn on ahead and back by up to 0.14 m (`docs/milestones/m05.md`). When the hold ends, for any reason, the unit is simply left where it is, so a climber who goes down falls free. A climber whose speed has stayed under 0.05 m/s for 1 s is at rest. At the top the climber hangs still, straight below the anchor.

Walking the wall pushes the climber along the face until gravity's pull back matches the push, 30° off straight below the top; released, they swing back under it and come to rest. A push off adds 3.0 m/s straight out from the face, or at 45° to the side whose key is held; with 10 m above the hands it takes the climber about 2 m out and back onto the face in about 3.5 s, with 3 m about 1.2 m and 1.8 s (SPK-08, `docs/milestones/m02.md`). Climb down or slide held meanwhile pays out rope, so they bound down the face.

A climber who lets go or whose rope comes down is put where the climbing pose drew their body, 0.55 m toward the face from the unit's origin, or as far as leaves the origin 0.45 m off whatever is closer, looked for by a ray at the feet, the hips and the hands that passes through the held rope (`agh_fnc_holdEnd`): with their body swung into an opening they leave inside it (US-070, M02-006). The rope hangs free through where the body was drawn, and the game moves a unit put inside it back out to its side, so at rest against a face a climber leaves some 0.8 m off it, and swinging they come down about 0.4 m nearer the face than the origin hung. They then fall with the swing's velocity (CLB-02). A climber who goes down, unconscious or dead, is left where the unit hangs, its origin some 0.85 m off a face at rest: the body the engine then takes lies around the origin, and put 0.45 m off the face it would lie in the face, which the engine throws it out of, metres from the wall (CLB-05, M02-010). Both need a face within the wall reach, 1.0 m from the feet toward the face, measured by two rays near the feet (`agh_fnc_wallDist`); push off also needs the climber not moving away from the face faster than 0.1 m/s. Neither does anything at the top or while the climber swings clear of the face, and push off ends once they are back within the wall reach, moving toward the face.

## Stamina and load

Stamina on the rope is the game's own (CLB-04). The mod sets no stamina: each of its animation states carries a `stamina` value in config, as the game's sprint, stand and ladder states do, and the game drains or recovers the climber's stamina by the value of the state the climber is in, applying load as it does on the ground (`addons/anims/config.cpp`, `docs/animations.md`):

| States | Climb states | `stamina` | What the game does with it |
|---|---|---|---|
| `agh_rope_up_*`, `agh_rope_down_*`, `agh_rope_side`, `agh_rope_push`, and their `_rfl` | `CLIMBING_UP`, `CLIMBING_DOWN`, `MOVING_SIDEWAYS`, `PUSHING_OFF` | −0.5 | Drains half a second of stamina each second, half the game's sprint (−1) |
| `agh_rope_hold`, `agh_rope_swing`, `agh_rope_rfl`, `agh_rope_pst` and the weapon switches | `HOLDING`, `AT_TOP`, `AT_END` | 1 | Recovers it as standing still does |
| `agh_rope_slide`, `agh_rope_over`, their `_rfl`, and `agh_rope_line` | `SLIDING`, `CLIMBING_OVER`, the grapple gun's line | 0 | Keeps it |

`backend/climb/CLB-04-the-rope-states-drain-at-half-the-sprint` measures each: −0.50 a second climbing up, climbing down and walking the wall, +1.02 holding on, 0 sliding, and 0.47 a second over a 2.1 s push off. The game gives a soldier a pool of 60 s of sprint less the share their load takes of it, so a rested climber with no load climbs for about two minutes, and less with load. The game recovers stamina as soon as it reaches zero, with no wait before it starts.

What the mod adds is the block, which the game does not do for its states. Where the game's stamina is on for the unit (`isStaminaEnabled`) and ACE advanced fatigue is off, the climber's machine reads `getStamina` each frame: at zero, climbing up and walking the wall stop and their input is cleared, and the "out of stamina" hint shows with `agh_refused [unit, "noStamina"]`; a climb up, a walk or a push off is refused only while stamina is zero, and works again as soon as the game has given any back, so the player presses the key again once their stamina bar is no longer empty. A soldier loaded to `load` 1 or more has no stamina from the game and cannot climb up. Holding on, swinging, climbing down, sliding and letting go still work. Hand climbing and walking the wall run at their speed times (1 − load), the game's `load`, never below `agh_loadFloor`.

With ACE advanced fatigue on, ACE turns the game's stamina off for the player (`enableStamina false`), so the states' `stamina` values do nothing, `getStamina` stays where it was and the mod blocks nothing (DEF-02). ACE's own model does not read a state's `stamina` value: it takes a duty factor from the animation state's name, which is 1 for every `agh_rope_*` state, and it counts work only while the player moves faster than 0.1 m/s touching the ground or under water; a climber on the rope touches neither, so ACE counts them at rest, and its reserves recover while they climb as while they hold on (ACE3 3.21.4, `ace_advanced_fatigue`'s `fnc_mainLoop` and `fnc_getAnimDuty`; `backend/climb/CLB-04-with-ace-fatigue-the-mod-adds-nothing`).

## Climbing over and stepping off

Climb over, `agh_fnc_climbOver [unit]`, asks the server, `agh_fnc_srvClimbOver [unit]`, when the climber is at the top or their machine finds a top in reach; otherwise it does nothing. While a face is within the wall reach, the climber's machine looks for a top to step off onto twice a second (`agh_fnc_findStepTop`), and climb over is offered while it finds one (CLB-15). The look runs from the feet the way the climber faces and 30°, 60° and 90° to each side: down rays every 0.15 m out find the first top, from 0.5 m below the feet to 1.0 m above, and the edge finder's walk back toward the climber decides the lip with the top, the drop and the host of ROPE-03; the lip must be within 1.0 m of the feet across the ground. The way onto the top is square to the face under the lip, where a ray just below the lip meets one, and else the way the look went, so that a lip beside a corner has its room checked across the top.

The server decides with its own checks (AUTH-03, AUTH-06): at the top, by the length of rope above the hands that the climber's machine reported, it checks the room above the anchor's lip; elsewhere it looks for a top from the climber's feet as it has them, and checks the room above that lip (`agh_fnc_roomCheck`): a box `agh_roomWidth` wide, from 0.1 m in front of the lip back `agh_roomDepth`, from 0.15 m above the lip to `agh_roomHeight`, crossed by rays at three heights and three places across it and up through it at its front and back, which pass through any rope: at a sill below the anchor the held rope runs down through the box's front (M02-008). Without room it answers `noRoom` and the climber stays where they are; with no top in reach it does nothing. Granted, it frees the rope, and the climber's machine ends the hold in `CLIMBING_OVER`, moves the unit up over the lip onto the top in 1.2 s in the climb over state, `agh_rope_over` or `agh_rope_over_rfl`, to 0.35 of `agh_roomDepth` back from the lip, where the game's crouch has its back clear of the lip and its hands within the room (`spec/04-functional-requirements.md`, section 1), and leaves it crouched there, `OFF`, in the game's crouching state of the weapon it held, which stays in hand (`agh_fnc_climbOverMove`, `agh_fnc_weaponMove`).

## Weapons on the rope

The climber keeps the weapon in hand when getting on, and every state on the rope is one of the mod's own (`docs/animations.md`), so the game's weapon keys, sights, fire and reload work on the rope as standing still does (CLB-03, CLB-09, US-008). Each frame the climber's machine puts the unit in the state of its climb state and its weapon in hand (`agh_fnc_holdAnim`):

| Climber | No weapon, or the launcher | Rifle in hand | Sidearm in hand |
|---|---|---|---|
| Holding still, at the top or the end, swinging | `agh_rope_hold`, swinging `agh_rope_swing` | `agh_rope_rfl`, the rifle up | `agh_rope_pst`, the sidearm up |
| Climbing up, climbing down, sliding, walking the wall, pushing off | `agh_rope_up_<pace>`, `agh_rope_down_<pace>` at the pace of the climb (`docs/animations.md`, "The pace of the climb"), `agh_rope_slide`, `_side`, `_push` | the same with `_rfl`, the rifle slung | the same as no weapon, the sidearm holstered |
| On the grapple gun's line, still or carried by its motor | `agh_rope_line` | the same | the same |

The weapon stays the weapon in hand while it is slung or holstered, and comes back up when the climber holds still. With a weapon up the climber switches between rifle and sidearm with the game's keys, through the mod's switch states; aims, looks through the sights, fires and reloads as standing still does. The climber looks up and down and turns with their own mouse about the rope in their hands, which stays in front of them: the turn is kept in the hold (`agh_fnc_ropeTurn`, `agh_fnc_ropeFace`). With a weapon up the game turns the unit as on foot, and each frame the climber's machine takes the turn the game made since it last set the unit's direction as the turn about the rope; in the moving states, where the game does not turn the unit, it takes the mouse's aim input. A shot's kick also turns the unit; for 0.5 s after a shot (`AGH_KICK_TIME`, seen as the ammunition of the weapon in hand going down), with no aim input, the game's turn is not taken, so a climber firing while holding still keeps facing where they faced. A turn is taken only when the body it leads to, from the hands' line back to the unit's origin at the feet, the hips and the hands, lies no closer than the keep-out to any surface along it, beyond its back, or at 45° and 90° to each side of its back; one that would bring it closer is not taken, unless the body is already closer and the turn takes it further off (CLB-14). So at rest against a face the climber turns up to side on to it, with the line from the hands to the unit's origin kept off the face, and swung clear all the way round. The drawn body is not on that line with a weapon up ("Not built yet", below; DEF-11). The keep-out, the step off and the let go measure from the way the climber faces. Leaving the rope any way, the climber is put in the game's standing state, or for a climb over the crouching state, of the weapon in hand (`agh_fnc_weaponMove`), holding the weapon last held.

## The rope through the hands

Every machine draws the held rope through the hands it sees, `agh_fnc_ropeHands`: 1.6 m above the holder's drawn feet and 0.55 m in front of them, where the climbing pose draws the hands, the way the holder faces, from the rope's top to the hands and straight down from them (ROPE-01). The server keeps the holder's height on the rope, which gives the length of rope above the hands, and shares that length as `agh_rope_above` on the anchor each time it moves 0.25 m. Every machine, the server included, draws the rope only through hands within that length plus 1.5 m of the rope's top and below it, and through the nearest such point when it sees the hands outside (AUTH-06, US-073).

## State, functions and events

| What | Where | Meaning |
|---|---|---|
| `agh_climbState` | the unit, local | `HOLDING`, `CLIMBING_UP`, `CLIMBING_DOWN`, `SLIDING`, `MOVING_SIDEWAYS`, `PUSHING_OFF`, `AT_TOP`, `AT_END`, `CLIMBING_OVER`, `OFF` |
| `agh_fnc_setClimbInput [unit, "up" \| "down" \| "slide" \| "none"]` | the climber's machine | PR-07 |
| `agh_fnc_setSideInput [unit, "left" \| "right" \| "none"]` | the climber's machine | CLB-11 |
| `agh_fnc_pushOff [unit]` | the climber's machine | CLB-12 |
| `agh_fnc_climbOver [unit]` | the climber's machine | PR-08, CLB-15 |
| `agh_refused [unit, reason]` | the climber's machine | `noStamina` from the climber's machine; `noRoom` from the server |
| `agh_fnc_holdMove [unit, feet, direction, velocity]` | the climber's machine | Moves the unit itself with `setVelocityTransformation`, its feet to `feet` (ASL), facing `direction`, upright, moving with `velocity`; returns the direction it set, in degrees, which the next frame compares with `getDir` to find the game's own turn of the unit (C3, CLB-03) |
| `agh_fnc_ropeTurn [unit, degrees]` | the climber's machine | Turns the climber about the rope in their hands by `degrees`, the turn to make as a mouse turn gives it, positive to the climber's right (clockwise seen from above); a turn that would bring the body closer than the keep-out to a surface is not taken, in whole, unless it takes a body already closer further off. Returns where the climber ends: the turn, -180 to 180 degrees from facing the face, 0 facing it. `degrees` 0 turns nothing and returns the turn as it is. Off the rope, or on the grapple gun's line, it turns nothing and returns 0 (CLB-03, CLB-14) |
| `agh_fnc_weaponKind [unit]` | any machine | `rfl`, `pst`, `lnr` or `non`, the weapon in hand |
| `agh_fnc_weaponMove [unit, crouch]` | the unit's machine | Puts the unit in the game's standing or crouching state of the weapon in hand; returns the state (CLB-09) |

The settings are `agh_speedUp`, `agh_speedDown`, `agh_speedSlide`, `agh_speedSide`, `agh_loadFloor`, `agh_roomHeight`, `agh_roomDepth` and `agh_roomWidth`, with the defaults of `spec/04-functional-requirements.md`, section 1.

## Not built yet

- At rest against a wall the climber cannot turn to look behind them, and turned left with a weapon up their drawn body goes into the wall: the turn is measured from the hands' line and the unit's origin, and the weapon poses draw the body beside that line (CLB-03, CLB-14; DEF-11, `plan/deferred/11-turning-on-the-rope-against-a-wall.md`).
- The rope below the hands hangs straight down and does not swing; the rope that swings is M14.
- How the swing looks from a second player's machine and a late joiner's is checked on another machine (DEF-07).
