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
| Climb up the rope | your move-forward key, held | "Climb up the rope", 1 m | Shortens the rope above your hip at the climb-up speed, slowed by load. |
| Climb down the rope | your move-back key, held | "Climb down the rope", 1 m | Lengthens it at the climb-down speed, slowed by load. |
| Slide down the rope | your move-back key with sprint (Shift), held | "Slide down the rope", until the bottom or a key | Lengthens it at the slide speed, not slowed by load. |
| Let go of the rope | Ctrl+X | "Let go of the rope" | Drops you at once, with the velocity you have. |
| Climb over | Ctrl+C | "Climb over", at the top or with a top in reach | Climbs over at the top, or steps off onto a balcony, ledge, sill or roof within reach of your feet. |
| Move left along the wall, Move right along the wall | your strafe keys, held: the game's "Turn left" and "Turn right", A and D unless you rebound them | "Move left along the wall", "Move right along the wall": 1 m or until gravity holds you | Walks the wall that way. |
| Push off the wall | your jump key, the game's "Step over" (V unless you rebound it); on a rope it pushes off and does not step over or vault | "Push off the wall" | Pushes you off the wall; with a strafe key held, at 45° to that side. |

Your weapon keys, sights, fire, reload and scroll menu are the game's own and work on the rope as below, "Weapons on the rope"; looking up and down and turning on the rope is your mouse, as on foot.

On getting on, a hint shows for 5 seconds with the keys you have bound to each of them (FB-04). How to select and throw a hook with the game is in `docs/thrown-hook.md`, "The items": the hooks are throwables, chosen with the game's throwable selection and thrown with its throw.

## The swing

The climber is one point at their hip, where the rope is tied to them, with a velocity, and their body is drawn round it: the unit's origin, the feet when it stands, is 1 m straight below the hip (`AGH_HIP_UP`; CLB-14). The point swings about the rope's top, 0.71 m out over the drop from the anchor on the lip (`AGH_HANG_OUT`), 1 cm beyond where the keep-out holds the hip, so at rest below a face flush with the lip the climber hangs leant back with the soles of their feet on it, at the top, on getting on and after a push off alike: a push off comes back to rest against the keep-out with no swing back out, and a climber who lets go falls clear of the face's rims and sills. Each frame, on the climber's machine, `agh_fnc_swingStep`:

1. changes the length of rope above the hip by the rate the keys give (climbing up, down, sliding), between 0.2 m at the top and the length at which the feet reach the rope's bottom;
2. adds gravity, 9.81 m/s² down, and the damping, 0.6 of the velocity per second; on a taut rope that is not paying out, the rope takes the part of gravity that pulls the hip away from the top, so only the part along the swing's path acts, and the wall-walk push sees all that gravity takes from the speed along the face (M02-005); and, while walking the wall, the wall-walk push, 4.9 m/s² along the swing's path to that side, while slower that way than the sideways speed slowed by load, and never more in a step than brings the speed that way up to it;
3. steps the point by the velocity, a frame longer than 0.05 s counting as 0.05 s (US-074);
4. stops the body at any surface it moves toward across the ground (the keep-out, `agh_fnc_keepOut`): the body is taken as reaching 0.4 m from the hip on every side (`AGH_BODY_REACH`) and is held 0.3 m off the surface, so the hip stops 0.7 m from it. A ray along the step at the height of the feet, the hip and the shoulders, and at the hip rays at 45° and 90° to each side of it too, each surface they meet taken as its plane so that the body is held off a face or a corner it passes beside, on the geometry LOD with the view geometry where a model has none, as the edge finder looks, skipping the climber and the drawn rope. The part of the velocity into the surface goes, with no bounce. Movement up and down is never stopped, and a body already closer is not pushed out, so a climber passes through a ledge the posed rope runs through;
5. holds the point no further from the top than the length above the hip, taking away the velocity that would take it further, so the rope never stretches; and never above the top.

The climber's machine then puts the unit there, facing the face: each frame it moves the unit itself with `setVelocityTransformation` to where the swing has it, with half the swing's velocity (`AGH_DRAW_VEL`), the unit's feet there and attached to nothing (`agh_fnc_holdMove`, C3). A unit attached to nothing turns, aims, uses the sights, reloads and opens the scroll menu by the player's own input, which an attached one does not (`research/05-engine-player-on-rope.md`, section 2), as Advanced Urban Rappelling leaves its player (`research/01-advanced-grappling.md`, section 8.10). Every other machine draws the unit where the climber's machine puts it, run on by the velocity it carries until the next update (MP-06). Half the swing's velocity keeps both a swing and a frame the climber's game holds within the 0.1 m bar: in `dedicated-hc-cba` SPK-08's watcher saw a push off change a frame's step on the server and the headless client by at most 0.077 m, and a frame held 0.54 s mid-swing by at most 0.071 m (US-074); with the whole velocity the held frame was drawn on ahead and back by up to 0.14 m (`docs/milestones/m05.md`). When the hold ends, for any reason, the unit is simply left where it is, so a climber who goes down falls free. A climber whose speed has stayed under 0.05 m/s for 1 s is at rest. At the top the climber hangs still, straight below the anchor.

Walking the wall pushes the climber along the face until gravity's pull back matches the push, 30° off straight below the top; released, they swing back under it and come to rest. A push off adds 3.0 m/s straight out from the face, or at 45° to the side whose key is held; with 10 m above the hip it takes the climber about 2 m out and back onto the face in about 3.5 s, with 3 m about 1.2 m and 1.8 s (SPK-08, `docs/milestones/m02.md`). Climb down or slide held meanwhile pays out rope, so they bound down the face.

**The feet on the wall.** Each frame `agh_fnc_wallPose` decides whether the climber has their feet on the wall, which they then walk, or hangs with their legs free (CLB-01): on it while the face is within 0.9 m of the hip, or they swing back toward it within the wall reach; off it past 1.05 m, or while the swing carries a climber who holds on along the face faster than 0.4 m/s, as their feet take no steps then. The turn does not take them off it. A climber turned a little past the turn their pose is drawn for, at most 5.5° on a walk, is drawn a little further out from the wall, so the boot that turns toward it rests on it and does not go in; the swing itself is not moved. As the feet come to the wall, from hanging or from a push off, and as they leave it, the climber is drawn 6 cm further out for 0.4 s (`AGH_LAND_OUT`, `AGH_LAND_TIME`), more than the legs pass beyond where they stand, so no boot goes into it on the way (US-072); and 2 cm further (`AGH_LAND_STEP`) as they go from one move to another, a foot in the middle of its step.

**The turn on the wall.** With a wall to stand on, the climber turns at most 120° to each side from facing it (`AGH_TURN_MAX`; CLB-03), the feet where they are, the hips and the upper body turning over them. `agh_fnc_ropeTurn` takes a turn whole up to 105°; over the last 15° (`AGH_TURN_SOFT`) each degree asked gives less the nearer the limit is, so the turn comes to rest there with nothing to spring back from, and any turn back is taken whole. Nothing but the turn changes at the limit: the swing and the hold do not read it. Off the wall, swinging clear or pushed off, the turn goes all the way round (the hold's `turnMax`, 180); pushed off, the legs stay out at the wall up to 120° and hang past it. When a wall comes to the feet of a climber turned past 120°, `agh_fnc_wallPose` turns them back to it the shorter way, 8 times what is over a second and between 30° and 240° a second (`AGH_TURN_BACK`, `AGH_TURN_BACK_MIN`, `AGH_TURN_BACK_MAX`), the legs hanging until they are there; then the feet go on. How the poses hold the feet at every turn is in `docs/animations.md`, "The turn on the wall".

A climber who lets go or whose rope comes down falls from where they hang, with the swing's velocity (`agh_fnc_holdEnd`; CLB-02): their body is drawn round the unit's origin, so with it swung into an opening they leave inside the opening (US-070). At rest against a face they leave 0.71 m off it; the game moves them up to 0.1 m clear of the rope that hangs through there. A climber who goes down, unconscious or dead, is left there too (CLB-05). Only a rider of the grapple gun's line, whose pose draws the body in front of the origin, is put toward the face as far as leaves room (`docs/grapple-gun.md`).

Walking the wall and pushing off both need a face within the wall reach, 1.0 m from the front of the body, 0.4 m before the hip, toward the face, measured by two rays, 0.2 m and 0.65 m above the origin (`agh_fnc_wallDist`); push off also needs the climber not moving away from the face faster than 0.1 m/s. Neither does anything at the top or while the climber swings clear of the face, and push off ends once they are back within the wall reach, moving toward the face.

## Stamina and load

Stamina on the rope is the game's own (CLB-04). The mod sets no stamina: each of its animation states carries a `stamina` value in config, as the game's sprint, stand and ladder states do, and the game drains or recovers the climber's stamina by the value of the state the climber is in, applying load as it does on the ground (`addons/anims/config.cpp`, `docs/animations.md`):

| States | Climb states | `stamina` | What the game does with it |
|---|---|---|---|
| `agh_rope_up*`, `agh_rope_down*`, `agh_rope_side*`, `agh_rope_push*`, `agh_rope_swing_climb*` | `CLIMBING_UP`, `CLIMBING_DOWN`, `MOVING_SIDEWAYS`, `PUSHING_OFF` | −0.5 | Drains half a second of stamina each second, half the game's sprint (−1) |
| `agh_rope_hold`, `agh_rope_rfl`, `agh_rope_pst`, `agh_rope_swing`, its `_rfl` and `_pst`, and the weapon switches | `HOLDING`, `AT_TOP`, `AT_END` | 1 | Recovers it as standing still does |
| `agh_rope_slide*`, `agh_rope_swing_slide*`, `agh_rope_over`, `agh_rope_over_rfl` and `agh_rope_line` | `SLIDING`, `CLIMBING_OVER`, the grapple gun's line | 0 | Keeps it |

`backend/climb/CLB-04-the-rope-states-drain-at-half-the-sprint` measures each: −0.50 a second climbing up, climbing down and walking the wall, +1.02 holding on, 0 sliding, and 0.47 a second over a 2.1 s push off. The game gives a soldier a pool of 60 s of sprint less the share their load takes of it, so a rested climber with no load climbs for about two minutes, and less with load. The game recovers stamina as soon as it reaches zero, with no wait before it starts.

What the mod adds is the block, which the game does not do for its states. Where the game's stamina is on for the unit (`isStaminaEnabled`) and ACE advanced fatigue is off, the climber's machine reads `getStamina` each frame: at zero, climbing up and walking the wall stop and their input is cleared, and the "out of stamina" hint shows with `agh_refused [unit, "noStamina"]`; a climb up, a walk or a push off is refused only while stamina is zero, and works again as soon as the game has given any back, so the player presses the key again once their stamina bar is no longer empty. A soldier loaded to `load` 1 or more has no stamina from the game and cannot climb up. Holding on, swinging, climbing down, sliding and letting go still work. Hand climbing and walking the wall run at their speed times (1 − load), the game's `load`, never below `agh_loadFloor`.

With ACE advanced fatigue on, ACE turns the game's stamina off for the player (`enableStamina false`), so the states' `stamina` values do nothing, `getStamina` stays where it was and the mod blocks nothing (DEF-02). ACE's own model does not read a state's `stamina` value: it takes a duty factor from the animation state's name, which is 1 for every `agh_rope_*` state, and it counts work only while the player moves faster than 0.1 m/s touching the ground or under water; a climber on the rope touches neither, so ACE counts them at rest, and its reserves recover while they climb as while they hold on (ACE3 3.21.4, `ace_advanced_fatigue`'s `fnc_mainLoop` and `fnc_getAnimDuty`; `backend/climb/CLB-04-with-ace-fatigue-the-mod-adds-nothing`).

## Climbing over and stepping off

Climb over, `agh_fnc_climbOver [unit]`, asks the server, `agh_fnc_srvClimbOver [unit]`, when the climber is at the top or their machine finds a top in reach; otherwise it does nothing. While a face is within the wall reach, the climber's machine looks for a top to step off onto twice a second (`agh_fnc_findStepTop`), and climb over is offered while it finds one (CLB-15). The look runs from the feet the way the climber faces and 30°, 60° and 90° to each side: down rays every 0.15 m out find the first top, from 0.5 m below the feet to 1.0 m above, and the edge finder's walk back toward the climber decides the lip with the top, the drop and the host of ROPE-03; the lip must be within 1.0 m of the feet across the ground. The way onto the top is square to the face under the lip, where a ray just below the lip meets one, and else the way the look went, so that a lip beside a corner has its room checked across the top.

The server decides with its own checks (AUTH-03, AUTH-06): at the top, by the length of rope above the hip that the climber's machine reported, it checks the room above the anchor's lip; elsewhere it looks for a top from the climber's feet as it has them, and checks the room above that lip (`agh_fnc_roomCheck`): a box `agh_roomWidth` wide, from 0.1 m in front of the lip back `agh_roomDepth`, from 0.15 m above the lip to `agh_roomHeight`, crossed by rays at three heights and three places across it and up through it at its front and back, which pass through any rope: at a sill below the anchor the held rope runs down through the box's front (M02-008). Without room it answers `noRoom` and the climber stays where they are; with no top in reach it does nothing. Granted, it frees the rope, and the climber's machine ends the hold in `CLIMBING_OVER`, moves the unit up over the lip onto the top in 1.2 s in the climb over state, `agh_rope_over` or `agh_rope_over_rfl`, to 0.35 of `agh_roomDepth` back from the lip, where the game's crouch has its back clear of the lip and its hands within the room (`spec/04-functional-requirements.md`, section 1), and leaves it crouched there, `OFF`, in the game's crouching state of the weapon it held, which stays in hand (`agh_fnc_climbOverMove`, `agh_fnc_weaponMove`).

## Weapons on the rope

The climber keeps the weapon in hand when getting on, and every state on the rope is one of the mod's own (`docs/animations.md`), so the game's weapon keys, sights, fire and reload work on the rope as standing still does (CLB-03, CLB-09, US-008). Each frame the climber's machine puts the unit in the state of its climb state and its weapon in hand (`agh_fnc_holdAnim`):

| Climber | No weapon, or the launcher | Rifle in hand | Sidearm in hand |
|---|---|---|---|
| Holding still with the feet on the wall, at the top or the end | `agh_rope_hold` | `agh_rope_rfl` | `agh_rope_pst` |
| No wall at the feet: holding on, moving, sliding | `agh_rope_swing`, `_swing_climb`, `_swing_slide` | the same with `_rfl` | the same with `_pst` |
| Climbing up, climbing down, walking the wall | `agh_rope_up_<pace>`, `_down_<pace>`, `_side_left_<pace>`, `_side_right_<pace>` at the pace of the move (`docs/animations.md`, "The pace of the walk") | the same with `_rfl` before the pace | the same with `_pst` before the pace |
| Sliding, pushing off, held to the side against gravity | `agh_rope_slide`, `_push`, `_side` | the same with `_rfl` | the same with `_pst` |
| On the grapple gun's line, still or carried by its motor | `agh_rope_line` | the same | the same |

Both hands are free of the rope, so the weapon stays up and works while the climber moves as while they hold still. They switch between rifle and sidearm with the game's keys, through the mod's switch states, and the move goes on meanwhile; they aim, look through the sights, fire and reload as standing still does. The climber looks up and down and turns with their own mouse about the rope at their hip: the turn is kept in the hold (`agh_fnc_ropeTurn`, `agh_fnc_ropeFace`). With a weapon up the game turns the unit as on foot, and each frame the climber's machine takes the turn the game made since it last set the unit's direction as the turn about the rope; with no weapon up, where the game does not turn the unit, it takes the mouse's aim input. A shot's kick also turns the unit; for 0.5 s after a shot (`AGH_KICK_TIME`, seen as the ammunition of the weapon in hand going down), with no aim input, the game's turn is not taken, so a climber who fires keeps facing where they faced. On a wall the turn goes to the limit of "The turn on the wall", above, with the feet on it, and off the wall all the way round. The hip is 0.7 m off the wall or more and the body reaches 0.4 m from the hip, so at every turn only the soles touch it (DEF-11; `backend/climb/CLB-03-feet-on-the-wall-at-every-turn`). To fire at what is right behind them, a climber pushes off and turns on. The weapon itself, pointed at a wall, can go into it, as on foot. The step off looks the way the climber faces. Leaving the rope any way, the climber is put in the game's standing state, or for a climb over the crouching state, of the weapon in hand (`agh_fnc_weaponMove`), holding the weapon last held.

## The rope at the hip

Every machine draws the held rope through the hip it sees, `agh_fnc_ropeHands`: 1 m above the holder's drawn position, whichever way they face, where every pose on a rope has the left hip, from the rope's top to the hip and straight down from it (ROPE-01). The climber's own machine draws it at the end of each frame of the hold, once it has placed the climber, so the rope does not lag behind them. The server keeps the holder's height on the rope, which gives the length of rope above the hip, and shares that length as `agh_rope_above` on the anchor each time it moves 0.25 m. Every machine, the server included, draws the rope only through a hip within that length plus 1.5 m of the rope's top and below it, and through the nearest such point when it sees the hip outside (AUTH-06, US-073).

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
| `agh_fnc_ropeTurn [unit, degrees]` | the climber's machine | Turns the climber about the rope at their hip by `degrees`, the turn to make as a mouse turn gives it, positive to the climber's right (clockwise seen from above). With the feet on a wall the turn ends at 120 degrees to each side, and from 105 on gives less than asked; off the wall every turn is taken, all the way round. Returns where the climber ends: the turn, -180 to 180 degrees from facing the face, 0 facing it. `degrees` 0 turns nothing and returns the turn as it is. Off the rope, or on the grapple gun's line, it turns nothing and returns 0 (CLB-03, CLB-14) |
| `agh_fnc_weaponKind [unit]` | any machine | `rfl`, `pst`, `lnr` or `non`, the weapon in hand |
| `agh_fnc_weaponMove [unit, crouch]` | the unit's machine | Puts the unit in the game's standing or crouching state of the weapon in hand; returns the state (CLB-09) |

The settings are `agh_speedUp`, `agh_speedDown`, `agh_speedSlide`, `agh_speedSide`, `agh_loadFloor`, `agh_roomHeight`, `agh_roomDepth` and `agh_roomWidth`, with the defaults of `spec/04-functional-requirements.md`, section 1.

## Not built yet

- The rope below the hip hangs straight down and does not swing; the rope that swings is M14.
- How the swing looks from a second player's machine and a late joiner's is checked on another machine (DEF-07).
