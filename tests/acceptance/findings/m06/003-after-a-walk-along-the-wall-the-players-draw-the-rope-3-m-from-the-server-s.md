---
type: Finding
title: "M06-003 After a walk along the wall the players draw the rope 3 m from the server's"
description: "On a dedicated server with two players, the second one there from the start or joined late, as a climber swings back from a 6 s walk along the wall, both the climber's machine and the other player's draw the rope up to 3.1 m from the server's rope, against MP-01's bar of 1 m, for some 3 s."
id: M06-003
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m02/MP-06-another-player-sees-the-walk-and-the-push-off]
stories: [US-066]
addressed:
  - { by: "claude-code/backend", at: 2026-12-24T16:50:00+01:00, note: "The server's rope of the contract, [anchor] call agh_fnc_ropePose (spec/07-tech-stack.md, section 6.5), posed the rope with no hip when the hip was left out, straight from the lip, while every machine drew it through the climber's hip out at the side; with the hip left out it now poses through agh_fnc_ropeHands of that machine (docs/placed-rope.md, 'The pose'). Logged on every machine through the check's run, p2's drawn rope lay within 0.3 m of the server's pose through the hip in every time-matched reading. backend/rope/MP-01-the-server-s-rope-runs-through-the-hip-it-sees failed without the change (r-20261222-234822-15, 3.39 m) and passes in sp-cba and dedicated-hc-cba (r-20261224-161853-6). shakedown run --tag M06-003: dedicated-two-cba r-20261224-164032-10 and dedicated-late-cba r-20261224-164456-13 pass." }
verified:
  - { by: "claude-code/tester", at: 2026-12-24T18:24:00+01:00 }
---

# M06-003 After a walk along the wall the players draw the rope 3 m from the server's

## The promise

MP-01: "A rope is drawn alike on every machine when every point of it lies within 1 m of the server's rope ... still and while a climber moves and swings on it (CLB-14), walking the wall and pushing off included". "The server's rope is the rope posed on the server from its state and the hip it sees." US-066 criterion 8 holds the walk for every other player.

## What the mod does

In `dedicated-two-cba`, on the mod of `main` at `5a85eff`, p1 hangs with 6 m of rope above its hip on M00's face, holds move right for 6 s, releases it and swings back under the top. Right after the release the check reads ten times, about 0.3 s apart: the farthest any point of a machine's drawn rope (`agh_ropeDrawn`) lies from the server's rope (`agh_fnc_ropePose` on the server) and back.

| Run | p2's rope from the server's, m, reading 1 to 10 |
|---|---|
| `r-20261222-224225-13` | 3.21, 2.96, 2.72, 2.39, 2.19, 1.72, 1.46, 1.11, 0.97, 0.75 |
| `r-20261222-225125-14`, repeats 1 to 3 | 3.10 ... 0.71; 3.14 ... 0.70; 3.19 ... 0.71 |
| `r-20261222-225541-16` | 3.08, 2.82, 2.26, 1.56, 1.12, 0.75, 0.59, 0.52, 0.55, 0.50 |
| `r-20261222-225617-17`, `dedicated-two-cba-ace` | 3.10 at the first reading |
| `r-20261222-230752-19`, `dedicated-late-cba`, p2 joined while p1 hung on the rope | 3.14, 2.78, 2.23, 1.55, 1.06, 0.74, 0.61, 0.52, 0.52, 0.53; p1's own 2.84 ... 0.49 |
| `r-20261222-231459-20`, `dedicated-late-cba-ace` | 3.12 at the first reading |

In `r-20261222-225541-16` p1's own machine drew the rope as far from the server's: 2.83, 2.35, 1.74, 1.20, 0.84, 0.60, 0.53, 0.49, 0.55, 0.50 m. The server's rope ran through a hip 0.25 m to 0.64 m from p1's own hip (`agh_fnc_ropeHands` against p1's position plus 1 m), and p2 drew p1 within 0.26 m of where p1's machine had itself. So the players agree with each other and with where p1 is, and the server's rope differs from both by up to 3.1 m for about 3 s after the release.

## What it costs the player

MP-01's rope is the one rope every machine shares: a rope drawn metres apart is a rope players see in different places while the climber swings back after a walk, and the server, which decides who is in reach of it and what it runs over, holds another rope than the one the players see.

## The check

`acceptance/m02/MP-06-another-player-sees-the-walk-and-the-push-off` fails with "p2 draws the rope within 1 m of the server's", in every run and repeat: `dedicated-two-cba` (5), `dedicated-two-cba-ace`, `dedicated-late-cba` and `dedicated-late-cba-ace` (1 each). Its evidence names p2's and p1's distances from the server's rope and the server's hip point from p1's hip at each reading.
