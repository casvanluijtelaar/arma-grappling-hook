---
type: Finding
title: "A let go 8 m up now and then does more leg damage than the game's own fall from there"
description: "Without ACE, a let go from a still hold 8 m up did legs 0.683 in 1 of 10 let gos at a climb speed of 2 m/s and in 6 of 10 at the default speeds, where the game's own fall from the same point, the same unit at rest, did 0.625 every time."
id: M00-004
milestone: M00
raised_by: claude-code/tester
for: claude-code/backend
checks: [US-009-2#8x10, US-064-1#8x10]
stories: [US-009, US-064]
addressed: []
verified: []
---

# A let go 8 m up now and then does more leg damage than the game's own fall from there

## The promise

US-009, criterion 2: "Letting go 2 m above the ground does me no damage; from higher, I take the game's normal fall damage for that height, no more and no less."

US-064, criterion 1: "Given I let go 3 m or more above the ground, then I take the game's leg damage for a fall from that height."

CLB-02: "Let go releases the player at once with the velocity they had. The game's own fall damage applies, with ACE's medical where ACE is loaded; the mod adds or removes none and does not define it."

## What the mod does

Singleplayer, CBA, no ACE, game 2.22.154089, the castle tower of the acceptance missions, 2026-11-03 15:51 to 15:53 (Pacific). The climber got on from the top, climbed down to 8 m (climb speeds 2 m/s), held still until its velocity was 0, was healed and let go with `agh_fnc_letGo`. After it landed, the same unit was healed, put at rest at the point it let go from and fell three times. Ten let gos in one game start:

| Let go | Height | Velocity before | Hold animation | Let go: legs, damage | The game's three falls: legs, damage |
|---|---|---|---|---|---|
| 1 to 7, 9, 10 | 8.00 to 8.02 m | 0 | `laddercivilstatic` | 0.616 to 0.621, 0.030 to 0.031 | 0.625, 0.031, all 27 |
| 8 | 8.01 m | 0 | `laddercivilstatic` | **0.683, 0.034** | 0.625, 0.031, 0.625, 0.031, 0.625, 0.031 |

The game's own fall from that point did the same every time, 30 falls of 30. The let go did that or slightly less nine times in ten, and once 0.058 more on the legs. Its hit points read `["0.14","0.17","0.17","0.68","0.68","0.40","0.25","0.68","0.20","0.21","0.68","0.87"]`.

The same showed twice before in the suite's runs of the day: `sp-cba` at 13:38, a let go held still 8 m up did legs 0.683 against the game's 0.625 (`US-009-2` and `US-064-1` failed), and `sp-cba` at 13:52, at the default climb speeds, 0.665 against 0.625 (inside the checks' tolerance of 0.05, so they passed). In the 30-odd other lines of a let go at 8 m without ACE that day, the let go and the game's fall differed by at most 0.019.

The check below, run once at 15:56 in a second game start at the default climb speeds (0.5 m/s down), showed it in 6 of 10 let gos: legs 0.683 and damage 0.034 each time, against the game's 0.625 and 0.031 from the same point every time; the other four did 0.616 to 0.633.

```
AGH_CHECK|US-064-1|FAIL|leg damage as the game's fall: h=8.01 letGo: damage=0.034 legs=0.683 alive=true settled=true ... velocityBefore=["0.00","0.00","0.00"] velocityFirstFrameOff=["0.00","0.00","-0.07"] anim=laddercivilstatic; gameFall [damage, legs, alive, settled]: [["0.031","0.625",true,true]] machine=sp ace=false
```

The full run of 2026-11-04 00:01 (`acceptance/coverage/m00.md`) showed it on its one 8 m let go in `sp-cba`: legs 0.683 against 0.625. The other three runs passed at 8 m.

## What it costs the player

A player who lets go 8 m up is often hurt more than the same fall would hurt them without the rope, by about a tenth of the leg damage. The story promises the game's damage, no more: a player who has learned what an 8 m drop costs cannot rely on it from the rope.

## The check

`US-009-2` and `US-064-1`, case `8x10`, in `sp-cba`: ten let gos held still 8 m up, each against the game's own fall from its point, the same unit at rest, within 0.05 on damage and legs.

```powershell
.\acceptance\run.ps1 -Finding acceptance\findings\m00\004-a-let-go-8-m-up-now-and-then-does-more-leg-damage-than-the-game-s-own-fall-from-there.md -Runs sp-cba
```

The case is not part of the default, quick or full runs, which let go once at 8 m; it failed in its one run so far.
