---
type: Finding
title: "M06-011 At the rope's foot a low top is not offered where the edge drop allows it"
description: "With the edge drop set to 0.5 m, a climber whose feet are 0 to 0.4 m above the ground is not offered climb over onto a 1 m high top 0.7 m beside them, which is offered from 0.6 m up; at the default drop of 1.5 m no such top counts as an edge."
id: M06-011
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m06/CLB-15-a-low-top-is-offered-from-the-rope-s-foot]
stories: [US-071]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T07:50:00+01:00, note: "The look for a top goes on across a level floor to a top that rises from it, and gives up at once only where the edge drop leaves no top in reach; it looks past people and weapons lying there, and offers no lip whose drop is less than the setting. backend/climb/CLB-15-a-low-top-is-found-from-the-rope-s-foot holds it and fails without it. The named check passes, 2 of 2 in r-20261227-063308-19. docs/climbing.md, Climbing over and stepping off, says when nothing is offered at once." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T09:10:00+01:00 }
---

# M06-011 At the rope's foot a low top is not offered where the edge drop allows it

## The promise

CLB-15: climb over "is offered while the player's own machine finds such a top in reach", a top "with the top, the drop and the host of the edge check (ROPE-03, parts 1 to 3)", at a lip "within 1.0 m across the ground of the climber's feet, from 0.5 m below to 1.0 m above them" (`spec/04-functional-requirements.md`, section 1, "Reach to step off"). ROPE-03, part 2, has the drop clear "within the drop setting below the lip", and section 1 lets an admin set that drop, `agh_edgeDrop`, from 0.5 to 5 m.

`docs/climbing.md`, "Climbing over and stepping off", says otherwise: "a climber over a floor that runs on level around their feet [...] is offered nothing at once", since every look out "would [...] find no drop". That holds at the default drop of 1.5 m, where a lip 1.0 m above the feet and a floor under them leave none. It does not hold at a drop of 1.0 m or less.

## What the mod does

In `sp-cba`, on the mod of `main` at `2b40081`, with `agh_edgeDrop` set to 0.5 m, two 1 m cubes stand on the ground beside a rope, their near side 0.7 m to p1's right. p1 gets on at the foot and climbs, stopping at each height:

| p1's feet above the ground | The lip above the feet | Climb over offered |
|---|---|---|
| 0.02 m | 0.98 m | no |
| 0.22 m | 0.78 m | no |
| 0.42 m | 0.58 m | no |
| 0.62 m | 0.38 m | yes |

The same in the three executions of `r-20261227-060417-12`, and with the drop set to 0.8 m in `r-20261227-060250-11`.

Whether the mod before M06-004's answer offered it was not looked at.

## What it costs the player

On a server whose admin lets low tops count as edges, a climber near the foot of a rope, or over a level roof or floor, presses climb over beside a low wall or crate and nothing happens until they climb half a metre. At the default setting nobody meets it.

## The check

`acceptance/m06/CLB-15-a-low-top-is-offered-from-the-rope-s-foot` fails with "climb over is offered with the feet 0, 0.2 and 0.4 m up", 3 of 3, and its control, the feet 0.6 m up, holds.

## The verify of the answer, 2026-12-27

On the mod of `main` at `5f45933`, in `sp-cba`, the check passes 4 of 4 (`r-20261227-075551-1`, `r-20261227-075900-2`). With the edge drop at 0.5 m climb over is offered with the feet 0.02, 0.21, 0.41 and 0.61 m above the ground. The check also climbs at the default drop of 1.5 m, where the 1 m high top is no edge, and it is offered at none of those heights. `acceptance/m02/US-071-step-off-onto-a-ledge-beside-the-rope` passes 2 of 2 (`r-20261227-075900-2`).

`docs/climbing.md`, "Climbing over and stepping off", has nothing offered at once only where the drop leaves no top in reach, which agrees with CLB-15 and ROPE-03, part 2. Closed.

What the look costs at that low drop among many ropes is [M06-012](012-with-a-low-edge-drop-the-look-for-a-top-at-the-rope-s-foot-takes-over-6-ms-among-20-ropes.md).
