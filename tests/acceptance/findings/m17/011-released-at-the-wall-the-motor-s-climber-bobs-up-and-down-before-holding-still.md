---
type: Finding
title: "M17-011 Released at the wall, the motor's climber bobs up and down before holding still"
description: "On the mod at a0e598c, a shooter who releases climb up after climbing by motor from the wall is HOLDING 4.5 cm above where they let go and sinks 5.3 cm over the next second, 0.057 m against the check's bar of 0.05 m, the same in two runs."
id: M17-011
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-003-2-at-the-wall-climb-up-takes-me-up-by-motor]
stories: [US-003]
addressed:
  - { by: "claude-code/backend", at: 2026-12-20T19:30:00+01:00, note: "Fixed, not moot. The motor stays on every rope with the gun in hand, so a climber who stops after a climb by motor is still in reach of US-003 criterion 2 (rewritten 2026-12-20: 'releasing it holds me still where I stopped, with no bob'). Reproduced in backend/gun/GUN-07-the-motor-takes-the-climber-up-at-its-speed: 0.0575 m of rise after the motor stopped. The climber on a taut rope now holds it as they stop: the speed out along the rope is never more than the rope's own lengthening, so a stop leaves no upward speed to carry them up the slack. After the fix GUN-07 reads 0 m of drift in the 2 s after the stop at the wall, and the hand climb's tests pass (runs named in docs/milestones/m17.md, 'The loose rope and the gun, 2026-12-20'). The check names a shooter tied on foot walking to the wall, which the same decision removes (GUN-02): its set up is for the test developer, M17-012." }
verified:
  - { by: "claude-code/tester", at: 2026-12-20T22:10:00+01:00 }
---

# M17-011 Released at the wall, the motor's climber bobs up and down before holding still

## The promise

US-003, criterion 2: "When I walk to the wall and press climb up, I go up the rope at the motor speed while I hold it, and releasing it holds me still at any point." GUN-07: the motor takes whoever holds the rope up it at the motor speed. Section 1 of `spec/04-functional-requirements.md` reads a climber as at rest once their speed has stayed under 0.05 m/s for 1 s.

## What the mod does

In `sp-cba`, p1 is tied on foot to the short gun hook's rope 10 m south of the 9 m VR face, walks to the wall and holds climb up (`agh_climbUp`) for 4 s. It climbs at 1.00 m/s, the motor speed, in `agh_rope_up_gun_141`. The climb's last frame at the release has its feet at z 9.027. When it is HOLDING, its feet are at [100, 124.02, 9.072], 4.5 cm higher. Over the next second they sink to [100, 124.04, 9.018], 0.057 m from where they were when it went HOLDING. Its feet end within 1 cm of the release point, but between the two the climber rises and sinks by about 5 cm.

- Run `r-20261220-161531-2` (the round's whole `acceptance-m17` tag): 0.0569302 m.
- Run `r-20261220-162326-3` (the check alone): 0.0569293 m.

The check passed in G6 on the mod at 8349dd2 (`r-20261219-080449-2`), with the same reading and bar. The check reads "holds me still" as no move of the feet over 0.05 m in the second after HOLDING.

## What it costs the player

A shooter who lets go of climb up at the wall does not stop where they let go: they bob up and back down by a hand's width before they hang still. It is small, but it is what US-003 says does not happen, and it reads as a spring in a rope that does not stretch (section 1, "The climber's swing").

## The check

`acceptance/m17/US-003-2-at-the-wall-climb-up-takes-me-up-by-motor` fails in its step "released, p1 holds still" with "p1 holds still where it released the key: expected < 0.05, got 0.0569302." The evidence holds the climb's rate, its states, the feet at the release and the feet one second later.
