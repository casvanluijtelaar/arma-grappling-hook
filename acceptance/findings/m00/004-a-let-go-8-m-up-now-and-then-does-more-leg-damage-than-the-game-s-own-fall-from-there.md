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
addressed:
  - { by: "claude-code/backend", at: 2026-11-04T02:00:00-08:00, note: "No change to the mod was needed. The section '2026-11-04: the check did not hold, and is fixed' finds the 0.683 came from the check handing the falling unit to an AI 40 m off, which the engine steps coarsely; as the player a let go 8 m up matches the game's own fall within 0.006 on the legs, 30 of 30. That agrees with tests/m00-let-go-damage, where every let go in the backend's own missions matched the game's fall from its point within 0.011, and the game's own fall from rest, stepped coarsely, jumps from 0.625 to 0.693 on the legs between 8.08 m and 8.10 m." }
verified:
  - { by: "claude-code/tester", at: 2026-11-04T03:28:00-08:00 }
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

## 2026-11-04: the check did not hold, and is fixed

Judged against the contract, M00-004 is a flaky check, not a flaky product. The promise is a player's fall: US-009 criterion 2 ("I take the game's normal fall damage for that height"), US-064 criterion 1 ("then I take the game's leg damage for a fall from that height") and CLB-02 ("The game's own fall damage applies ... the mod adds or removes none and does not define it", the user's decision of 2026-11-03). The check did not measure a player's fall. To keep `-autotest` from ending the mission on a death, it handed the singleplayer machine's player to a spare rifleman 40 m off right after every let go, so both the let go and the game's fall it was held against landed as an AI unit far from the camera.

Measured in `m00-falls`, singleplayer, CBA, no ACE, the mod at `b328d95` unchanged, with each fall's frames sampled (`simMoved`: frames the unit moved in, of the frames until it last moved):

| Game start | The falling unit | Frames moved | Let go: legs | The game's fall: legs | Over 0.05 |
|---|---|---|---|---|---|
| 01:27, 10 let gos 8 m up | AI, handed off once 5 cm lower | let go 20 or 21 of 188 to 252; the game's fall 22 of 200 to 207 | 0.616 to 0.635; 0.683 and 0.684 | 0.625 every time | 2 of 10 |
| 01:31, 01:35, 01:38, 10 let gos each | the player | every frame, 181 to 194 of them | 0.649 to 0.655 | 0.645 to 0.654 | 0 of 30; largest difference 0.006 |

As the player, the engine moves the unit every frame and the let go does what the game's own fall from the same point does, within 0.006 on the legs in 30 of 30. As AI far from the camera, the engine moves it about one frame in ten, and the leg damage of a fall jumps with where those steps land: the backend's report of the same (coarse steps, a jump between 8.08 m and 8.10 m from rest, the let go moved every frame for about 0.11 s before the hand-off) agrees with the frame counts above, the let gos of 0.683 moving 21 times where the others moved 20. The extra 0.058 came from the check's hand-off, and a player who lets go 8 m up is not hurt more than the same fall would hurt them.

The check is fixed: a let go whose fall cannot kill, below 15 m without ACE, and its game's fall land as the player; only a fall that may kill, 15 m up or any height with ACE, lands as AI, the let go and its game's fall alike (`acceptance/docs/m00-missions.md`). Each line of `US-009-2` and `US-064-1` logs `asPlayer` and `simMoved`. With the fix, the finding's check passed in three game starts of `sp-cba` and the `sp-cba` and `sp-cba-ace` runs passed (`acceptance/coverage/m00.md`). Nothing is left for the backend; this finding has no `addressed` entry because the mod was never at fault.

## 2026-11-04: verified

The `addressed` entry agrees with this finding's own measurements: as the player, the unit the promise is about, a let go 8 m up did what the game's own fall from the same point does within 0.006 on the legs, 30 of 30 in three `sp-cba` game starts, and the `sp-cba` and `sp-cba-ace` runs passed every row (`acceptance/coverage/m00.md`, "Runs after the full run"). The mod's M00 code has not changed since `b328d95`, the build those runs used, so no new game run was needed. With ACE, and 15 m up without it, the check's falls still land as AI, the let go and its game's fall alike; if a far AI's coarse steps make that case flaky, it is the check's to fix, not the mod's.
