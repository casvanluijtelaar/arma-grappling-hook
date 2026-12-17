---
type: Deferred
title: Turning on the rope against a wall
description: "Letting a climber at rest against a wall turn to look and aim to either side and behind them, with no part of their drawn body in the wall; solved in M05 by the pose that hangs the climber from the rope at the hip, and by feet that stay on the wall while the body turns."
id: DEF-11
state: done
milestone: M05
generated: { by: "claude-code/backend", at: 2026-12-17T10:00:00+01:00 }
---

# Turning on the rope against a wall

## Summary

CLB-03 lets a climber turn on the rope with their own mouse, and US-008 has them aim and fire while they turn, to defend themselves on the way up. The user (`human:casvanluijtelaar`) in M05's G7, with `backend/g7/US-008-weapons-on-the-rope` in `sp-cba`, on builds whose climber held the rope in their hands:

- 2026-12-16: "when rotating, we seem to be rotating not around the center, because if I look behind me i clip into the containers".
- 2026-12-17: "I can no longer look behind me, and if I look left, i still clip into the wall. this is not the correct solution. everything else is good. lets defer the first point and move on".

## Current behaviour

The climber hangs from the rope at the hip, the pose the user asked for on 2026-12-17 (`plan/milestones/m05.md`, "G7 results"). The hip hangs 0.71 m off the wall, straight above the unit's origin, and a turn of the unit turns the body about it (`docs/climbing.md`, "Weapons on the rope"). With a wall to stand on the climber keeps their feet on it and turns up to 120° to each side, by the user's decision of 2026-12-17 (CLB-03; `plan/milestones/m05.md`, "G7 results"); off the wall they turn all the way round, their legs hanging. `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` holds the body out of the wall at each of those turns.

Measured on the drawn unit in `sp-cba` with the legs hanging from 45° on (r-20261217-094621-4): the least distance from the wall of any joint from the toes to the head, less what the body reaches round it, at rest against the wall, turned clockwise as seen from above:

| Turn | Rifle | Sidearm | Nothing in hand |
|---|---|---|---|
| 0°, the soles on the wall | −0.01 m | −0.01 m | −0.01 m |
| 30° | 0.07 m | 0.07 m | 0.07 m |
| 60° | 0.46 m | 0.46 m | 0.47 m |
| 90° | 0.61 m | 0.61 m | 0.40 m |
| 120° | 0.62 m | 0.61 m | 0.33 m |
| 150° | 0.52 m | 0.53 m | 0.35 m |
| 180° | 0.43 m | 0.44 m | 0.42 m |
| 210° | 0.30 m | 0.33 m | 0.27 m |
| 240° | 0.19 m | 0.26 m | 0.14 m |
| 270° | 0.17 m | 0.25 m | 0.14 m |
| 300° | 0.16 m | 0.16 m | 0.16 m |
| 330° | 0.00 m | 0.00 m | 0.00 m |

The rope is drawn within 0.011 m of the hip throughout.

## The gap

None of this deferral's. The measure takes the body's joints with a radius each and leaves out the hands, the weapon and what is worn on the back; a weapon pointed at the wall can go into it, as on foot. The user looked at turning on 2026-12-17 and named no part of the body in the wall (`plan/milestones/m05.md`, "G7 results").

## Options

1. **Turn about the body's own middle.** The place the climber hangs stays where it is and the body turns in place, as a standing player does, all the way round.
2. **Hang further off the wall while turned.** The climber is pushed out from the wall as they turn, against gravity, which CLB-14 forbids.
3. **Measure the drawn body in the turn's check.** It ends the clipping and still lets nobody look behind them.
4. **Leave it.** The climber pushes off to turn to what is behind.

## Recommendation

Option 1, which the pose at the hip is: the rope meets the body beside its middle, so a turn about the rope is a turn in place, and the 0.71 m the legs need to walk the wall is more than the body reaches from the hip at any turn. CLB-03 says a turn goes round the rope at the hip, against a wall as well.

## Acceptance criteria

1. At rest against a wall, holding still with the rifle, with the sidearm and with no weapon, a climber turns both ways with their own mouse as far as CLB-03 lets them and stays on the rope. Met by the mod's turn, driven by script in `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` and `US-008-2-switch-turn-aim-fire-reload`; the mouse is G7's.
2. At every 30° of that turn no drawn part of the body, from the feet to the head, lies in the wall, measured on the drawn unit; the weapon pointed at the wall is left out. Met, above: facing the wall the soles touch it to within 0.01 m.
3. Turned to the limit the climber aims, fires and reloads at what is to their side and behind it (US-008); at what is right behind them after a push off, which lets them turn on. G7 looks at it.
4. Every machine with a player draws the rope through the same hip within MP-01's bar at every turn, and a let go, a climb over and a step off from a turned climber end where they do from one facing the wall. The hip is straight above the unit whichever way it faces, so no turn moves it.
5. The user signs off turning in `backend/g7/US-008-weapons-on-the-rope`. Met on 2026-12-17 (r-20261217-190713-2): "gettimg better", with no part of the body named in the wall. The same look asks for the feet to stay on the wall through a turn that stops where a body would, which M05 built on the user's decision (`docs/milestones/m05.md`, "The feet stay on the wall").
