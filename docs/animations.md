---
type: Documentation
title: The animation states
description: "Which animation states of the mod's own a climber on a rope is in, what each plays, how the game's moves are kept out of them and the climber's weapon keys let in, how the climber's machine picks one each frame and paces the climb, and how the animations are made from their Blender source and rebuilt."
---

# The animation states

`addons/anims` adds the states a climber on a rope or a line is in (CLB-01, CLB-03, CLB-09, PLAT-04). How the climber's machine picks one is in `docs/climbing.md`, "Weapons on the rope".

## The states

Each is a new state of `CfgMovesMaleSdr`, named `agh_rope_*`, with an actions class of its own of the same name and `_actions`, and plays an animation of the mod's own, `addons/anims/data/<animation>.rtm`, binarized by the build:

| State | Climber | Animation |
|---|---|---|
| `agh_rope_hold` | holding, at the top or the end, no weapon up | both hands on the rope, the right above the left, the feet locked on it |
| `agh_rope_swing` | the same, swinging | both hands on the rope, the legs loose under the body, swaying; a 2 s loop |
| `agh_rope_line` | on the grapple gun's line, still or carried by its motor | both hands close together over the head, the legs hanging |
| `agh_rope_up_<pace>`, `agh_rope_down_<pace>` | climbing up, climbing down | hand over hand, each hand pulling 0.3 m while the other reaches past it, the feet clamping and pushing, then coming up under the body; one loop is 0.6 m of rope (`agh_rope_up`, `agh_rope_down`, the up loop played backwards) |
| `agh_rope_slide` | sliding | both hands loose round the rope, the feet clamped, leaning back |
| `agh_rope_side` | walking the wall | leaning back on the rope, the feet out toward the face, a step a foot each 0.6 s |
| `agh_rope_push` | pushing off | the legs out toward the face, the body back on the rope |
| `agh_rope_over` | climbing over, 1.2 s | the hands onto the top, the body up past them and over the lip, the feet up the face, into a crouch |
| `agh_rope_up_rfl_<pace>` and the other `_rfl` of the moves above | the same, the rifle in hand | the same, the rifle slung across the back |
| `agh_rope_rfl` | holding still with the rifle up | the upper body of the game's standing aim with the rifle, hanging off to the right of the rope with the rope at the left shoulder, the feet locked on it |
| `agh_rope_pst` | holding still with the sidearm up | the sidearm in the right hand, the left hand on the rope, the rifle slung |
| `agh_rope_rfl_pst`, `agh_rope_rfl_pst_end`, `agh_rope_pst_rfl`, `agh_rope_pst_rfl_end` | switching between rifle and sidearm | the rifle to the back and the right hand to the holster, then the sidearm up; and back |

A state takes the game's settings of the move it is closest to, weapon and sights among them, and none is a ladder state (`onLadder = 0`), which with a climber who hangs from nothing lets the game's scroll menu open on the rope in every state the climber can act in and offers the mod's actions, "Let go of the rope" among them (CTL-02). In every state the head follows the player's look (`head = "headDefault"`), so they look up and down and round them with the mouse climbing and sliding as well as holding still (CLB-03).

Each state carries the game's `stamina` value, by which the game drains or recovers the climber's stamina as it does in its own sprint, stand and ladder states (CLB-04): −0.5, half the sprint, in the climbing, walking-the-wall and push-off states; 1, standing still, in the holding states, the weapon states and the switches; 0 in the slide, the climb over and the line, which keep it. `docs/climbing.md`, "Stamina and load", gives the table and what ACE does with them.

## The pace of the climb

The climbing states come in ten paces, `013` to `283`, the loops a second in hundredths, each the last times the square root of two: 0.125, 0.18, 0.25, 0.35, 0.5, 0.71, 1, 1.41, 2 and 2.83 loops a second. Climbing, `agh_fnc_holdAnim` takes the speed the rope runs through the climber's hands, the hold's `lenRate`, and plays the pace nearest it, so the hands and feet keep up with the rope (CLB-01): at the default climb-up speed of 0.6 m/s, unloaded, a loop a second, `agh_rope_up_100`, a fast climb; tuned slower, or slowed by load (CLB-04), a slower pace. No pace is more than a fifth off the climb's speed. `backend/anims/CLB-01-the-climb-plays-at-its-pace` holds it at four speeds.

## Kept to the mod

- **Nothing of the game's leads in.** No state of the game's names a rope state in its `ConnectTo` or `InterpolateTo`, no actions class of the game's names one, and the rope states have no idle variants and nothing in `connectFrom`, `interpolateFrom` or `interpolateWith`. No class of the game's is changed. So AI and the game never enter them; only the climber's machine does, with `switchMove` and `playMoveNow` (PLAT-04).
- **The game's moves do not walk a climber out.** In each actions class every movement, stance, turn, ladder and weapon-on-or-off action asks for the state itself, and the adjusting, getting over, gear, map, put down and throw actions are empty. The movement keys are the mod's own on a rope (`docs/climbing.md`).
- **Every machine shows the climber's state.** The game shows a unit whose machine is another only in states its own moves lead to, and nothing of the game's leads into a rope state, so a `switchMove` or `playMoveNow` on the climber's machine alone shows on no other machine. The climber's machine sends each rope state the unit reaches, once (`agh_fnc_animSend`), and the game state it leaves the rope in; the server checks the request (`agh_fnc_srvAnim`: the sender's own unit, a rope state of the mod's or one of the eight leave states), puts the unit in it there and sends it to every other machine (`agh_fnc_clAnim`), keeping the last rope state for a player who joins later while the server has the climber on the rope or the line (`spec/07-tech-stack.md`, section 6.5). The server drops the kept state whenever it frees the hold (`agh_fnc_setHolder`), however the hold ends: by a leave move, by a climb over, or by the climber going down, dying or leaving the game, which send no leave state. No machine puts a unit that is dead or down in a rope state, so a rope state still on its way when the climber goes down shows nowhere, and the climber's next hold sends its first state afresh (`agh_fnc_holdEnd`). A state put at once, as the climb over is, is sent as it is put.
- **The weapon keys do work.** `agh_rope_rfl` and `agh_rope_pst` take the actions of the game's standing rifle and pistol states for fire, sights (`enableOptics`) and the reload gestures, and the primary-weapon and handgun actions go through the mod's switch states. In `agh_rope_hold` the same two actions take the weapon up. `agh_rope_pst` turns off the left hand's hold on the weapon, which is on the rope. The climber hangs from nothing (`spec/07-tech-stack.md`, C3), so these reach them from the player's own keys and mouse: a player held by `attachTo` does not turn, aim the weapon, use the sights or reload, and has no scroll menu (`research/05-engine-player-on-rope.md`), as Advanced Urban Rappelling, whose player hangs from nothing in states of the game's standing weapon states, shows the other way round (`research/01-advanced-grappling.md`, section 8.10). With a weapon up the game turns the unit with the mouse, and the climber's machine takes that turn as the turn about the rope; in the moving states it turns the climber from the mouse's aim input (`agh_fnc_ropeTurn`, `docs/climbing.md`).
- **The way out is the game's own.** A climber who goes down leaves for the game's `Unconscious`, and the rope states blend into each other (0.1). Leaving the rope, the climber's machine puts the unit in the game's standing or crouching state of the weapon in hand (`agh_fnc_weaponMove`).

## How the climber's machine plays them

Each frame of a hold `agh_fnc_holdAnim` works out the state from the climb state, the weapon in hand (`agh_fnc_weaponKind`), the climb's pace and whether the climber swings, and keeps it in the unit's local variable `agh_anim_want`. From one rope state to another it blends with `playMoveNow`; into the first state and the climb over it puts the state at once with `switchMove`, and it puts any state the game has not reached within 0.6 s (`AGH_ANIM_SETTLE`) the same way. A weapon switch under way is let run. Both commands run where the unit is local, and every machine sees the state.

## The skeleton

The animations move the game's man skeleton, `OFP2_ManSkeleton`, which `addons/anims/data/model.cfg` names for the binarize. The rig they are keyed on is the man of Arma 3 Tools, `FBXToRTM\Skeleton\Male\Male.p3d`, which the Arma 3 Object Builder add-on reads into a Blender armature: it is the game's man in its bind pose, the pose an animation that moves no bone leaves, its joints within 3 cm of the game's. The poses are written for a man standing on the model's origin, the soles there and the pelvis 1 m above, the way the game stands him, with the rope 0.55 m in front (`AGH_ROPE_HANDS_OUT`) and a face the climber walks 0.85 m in front.

The weapon-up poses take their pelvis, spine, neck, head and the rifle's hands from the game's own standing aim with the rifle and the sidearm, measured in the game with `selectionPosition` and `selectionVectorDirAndUp` on `B_Soldier_F` with an MX and a P07 (`tools/anim_game.py`), so the weapon sits in the hands and the sights line up as standing, the body moved 0.2 m back and 0.3 m right so the hands on the weapon are on the hands' line; the slung rifle sits on the back as on the game's ladder. The game draws the rifle at the weapon bone whenever it is not in hand, so in every pose without a weapon up, which a climber with the sidearm, a launcher or nothing in hand plays too, the weapon bone keeps the rifle slung the same way; the sidearm those states draw in its holster (`showHandGun = 0`). With the sidearm in hand, climbing keeps the rifle within 0.3 m of the chest (CLB-09, `backend/anims/CLB-09-the-weapon-stays-on-the-body-climbing`).

## Made and rebuilt

`tools/make_anims.py`, run headless by Blender (`spec/07-tech-stack.md`, section 2), makes every animation:

```
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_anims.py
```

1. It checks Blender 4.2 and the Arma 3 Object Builder add-on v2.5.1, and stops on another version.
2. It reads the man of Arma 3 Tools into a rig, keys each animation of `tools/anim_poses.py` on it, one action a frame at 30 frames a second, and saves the rig and the actions as the Blender source, `addons/anims/source/agh_anims.blend`.
3. It writes `addons/anims/data/model.cfg` and exports each action with the add-on into `addons/anims/data/<action>.rtm`; an action of one pose is a static pose.

`hemtt build` then binarizes each `.rtm` with Arma 3 Tools; the `.blend` stays out of the PBO. Every run makes the same `.rtm` files byte for byte; Blender writes the `.blend` with other bytes each time though its content is the same, so a commit takes it only when the poses changed.

- `-- --from-blend` keys nothing and exports the actions of the `.blend` as they are, after a person has changed them in Blender; it makes the same `.rtm` files as the run that saved the `.blend`.
- `-- <action> ...` exports only those actions.
- `-- --preview <folder>` also renders each pose on the man's own body, with the rope and the face, from four sides into the folder.

A pose is a set of targets solved on the rig: the pelvis moved and turned, the spine, neck and head turned, each hand put at a point with its fingers and palm along given directions and its grip from open to closed round the rope, each foot put at a point with its toes along a direction, the knees and elbows toward a pole (`tools/anim_poses.py`, its docstring). The climb up is one loop of 31 frames, its last the first again, so the game plays it round without a jump.
