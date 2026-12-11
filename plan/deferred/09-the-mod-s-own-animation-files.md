---
type: Deferred
title: The mod's own animation files
description: "Making the mod's own animation files (.rtm) and their Blender sources for every rope state, which the states of addons/anims play in place of the game's own files, once Blender, the Arma 3 Object Builder add-on and Arma 3 Tools are on the machine that builds the mod."
id: DEF-09
state: open
milestone: M05
generated: { by: "claude-code/backend", at: 2026-12-11T12:00:00+01:00 }
---

# The mod's own animation files

## Summary

M05 is to replace every placeholder with the mod's own animation states, made by script from Blender sources (`plan/milestones/m05.md`, SPK-05). The machine that builds the mod has neither Blender nor the Arma 3 Object Builder add-on nor Arma 3 Tools, and a round installs nothing by itself (`docs/milestones/m05.md`, "SPK-05"). M05 therefore takes SPK-05's fallback, by the user's standing instruction of 2026-12-09 (`coordinator.md`) that a round takes the fallback that keeps the most of the spec's promise: the mod's own states, `agh_rope_*` in `addons/anims`, defined in config over the game's own animation files.

## Current behaviour

Every rope state is a state of the mod's own with an actions class of its own, so PLAT-04 holds and the game's moves cannot walk a climber out of them (`docs/animations.md`). Each plays a file of the game's:

| States | File of the game's |
|---|---|
| `agh_rope_hold`, `agh_rope_line`, `agh_rope_slide`, `agh_rope_push`, `agh_rope_swing` | `LadderCivilStatic` |
| `agh_rope_up`, `agh_rope_side` | `LadderCivilUpLoop` |
| `agh_rope_down` | `LadderCivilDownLoop` |
| `agh_rope_over` | `LadderCivilTopOff` |
| `agh_rope_*_rfl` | the `LadderRifle*` file of the same move |
| `agh_rope_rfl`, `agh_rope_pst` | `AmovPercMstpSrasWrflDnon`, `AmovPercMstpSrasWpstDnon` |
| the weapon switches | the game's standing switch moves between rifle and pistol |

So a climber holding still has the rifle or the sidearm up in the game's standing pose, with both hands on the weapon and the rope drawn 0.55 m in front of the body; climbing, sliding, walking the wall and pushing off look like a ladder climb; the climb over is the ladder's step off the top, held as the mod moves the climber over the lip.

## The gap

- No `.rtm` of the mod's own, and no Blender source for one in `addons/anims`; `tools/` cannot rebuild an animation (M05's second exit criterion).
- The look does not improve on the placeholders: no one-handed hold on the rope with the sidearm in the other hand, no slide, wall walk, push off or swing pose of its own, no climb over that ends in a crouch by itself.
- With a weapon up the game's standing pose draws the body on the unit's origin, 0.55 m behind the hands' line the climbing pose draws it on. A climber who lets go with a weapon up is put toward the hands' line as one who climbs is (CLB-02, US-070), so a watcher sees the body move up to 0.55 m toward the face as the let go starts.

## Options

1. **Blender, the add-on and Arma 3 Tools, as `spec/07-tech-stack.md`, section 2, names them.** The user installs Blender 4.2 LTS, the Arma 3 Object Builder add-on v2.5.1 into it, and Arma 3 Tools (Steam app 233800, which needs a person to accept its license in Steam). A round then writes `tools/` scripts that build each pose on the game's man skeleton, `OFP2_ManSkeleton`, in Blender headless, export the `.rtm` with the add-on and binarize it with HEMTT, as SPK-05's run says, and points each state's `file` at the mod's own.
2. **The ArmaRig and Armatoolbox route** the research names (`research/05-engine-player-on-rope.md`, section 3): the same, with the older add-ons, which also need Blender.
3. **Leave the placeholders.** PLAT-04 and US-008 hold as they are; release 0.1.0 ships the game's files in the mod's states, which ORD-08 does not allow.

## Recommendation

Option 1, before M06 cuts release 0.1.0. The user installs Blender 4.2 LTS from blender.org, the Arma 3 Object Builder add-on v2.5.1 from its GitHub release into Blender's add-ons, and Arma 3 Tools from Steam's Tools library, opens Arma 3 Tools once to accept its license, and tells the coordinator. Nothing in the states' names, their actions or the climber's script changes: only each state's `file`, and the hands' offset of the weapon-up states, which the mod's own weapon-up poses draw on the hands' line as the climbing pose does.

## Acceptance criteria

1. `addons/anims` holds one `.rtm` of the mod's own for each rope state and its Blender source, and one run of a script in `tools/` rebuilds every `.rtm` from its source to the same file.
2. Each `agh_rope_*` state's `file` is the mod's own; `backend/anims/PLAT-04-own-states` passes, and no machine's log names a skeleton, bone or animation error.
3. Holding still with the sidearm up, one hand is on the rope; with a weapon up the body is drawn on the hands' line.
4. Every backend check of M00 to M05 and the acceptance suite of M05 pass with the new files.
5. The user signs off M05's G7 with them.
