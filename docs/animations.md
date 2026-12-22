---
type: Documentation
title: The animation states
description: "Which animation states of the mod's own a climber on a rope is in, what each plays, how the game's moves are kept out of them and the climber's weapon keys let in, how the climber's machine picks one each frame and paces the climb, and how the animations are made from their Blender source and rebuilt."
---

# The animation states

`addons/anims` adds the states a climber on a rope is in (CLB-01, CLB-03, CLB-09, PLAT-04). How the climber's machine picks one is in `docs/climbing.md`, "Weapons on the rope".

## The states

Each is a new state of `CfgMovesMaleSdr`, named `agh_rope_*`, with an actions class of its own of the same name and `_actions`, and plays an animation of the mod's own, `addons/anims/data/<animation>.rtm`, binarized by the build:

| State | Climber | Animation |
|---|---|---|
| `agh_rope_hold`, `agh_rope_rfl`, `agh_rope_pst` | holding still with a wall at the feet, at the top or the end | hung by the hip, leant back 26° from the rope, the thighs level and the soles flat on the wall |
| `agh_rope_swing` | the same with no wall at the feet | hung by the hip, the legs loose, swaying; a 2 s loop |
| `agh_rope_swing_climb` | moving up, down or to the side with no wall at the feet | the same as `agh_rope_swing`, with the stamina of the move |
| `agh_rope_up_<pace>`, `agh_rope_down_<pace>` | climbing up, climbing down | walking the wall: one foot stands while the other lifts off and steps past it; one loop is two steps and 0.6 m (`agh_rope_up`, `agh_rope_down`, the up loop played backwards) |
| `agh_rope_side_left_<pace>`, `agh_rope_side_right_<pace>` | walking the wall to a side | steps to that side, one loop two steps and 0.4 m |
| `agh_rope_up_turned_<pace>`, `agh_rope_down_turned_<pace>`, `agh_rope_side_left_turned_<pace>`, `agh_rope_side_right_turned_<pace>` | the same, turned more than 5.5° from facing the wall, until back within 4.5° of it | the same walks, with a row for each turn ("The turn on the wall", below) |
| `agh_rope_side` | held still to the side against gravity, the key still down | the same as holding still, with the stamina of walking the wall |
| `agh_rope_slide`, `agh_rope_swing_slide` | sliding, with a wall at the feet and with none (CLB-01) | a fast-roper's slide (`research/15-real-rope-positions.md`): upright, leant back 8° from the rope, the legs together below the hip and the rope running between the boots, their soles turned in on it, off the face; one pose, `agh_rope_slide.rtm`, made by `tools/make_anims.py` (`slide` and `clamp` in `tools/anim_poses.py`), the same for every turn, so both states play it |
| `agh_rope_push` | pushing off, out and back | the legs straight out at the wall |
| `agh_rope_motor`, `agh_rope_swing_climb_gun` | going up or down by the grapple gun's motor, the gun in hand, with a wall at the feet and with none (GUN-07) | sat in the harness as a powered ascender's rider sits (`research/15-real-rope-positions.md`): leant back 14° from the rope, the knees bent and the lower legs hanging, the feet together either side of the rope below the seat, off the face, the gun up in both hands; one pose, `agh_rope_motor.rtm`, made by `tools/make_anims.py` (`motor` in `tools/anim_poses.py`), the same for every turn, so both states play it, with the game's `stamina` value 0 |
| `agh_rope_over`, `agh_rope_over_rfl` | climbing over, 1.2 s | the hands onto the top, the body up past them and over the lip, the feet up the face, into a crouch; the rifle slung |
| `agh_rope_rfl_pst`, `agh_rope_rfl_pst_end`, `agh_rope_pst_rfl`, `agh_rope_pst_rfl_end` | switching between rifle and sidearm | the rifle to the back and the right hand to the holster, then the sidearm up; and back |

Every state of the climber's comes in three kinds, by the weapon in hand, with the weapon in its name before the pace: `agh_rope_up_100` with none, the arms at the sides and the rifle slung; `agh_rope_up_rfl_100` with the rifle up in both hands; `agh_rope_up_pst_100` with the sidearm up in both hands and the rifle slung; turned from the wall `agh_rope_up_turned_100`, `agh_rope_up_rfl_turned_100` and `agh_rope_up_pst_turned_100`. The legs are the same in all three.

A state takes the game's settings of the move it is closest to, weapon and sights among them, and none is a ladder state (`onLadder = 0`), which with a climber who hangs from nothing lets the game's scroll menu open on the rope in every state the climber can act in and offers the mod's actions, "Let go of the rope" among them (CTL-02). In every state the head follows the player's look (`head = "headDefault"`), so they look up and down and round them with the mouse climbing and sliding as well as holding still (CLB-03).

Each state carries the game's `stamina` value, by which the game drains or recovers the climber's stamina as it does in its own sprint, stand and ladder states (CLB-04): −0.5, half the sprint, in the climbing, walking-the-wall and push-off states; 1, standing still, in the holding states, the weapon states and the switches; 0 in the slide, the climb over and the line, which keep it. `docs/climbing.md`, "Stamina and load", gives the table and what ACE does with them.

## The pace of the walk

Each walk's animation is 33.25 loops long, so the `speed` of a state is its pace over 33.25: facing the wall the loop facing it over and over, `<walk>_ahead.rtm`, and turned from it a loop for every turn on the wall, below, `<walk>.rtm`. The states that climb up and down come in ten paces, `013` to `283`, the loops a second in hundredths, each the last times the square root of two: 0.125, 0.18, 0.25, 0.35, 0.5, 0.71, 1, 1.41, 2 and 2.83 loops a second. The walk to a side comes in the eight from `025` to `283`, as each state adds to what the game works out between its states as it starts; at the default sideways speed of 1.2 m/s, 0.4 m a loop, it plays `283` (CLB-11). `agh_fnc_holdAnim` takes the speed the climber climbs at, the hold's `lenRate`, or moves along the face at, and plays the pace nearest it, so the feet keep their place on the wall (CLB-01); the pace that plays is kept until another is clearly nearer. At the default climb-up speed of 0.6 m/s, unloaded, a loop a second, `agh_rope_up_100`, a fast climb; tuned slower, or slowed by load (CLB-04), a slower pace. No pace is more than a fifth off the climb's speed. `backend/anims/CLB-01-the-climb-plays-at-its-pace` holds it at four speeds.

## The turn on the wall

The climber turns up to 120° to each side with their feet on the wall (CLB-03). A slide and a climb by the motor hold the legs at the rope, off the face, so they turn as a climber hanging free does, and `agh_fnc_wallPose` draws the body out from the rope for no soles in them (`docs/climbing.md`). A turn of the unit turns the whole body, so each pose with the feet on the wall is made for every turn the climber can make: in it the wall, and with it the feet, stand where the turn leaves them, the pelvis turns 56 % of the way about the hip point, the toes roll 22 % of it on the wall, and the spine and the arms go the whole way, so the weapon points where the unit faces (`HIPS`, `TOES`, `TURN_MAX`, `turn_on_wall` in `tools/anim_poses.py`). The config value `agh_turns` of a state says how its animation is laid out:

| `agh_turns` | States | Layout |
|---|---|---|
| 0 | hanging, the slide, the motor, the climb over | one pose or loop for every turn |
| 1 | holding still, `_side`, `_push` | 50 frames: 0° to 120° every 5°, then −120° to 0°. The state's `speed` is so low that it stays where it is put |
| 2 | the walks | 25 rows of 16 frames, a row every 10°: 0° to 120°, then −120° to −10°. A row is the loop of 12 frames and 4 that run on into it |
| 3 | the weapon switches | the same 25 turns, in rows of 13 frames that play half a switch |
| 4 | the walks facing the wall | the first row's loop of 12 frames over and over, 400 frames, made from the walk with rows by `tools/anim_ahead.py` |

The first frame of each faces the wall, so a machine that does not place it, such as a dedicated server, has a whole pose.

`agh_fnc_turnPlace [move, turn, place, layout]` gives the place, 0 to 1, for a turn, and `agh_fnc_turnPose [unit, turn]` puts the unit there with the game's `switchMove [move, place, blend, false]`. A still pose is put again when the turn has moved more than 1° from the pose's (`AGH_TURN_NEAR`). A walk plays on by itself at its pace. Facing the wall, within 5.5° of it, the climber plays the walk facing the wall, which is put back only after 33 loops. Turned further, they play the walk with rows, put back a loop when its row's loop is past, and into another row, at the same step, when the climber is more than 5.5° from the row's turn; what is left is under 5.5°, which leaves a sole that stands up to 5 cm off the wall. A switch is put at the start of its row as the game goes into it, and one that has played its row is put into the next state. From the walk facing the wall to the walk with rows and back the step goes on where it was, as from one pace of the walk with rows to another; from one pace of the walk facing the wall to another the game itself goes on at the same place as it blends in (`interpolationRestart` 0), while a still pose the game blends into starts at its first frame, facing the wall (`interpolationRestart` 1).

**What other machines see of a put.** A put of the climber on their own machine, the game's `switchMove` of the unit, goes to every other machine with the engine's next update of the unit, and from that update until the one after it every other machine draws the climber falling, as the engine draws a soldier with nothing under them; the engine sends the next update only once the climber's move strays from what it sent, up to a second later on the rope and not at all at rest (`docs/milestones/m06.md`, "A watcher on a dedicated server sees the climber jump"). A put of another player's climber on a machine's own copy moves nothing, and the game's `playMoveNow` costs nothing. So the climber's machine puts the climber as seldom as it can and lets the game play the rest: a change of state that starts at the start of its animation, as every one does facing the wall, blends in with `playMoveNow`, and so does a change of pace of the walk facing the wall; the walk facing the wall goes on by itself for 33 loops; a still pose stays within 1° of the turn; and a put for a turn comes at most once in 0.15 s (`AGH_SWITCH_GAP`). Each put that is left goes through `agh_fnc_holdSwitch`, which marks the frame, and in that frame `agh_fnc_holdMove` gives the unit 1.5 m/s more upward velocity with the game's `setVelocity` (`AGH_NET_KICK`), which the engine sends on at once, so the update after follows within a few frames and other machines draw the climber some 3 cm lower for them, at most about 0.1 m. The climber's own machine puts the unit where it hangs in that frame as in every other.

Each machine with a player does this for each climber it draws: the climber's own in `agh_fnc_holdAnim`, the others in `agh_fnc_ropeDrawHeld`, from the way they see the unit face. The mod sends nothing for it (PERF-03).

## Kept to the mod

- **Nothing of the game's leads in.** No state of the game's names a rope state in its `ConnectTo` or `InterpolateTo`, no actions class of the game's names one, and the rope states have no idle variants and nothing in `connectFrom`, `interpolateFrom` or `interpolateWith`. No class of the game's is changed. So AI and the game never enter them; only the mod's `switchMove` does (PLAT-04).
- **The game's moves do not walk a climber out.** In each actions class every movement, stance, turn, ladder and weapon-on-or-off action asks for the state itself, and the adjusting, getting over, gear, map, put down and throw actions are empty. The movement keys are the mod's own on a rope (`docs/climbing.md`).
- **Every machine shows the climber's state.** The game shows a unit whose machine is another only in states its own moves lead to, and nothing of the game's leads into a rope state, so a `switchMove` on the climber's machine alone shows on no other machine. The climber's machine sends each rope state the unit reaches, once (`agh_fnc_animSend`), and the game state it leaves the rope in; the server checks the request (`agh_fnc_srvAnim`: the sender's own unit, a rope state of the mod's or one of the eight leave states), puts the unit in it there and sends it to every other machine (`agh_fnc_clAnim`), keeping the last rope state for a player who joins later while the server has the climber on the rope or the line (`spec/07-tech-stack.md`, section 6.5). The server drops the kept state whenever it frees the hold (`agh_fnc_setHolder`), however the hold ends: by a leave move, by a climb over, or by the climber going down, dying or leaving the game, which send no leave state. No machine puts a unit that is dead or down in a rope state, so a rope state still on its way when the climber goes down shows nowhere, and the climber's next hold sends its first state afresh (`agh_fnc_holdEnd`). A state put at once, as the climb over is, is sent as it is put.
- **The weapon keys do work.** Every state with the rifle or the sidearm up, moving or still, takes the settings and the actions of the game's standing rifle or pistol state for fire, sights (`enableOptics`) and the reload gestures. The rifle's states and the sidearm's are linked by the mod's switch states alone, so a switch plays in every one of them and the move goes on after it. With no weapon up the same two actions take the weapon up. The climber hangs from nothing (`spec/07-tech-stack.md`, C3), so these reach them from the player's own keys and mouse: a player held by `attachTo` does not turn, aim the weapon, use the sights or reload, and has no scroll menu (`research/05-engine-player-on-rope.md`), as Advanced Urban Rappelling, whose player hangs from nothing in states of the game's standing weapon states, shows the other way round (`research/01-advanced-grappling.md`, section 8.10). With a weapon up the game turns the unit with the mouse, and the climber's machine takes that turn as the turn about the rope; with none up it turns the climber from the mouse's aim input (`agh_fnc_ropeTurn`, `docs/climbing.md`).
- **The way out is the game's own.** A climber who goes down leaves for the game's `Unconscious`, and the rope states of one weapon blend into each other (0.1). States of different weapons have no links but through the switches and the states with no weapon up: the game works out the ways between its moves as it starts, and with a link from every state to every other that takes minutes. Leaving the rope, the climber's machine puts the unit in the game's standing or crouching state of the weapon in hand (`agh_fnc_weaponMove`).

- **The shape the game pushes off things is an unarmed man's.** Each state has the `collisionShape` of the game's man with no weapon. The shape of a man with the rifle up reaches past the muzzle, and with it the game pushed a climber with their feet on the wall 9 cm off it in every frame. The mod's keep-out holds the climber off what is round them (CLB-14).

## How the climber's machine plays them

Each frame of a hold `agh_fnc_holdAnim` works out the state from the climb state, the weapon in hand (`agh_fnc_weaponKind`), the pace of the move and whether the climber's feet are on the wall (`agh_fnc_wallPose`, `docs/climbing.md`), and keeps it in the unit's local variable `agh_anim_want`. From one rope state to another it blends with `switchMove` at the place for the climber's turn, and between the rifle's states and the sidearm's it asks with `playMoveNow`, which goes through the switch states; into the first state and the climb over it puts the state at once, and it puts any state the game has not reached within 0.6 s (`AGH_ANIM_SETTLE`) the same way. A weapon switch under way is let run.

## The skeleton

The animations move the game's man skeleton, `OFP2_ManSkeleton`, which `addons/anims/data/model.cfg` names for the binarize. The rig they are keyed on is the man of Arma 3 Tools, `FBXToRTM\Skeleton\Male\Male.p3d`, which the Arma 3 Object Builder add-on reads into a Blender armature: it is the game's man in its bind pose, the pose an animation that moves no bone leaves, its joints within 3 cm of the game's. The poses are written for a man standing on the model's origin, the soles there, the way the game stands him. The rope is tied to the left hip, and every pose on a rope puts that point 1 m straight above the origin (`HIP_UP`; `AGH_HIP_UP` in the addons), so the drawn rope meets the hip in every pose and a turn of the unit is a turn round the rope. The face the climber walks is 0.71 m in front (`WALL_F`; `AGH_HANG_OUT`). The line's pose keeps the rider's hands 0.55 m in front and 1.6 m up (`AGH_LINE_HANDS_OUT`, `AGH_LINE_HANDS_UP`; GUN-02).

The weapon-up poses take their spine, neck, head and the hands on the weapon from the game's own standing aim with the rifle and the sidearm, measured in the game with `selectionPosition` and `selectionVectorDirAndUp` on `B_Soldier_F` with an MX and a P07 (`tools/anim_game.py`), so the weapon sits in the hands and the sights line up as standing, over a pelvis leant back and legs of the mod's own. The game draws the rifle at the weapon bone whenever it is not in hand, so in every pose without the rifle up the weapon bone keeps it slung on the back at the right shoulder blade, where the game has it on a man with the sidearm up. With the sidearm in hand, every move keeps the rifle within 0.3 m of the chest, and with the rifle in hand within 0.1 m of the right hand (CLB-09, `backend/anims/CLB-09-the-weapon-is-used-while-climbing`).

The look of the poses follows Advanced Urban Rappelling's climber, which Advanced Grappling uses, studied in Blender from its animation files. None of those files is in the mod.

## Made and rebuilt

`tools/make_anims.py`, run headless by Blender (`spec/07-tech-stack.md`, section 2), makes every animation:

```
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_anims.py
```

1. It checks Blender 4.2 and the Arma 3 Object Builder add-on v2.5.1, and stops on another version.
2. It reads the man of Arma 3 Tools into a rig, keys each animation of `tools/anim_poses.py` on it, one action a frame at 30 frames a second, and saves the rig and the actions as the Blender source, `addons/anims/source/agh_anims.blend`.
3. It writes `addons/anims/data/model.cfg` and exports each action with the add-on into `addons/anims/data/<action>.rtm`; an action of one pose is a static pose.

After each export of the walks, `python tools/anim_ahead.py` writes the walks facing the wall, `addons/anims/data/<walk>_ahead.rtm`, from the walks with rows: frame for frame the first row's loop over and over, with no Blender ("The turn on the wall", above).

`hemtt build` then binarizes each `.rtm` with Arma 3 Tools; the `.blend` stays out of the PBO. Every run makes the same `.rtm` files byte for byte; Blender writes the `.blend` with other bytes each time though its content is the same, so a commit takes it only when the poses changed.

- `-- --from-blend` keys nothing and exports the actions of the `.blend` as they are, after a person has changed them in Blender; it makes the same `.rtm` files as the run that saved the `.blend`.
- `-- <action> ...` exports only those actions.
- `-- --preview <folder>` also renders each pose on the man's own body, with the rope to the hip, the face and a bar for the rifle, from five sides into the folder, and prints how far the body reaches toward the face.

A pose is a set of targets solved on the rig: the pelvis moved and turned, the spine, neck and head turned, each hand put at a point with its fingers and palm along given directions and its grip from open to closed, each foot put at a point with its toes along a direction, the knees and elbows toward a pole (`tools/anim_poses.py`, its docstring). A walk is one loop whose last frame is the first again, so the game plays it round without a jump.
