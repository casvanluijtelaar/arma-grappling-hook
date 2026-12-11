---
type: Documentation
title: The animation states
description: "Which animation states of the mod's own a climber on a rope is in, what each plays, how the game's moves are kept out of them and the climber's weapon keys let in, how the climber's machine picks one each frame, and how they are made and rebuilt."
---

# The animation states

`addons/anims` adds the states a climber on a rope or a line is in (CLB-03, CLB-09, PLAT-04). How the climber's machine picks one is in `docs/climbing.md`, "Weapons on the rope".

## The states

Each is a new state of `CfgMovesMaleSdr`, named `agh_rope_*`, with an actions class of its own of the same name and `_actions`. Each plays a file of the game's own until the mod's own files are made (DEF-09, `plan/deferred/09-the-mod-s-own-animation-files.md`):

| State | Climber | Plays the game's |
|---|---|---|
| `agh_rope_hold` | holding, at the top or the end, no weapon up | `LadderCivilStatic` |
| `agh_rope_swing` | the same, swinging | `LadderCivilStatic` |
| `agh_rope_line` | on the grapple gun's line, still | `LadderCivilStatic` |
| `agh_rope_up`, `agh_rope_down` | climbing, and riding the line | `LadderCivilUpLoop`, `LadderCivilDownLoop` |
| `agh_rope_slide`, `agh_rope_push` | sliding, pushing off | `LadderCivilStatic` |
| `agh_rope_side` | walking the wall | `LadderCivilUpLoop` at 0.7 of its speed |
| `agh_rope_over` | climbing over, 1.2 s | `LadderCivilTopOff`, played over 1.2 s |
| `agh_rope_up_rfl` and the other `_rfl` of the moves above | the same, the rifle slung | the `LadderRifle*` file of the same move |
| `agh_rope_rfl` | holding still with the rifle up | `AmovPercMstpSrasWrflDnon`, standing, rifle raised |
| `agh_rope_pst` | holding still with the sidearm up | `AmovPercMstpSrasWpstDnon`, standing, pistol raised |
| `agh_rope_rfl_pst`, `agh_rope_rfl_pst_end`, `agh_rope_pst_rfl`, `agh_rope_pst_rfl_end` | switching between rifle and sidearm | the game's standing switch moves between them |

## Kept to the mod

- **Nothing of the game's leads in.** No state of the game's names a rope state in its `ConnectTo` or `InterpolateTo`, no actions class of the game's names one, and the rope states have no idle variants and nothing in `connectFrom`, `interpolateFrom` or `interpolateWith`. No class of the game's is changed. So AI and the game never enter them; only the climber's machine does, with `switchMove` and `playMoveNow` (PLAT-04).
- **The game's moves do not walk a climber out.** In each actions class every movement, stance, turn, ladder and weapon-on-or-off action asks for the state itself, and the adjusting, getting over, gear, map, put down and throw actions are empty. The movement keys are the mod's own on a rope (`docs/climbing.md`).
- **The weapon keys do work.** `agh_rope_rfl` and `agh_rope_pst` take the actions of the game's standing rifle and pistol states for fire, sights (`enableOptics`) and the reload gestures, and the primary-weapon and handgun actions go through the mod's switch states. In `agh_rope_hold` the same two actions take the weapon up. A state of the game's own does not let a climber held by `attachTo` turn, use the sights or reload (`research/05-engine-player-on-rope.md`); the mod turns the climber itself (`agh_fnc_ropeTurn`).
- **The way out is the game's own.** A climber who goes down leaves for the game's `Unconscious`, and the rope states blend into each other (0.1). Leaving the rope, the climber's machine puts the unit in the game's standing or crouching state of the weapon in hand (`agh_fnc_weaponMove`).

## How the climber's machine plays them

Each frame of a hold `agh_fnc_holdAnim` works out the state from the climb state, the weapon in hand (`agh_fnc_weaponKind`) and whether the climber swings, and keeps it in the unit's local variable `agh_anim_want`. From one rope state to another it blends with `playMoveNow`; into the first state and the climb over it puts the state at once with `switchMove`, and it puts any state the game has not reached within 0.6 s (`AGH_ANIM_SETTLE`) the same way. A weapon switch under way is let run. Both commands run where the unit is local, and every machine sees the state.

## Made and rebuilt

There is nothing to rebuild while the states play the game's files: `addons/anims/config.cpp` is the whole of them, and `hemtt build --no-bin` packs it as any config (`docs/building.md`). The mod's own `.rtm` files, their Blender sources and the script in `tools/` that rebuilds them wait on Blender, the Arma 3 Object Builder add-on and Arma 3 Tools on the machine (DEF-09).
