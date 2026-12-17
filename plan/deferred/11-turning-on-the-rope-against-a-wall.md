---
type: Deferred
title: Turning on the rope against a wall
description: "Letting a climber at rest against a wall turn all the way round, to look and aim behind them and to either side, with no part of their drawn body in the wall; the mod stops the turn side on to the wall, and to the left the body still goes into it."
id: DEF-11
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-17T10:00:00+01:00 }
---

# Turning on the rope against a wall

## Summary

CLB-03 lets a climber turn on the rope with their own mouse, and US-008 has them aim and fire while they turn, to defend themselves on the way up. At rest against a wall they cannot turn to what is behind them, and when they turn left their body goes into the wall. The user (`human:casvanluijtelaar`) in M05's G7, with `backend/g7/US-008-weapons-on-the-rope` in `sp-cba`:

- 2026-12-16: "when rotating, we seem to be rotating not around the center, because if I look behind me i clip into the containers".
- 2026-12-17, on the build below: "I can no longer look behind me, and if I look left, i still clip into the wall. this is not the correct solution. everything else is good. lets defer the first point and move on".

## Current behaviour

- The climber turns about the rope in their hands. The hands' line hangs 0.31 m off the wall and the unit's origin is 0.55 m behind it, so a turn swings the origin round the rope (`docs/climbing.md`, "Weapons on the rope").
- A turn is taken only while the line from the hands back to the unit's origin, at the feet, the hips and the hands, keeps the keep-out of 0.3 m to every surface (`agh_fnc_ropeTurn`). At rest against a wall that stops the turn side on to it, 90° to each side. Swung clear of the wall the climber turns all the way round.
- With a weapon up the body is not drawn on that line. The holding poses hang it 0.30 m to the right of that line and 0.20 m behind the unit's origin, so the weapon points clear of the rope (`tools/anim_poses.py`, `WEAPON_SHIFT`). Turned left, side on to the wall, the climber's right is the wall's side, so the middle of the body is drawn about 0.01 m off the wall and its right half in it. Turned right, it is drawn about 0.6 m off. These distances are worked out from the pose's values, not measured in the game; they fit what the user saw.
- `backend/climb/US-008-2-switch-turn-aim-fire-reload` holds the stop side on to the wall and the line's distance to it, so it passes while the drawn body is in the wall.

## The gap

- **CLB-03** says a climber turns as standing still allows, follows Advanced Urban Rappelling, whose player turns freely by their own mouse (`research/01-advanced-grappling.md`, section 8.10), and also that a turn goes round the rope in the hands and stops where the body would come closer than the keep-out. At rest against a wall the second part takes the first away: the user wants to look behind them.
- **CLB-14** keeps the climber's body 0.3 m off a surface. The drawn body is inside the wall at a turn the mod takes.
- `docs/climbing.md` names both limits under "Not built yet".

## Options

1. **Turn about the body's own middle.** The place the climber hangs stays where it is and the body turns in place, as a standing player does, all the way round. With a weapon up the middle of the body hangs about 1.06 m off the wall facing it, and half a soldier's width is about 0.3 m, so it has room at every turn, by the pose's values. With no weapon the body hangs nearer the rope, and how much room it has is to be measured. The rope then stays where it hangs and does not follow the hands round, so turned away the climber has the rope at their side or back. The hands other machines draw the rope through, taken from the way the holder faces (`agh_fnc_ropeHands`), must come from the hang point instead (MP-01), and the keep-out, the step off and the let go must measure from it.
2. **Hang further off the wall while turned.** The turn stays about the rope, and the climber is pushed out from the wall as they turn, to about 1.35 m facing away with a weapon up, by the same values. The rope stays in their hands, but it slants, gravity pulls them back against the push, and a turn of the mouse moves the climber through the air, which CLB-14 forbids: nothing but gravity, the damping and the climber's own moves changes the swing.
3. **Measure the drawn body in the turn's check.** The check counts the body where the pose draws it. It ends the clipping, but stops the turn left well before side on and still lets nobody look behind them.
4. **Leave it.** The climber defends to the front and the sides, and pushes off to turn to what is behind.

## Recommendation

Option 1. It is the one that gives what the user asked for in both looks, a turn round the centre and a look behind, it is what Advanced Urban Rappelling's player does, and it makes the turn's check at rest against a wall unneeded. It changes CLB-03's "round the rope in their hands", so the user agrees that text first. Before the build, one test in `sp-cba` measures the drawn body's points against the wall at every 30° with the rifle, the sidearm and no weapon.

This item is looked at again once the climber hangs from the rope at the hip and climbs by walking against the wall, the poses the user asked for on 2026-12-17 (`plan/milestones/m05.md`, "G7 results"). Those poses change how far the body hangs from the wall and where it hangs beside the rope, so the distances above, the room each option has and the choice between them are worked out again from the new poses.

## Acceptance criteria

1. At rest against a wall, holding still with the rifle, with the sidearm and with no weapon, a climber turns all the way round both ways with their own mouse and stays on the rope.
2. At every 30° of that turn no drawn part of the body, from the feet to the head, lies in the wall, measured on the drawn unit and not on the line from the hands to the origin; the weapon pointed at the wall is left out.
3. Facing away from the wall the climber aims, fires and reloads at a target behind where they hung (US-008).
4. Every machine with a player draws the rope through the same hands within MP-01's bar at every turn, and a let go, a climb over and a step off from a turned climber end where they do from one facing the wall.
5. The user signs off turning in `backend/g7/US-008-weapons-on-the-rope`.
