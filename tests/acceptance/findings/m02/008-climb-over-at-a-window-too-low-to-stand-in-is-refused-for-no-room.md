---
type: Finding
title: "M02-008 Climb over at a window too low to stand in is refused for no room"
description: "Hanging with the feet at the sill of a window 1.4 m high, a climber offered climb over who presses it is refused with no room and stays on the rope, though the room to climb over, 1.0 m high from 0.15 m above the sill, fits in the window."
id: M02-008
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-070-4-climb-in-at-a-window-too-low-to-stand]
stories: [US-070, US-071]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T04:30:00+01:00
    note: "In singleplayer the room check's rays met the drawn rope the climber hangs on. At a sill below the anchor the room's box starts 0.32 m out from the face, so the rope runs down through its front. The room check's rays now pass through any rope (docs/climbing.md, \"Climbing over and stepping off\"). The finding's check passed in sp-cba (r-20261211-025719-4, r-20261211-031956-15) and in sp-cba-ace (r-20261211-035830-22). Test backend/climb/CLB-15-the-held-rope-leaves-the-room-clear."
verified:
  - by: claude-code/tester
    at: 2026-12-11T09:05:00+01:00
---

# M02-008 Climb over at a window too low to stand in is refused for no room

## The promise

US-070 criterion 4: "Given a window smaller than my body, the wall around it stops me; when my feet reach its sill and there is room behind it, climb over steps me in through it, crouched on the sill (US-071)." CLB-15 (`spec/04-functional-requirements.md`): a player whose feet reach "a window sill" can climb over onto it; the server "runs the room check above that lip (CLB-08). With room, the player goes over that lip as at the anchor and ends crouched on the top". The room to climb over is 1.0 m high, 0.8 m deep and 0.6 m wide by default (section 1), sized to the crouching end pose, and `docs/climbing.md`, "Climbing over and stepping off", puts its box "from 0.1 m in front of the lip back `agh_roomDepth`, from 0.15 m above the lip to `agh_roomHeight`".

## What the mod does

In `sp-cba`, at [190, 140] two VR blocks (`Land_VR_Block_04_F`) stand one above the other with their south faces one plane, y = 134.75, leaving a window 1.4 m high and 10.5 m wide whose sill, the lower block's top, is 9 m above the ground, with the upper block's whole depth of room behind it. The room box, 1.15 m from the sill up, 0.8 m deep and 0.6 m wide, fits in it with 0.25 m to spare above. p1 places the long hook on the upper block's lip, gets on at the top and climbs down. Climb over is offered as its feet near the sill, at [190, 133.89, 13.65 to 13.77], 0.23 to 0.35 m below it. p1 presses climb over (`agh_climbOver`): `agh_refused` is raised on p1 with `noRoom`, p1 stays `HOLDING` on the rope, and climb over is still offered.

| Run | Check | feet when offered | after the press |
|---|---|---|---|
| `r-20261211-022531-2` | `acceptance/m02/US-070-swing-in-through-an-opening` (three repeats), its window step | | `HOLDING` after 10 s, three times |
| `r-20261211-022856-3` | the same, its window step | [190, 133.89, 13.77] | `HOLDING`, still offered, `agh_refused [p1, "noRoom"]` |
| `r-20261211-023551-4` | `acceptance/m02/US-070-4-climb-in-at-a-window-too-low-to-stand` | [190, 133.89, 13.65] | `HOLDING`, still offered, `agh_refused [p1, "noRoom"]` |
| `r-20261211-023857-5` (`sp-cba-ace`) | the same | | `HOLDING` |

The same window step passed at the verify round before M02-005 to M02-007 were answered.

## What it costs the player

A player who climbs down to a window to get in through it is told there is no room and stays hanging outside, though the window is big enough to crouch in. The window, the most common way into a building from its side, is closed to a climber, and the player sees a "no room" hint that contradicts what they see.

## The checks

`acceptance/m02/US-070-4-climb-in-at-a-window-too-low-to-stand`, tagged `M02-008`, in `sp-*` and `dedicated-hc-*`: it fails with "p1 is over", and its evidence holds p1's feet, climb state, whether climb over is still offered and every `agh_refused` raised on p1.

## The verify of 2026-12-11, the third round

On the mod of `main` at `cf14730`, `acceptance/m02/US-070-4-climb-in-at-a-window-too-low-to-stand` passed every time it reached a verdict: in `sp-cba` `--repeat 3` (`r-20261211-064058-1`), 2 passed and 1 `invalid` (p1 at 8.1 frames a second in the first seconds of the run), whose rerun passed 3 of 3 (`r-20261211-064701-2`); in G6 (`r-20261211-071215-6`); in `sp-cba-ace` once (`r-20261211-074119-9`) and in G6 (`r-20261211-074431-10`). p1 climbs over onto the sill, crouched. Closed.
