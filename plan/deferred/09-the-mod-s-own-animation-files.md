---
type: Deferred
title: The mod's own animation files
description: "Making the mod's own animation files (.rtm) and their Blender sources for every rope state, which the states of addons/anims play in place of the game's own files; taken back into M05 once Blender, the Arma 3 Object Builder add-on and Arma 3 Tools were on the machine that builds the mod, and done there."
id: DEF-09
state: done
milestone: M05
generated: { by: "claude-code/backend", at: 2026-12-11T12:00:00+01:00 }
---

# The mod's own animation files

## Summary

M05 replaces every placeholder with the mod's own animation states, made by script from Blender sources (`plan/milestones/m05.md`, SPK-05). The first M05 round found neither Blender nor the Arma 3 Object Builder add-on nor Arma 3 Tools on the machine, so the states played the game's own animation files and this deferral held the gap. The user installed the three on 2026-12-15 (`spec/07-tech-stack.md`, section 2), and M05 took the work back and did it (`docs/milestones/m05.md`).

## Current behaviour

Every `agh_rope_*` state plays an animation of the mod's own, `addons/anims/data/*.rtm`, binarized by the build. `tools/make_anims.py` keys every pose on the man of Arma 3 Tools in Blender headless, saves them as `addons/anims/source/agh_anims.blend` and exports each with the add-on; every run makes the same `.rtm` files (`docs/animations.md`). Holding still with the sidearm up, the left hand holds the rope; the climb plays at its pace (CLB-01).

## The gap

None left of this deferral's. With a weapon up the body is drawn 0.1 m in front of the unit's origin, not on the hands' line 0.33 m in front where the climbing pose draws it: drawn there, the hands on the rifle would reach 0.24 m into a face the climber hangs against facing it, which the keep-out of CLB-14 holds 0.3 m off the hands' line. So a let go with a weapon up moves the drawn body 0.23 m toward the face, against the 0.55 m the game's standing pose moved it; how watchers see a let go is DEF-08's.

## Options

1. **Blender, the add-on and Arma 3 Tools, as `spec/07-tech-stack.md`, section 2, names them**, taken.
2. **The ArmaRig and Armatoolbox route** the research names (`research/05-engine-player-on-rope.md`, section 3).
3. **Leave the placeholders**, which ORD-08 does not allow.

## Recommendation

Option 1, done in M05.

## Acceptance criteria

1. `addons/anims` holds one `.rtm` of the mod's own for each rope state and its Blender source, and one run of a script in `tools/` rebuilds every `.rtm` from its source to the same file. Met: 21 animations, the same bytes from the poses and from the `.blend`.
2. Each `agh_rope_*` state's `file` is the mod's own; `backend/anims/PLAT-04-own-states` passes, and no machine's log names a skeleton, bone or animation error. Met (`docs/milestones/m05.md`).
3. Holding still with the sidearm up, one hand is on the rope; with a weapon up the body is drawn on the hands' line. The first met; the second to within 0.23 m, as "The gap" says.
4. Every backend check of M00 to M05 and the acceptance suite of M05 pass with the new files. The backend checks: `docs/milestones/m05.md`; the acceptance suite is the test developer's G6.
5. The user signs off M05's G7 with them.
