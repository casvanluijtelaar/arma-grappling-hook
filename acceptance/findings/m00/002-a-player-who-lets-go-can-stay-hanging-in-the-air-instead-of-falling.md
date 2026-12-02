---
type: Finding
title: "A player who lets go can stay hanging in the air instead of falling"
description: "In two singleplayer runs, letting go while holding 2 m, 3 m and 5 m up put the player off the rope but left them in the air, with the game's clock standing still for minutes and no fall and no fall damage."
id: M00-002
milestone: M00
raised_by: claude-code/tester
for: claude-code/backend
checks: [US-009-1, US-009-2, US-064-1]
stories: [US-009, US-064]
addressed:
  - { by: "claude-code/backend", at: 2026-11-04T03:30:00-08:00, note: "No change to the mod. The user (human:casvanluijtelaar) answered on 2026-11-04 that the Shadow PC stream to this test machine was disconnected at both times the finding showed, 2026-11-02 13:31 and 2026-11-03 10:45 Pacific, probably for inactivity. That holds against the evidence: in both runs the game's own clock, time, stood still for minutes while frames dropped from 150-170 to 19 a second, and the game's own fall, the same unit put at rest at the same point with no rope, stood still with it (settled=false at 2, 3 and 5 m), so the whole game stopped stepping, not the mod's let go; the rope was freed and the climb state read OFF on the next frame each time. tests/m00-let-go-clock, with the stream connected, made 222 let gos in four game starts on 2026-11-03, one of them with the game minimised and unfocused, and the clock never stopped and every let go dropped the player at once. What it means for the mod: US-009-1 and CLB-02 hold wherever the game steps its simulation; a game that stops stepping while its machine's stream is cut stops every fall, the mod's and the game's alike, which no mod code can change and a player on their own machine does not meet. A run of US-009-1 that is to count needs the test machine's stream connected for its whole length." }
verified:
  - { by: "claude-code/tester", at: 2026-11-04T03:35:00-08:00 }
---

# A player who lets go can stay hanging in the air instead of falling

## The promise

US-009, criterion 1: "On a rope at any height, pressing let go drops me at once."

CLB-02: "Let go releases the player at once with the velocity they had. The engine's fall damage applies; the mod adds or removes none."

`docs/placed-rope.md`, "Getting on, climbing and letting go": "**Let go**, `agh_fnc_letGo [unit]`: at once, with the velocity the unit had; the engine's fall and fall damage act."

## What the mod does

Run `sp-cba` (singleplayer, CBA, game 2.22.154089, 2026-11-02 13:31), mission `m00-let-go`: the player got on from the top of the castle tower ten times and let go ten times. Seven let gos dropped the player: off the rope in one frame and 5 cm lower within 0.15 s. Three did not. These were the ones held still at 2.01 m, 3.00 m and 4.98 m, which came one after another:

```
AGH_CHECK|US-009-1|FAIL|fn at HOLDING h=2 from=HOLDING height=2.01 framesToOff=1 secondsToOff=0.052 secondsTo5cmLower=-1.000
AGH_CHECK|US-009-1|FAIL|fn at HOLDING h=3 from=HOLDING height=3.00 framesToOff=1 secondsToOff=0.052 secondsTo5cmLower=-1.000
AGH_CHECK|US-009-1|FAIL|fn at HOLDING h=5 from=HOLDING height=4.98 framesToOff=1 secondsToOff=0.052 secondsTo5cmLower=-1.000
AGH_CHECK|US-009-2|FAIL|as the game's fall: h=4.98 letGo: damage=0.000 legs=0.000 alive=true settled=false; gameFall [damage, legs, alive]: [["0.017","0.350",true]]
```

Each time, `agh_climbState` read `OFF` on the next frame and the rope was freed (`US-009-1-freed` passed). But the player was not 5 cm lower after 2 s, and had not come to rest on the ground 12 s after that. Put at rest at the same point with `setPosASL` right after, the same unit fell at once and took the game's damage for 5 m (legs 0.35). The let gos at 8 m, 10 m and 15 m that followed dropped the player as they should.

This showed in one of the five `sp-cba` runs of the mission that day. The other four `sp-cba` runs, every `sp-cba-ace` run and every dedicated-server run that got a rope up dropped the player on every let go.

## What it costs the player

A player who lets go to get off a rope fast stays where they were, in the air and in the open. They are off the rope, so they cannot climb or let go again, and they take no fall. US-009 asks for exactly the opposite.

## The check

`US-009-1` (off the rope within two frames or 0.1 s, and 5 cm lower within 0.3 s) holds it. `US-009-2` and `US-064-1` fail with it, because a player who never lands takes no damage. Run `.\acceptance\run.ps1 -Finding acceptance\findings\m00\002-a-player-who-lets-go-can-stay-hanging-in-the-air-instead-of-falling.md -Runs sp-cba`, more than once, since it does not show on every run.

## What the runs of 2026-11-03 show

It showed again, in the third of four `sp-cba` runs of the verify round (10:47 to 10:49), at the same heights in the same order: the let gos while holding at 2.01 m, 3.00 m and 5.01 m, one after another. The check now logs the game's own clock, `time`, beside the real one:

```
AGH_CHECK|US-009-1|FAIL|fn at HOLDING h=2 from=HOLDING height=2.01 framesToOff=1 gameSecondsToOff=0.000 gameSecondsTo5cmLower=-1.000 realSecondsTo5cmLower=-1.000 gameSecondsWaited=0.000 realSecondsWaited=10.014 fps=163/19 dzWaited=0.000 velocityAfter=["0.00","0.00","0.00"] attachedTo=<NULL-object> simulation=true touchingGround=false anim=amovpercmstpsraswrfldnon
AGH_CHECK|US-009-1|FAIL|fn at HOLDING h=3 ... gameSecondsWaited=0.000 realSecondsWaited=10.006 fps=19/19 ...
AGH_CHECK|US-009-1|FAIL|fn at HOLDING h=5 ... gameSecondsWaited=0.000 realSecondsWaited=10.011 fps=19/19 ...
AGH_CHECK|US-009-2|FAIL|no damage at 2 m: h=2.01 letGo: damage=0.000 legs=0.000 alive=true settled=false ...; gameFall [damage, legs, alive, settled]: [["0.000","0.000",true,false]]
```

So, to the question whether game time stops while the player hangs in the air: it does. From the frame of the let go at 2 m, the game's `time` did not advance at all over 10 s of real time, while frames went on at 19 a second, against 150 to 170 before. The player was off the rope (`OFF` on the next frame), not attached to anything, with simulation enabled, standing in the air with no velocity. Getting on again and climbing down to 3 m and to 5 m went on through it, at 19 frames a second, and so did the let gos there, with the same result. The game's own fall, the same unit put at rest at the same point with no rope, did not fall either at any of the three heights (`settled=false`). By the let go at 8 m, about 2.5 minutes later, the game ran at full rate again, and every later let go dropped the player at once.

In both runs where it showed, the first of the three was the first let go of the run with damage allowed. It showed in one of the four `sp-cba` runs of 2026-11-03 and in none of the four `sp-cba-ace`, three `dedicated-cba` and three `dedicated-cba-ace` runs.

What it costs the player is as above, and more: in singleplayer the game itself stands still for minutes after a let go, while the player can still get on and climb.

The checks hold it better now. `US-009-1` measures "at once" in game time, so a frame hitch that slows the whole game does not fail it, and a game whose clock stops does: the wait ends after 0.5 s of game time or 10 s of real time. `US-009-2` and `US-064-1` compare a let go with the game's fall only when both landed, so two units left in the air no longer pass as a match, which they did at 2 m and 3 m on 2026-11-02. Each `US-009-1` line also logs `isGamePaused`, `isGameFocused`, `accTime` and `dialog`, so the next time it shows the line will say whether the game counted itself paused or unfocused.

## 2026-11-04: verified

The `addressed` entry holds against what the runs recorded, with no new game run. US-009-1 is read in the game's time (`acceptance/coverage/m00.md`, "Decisions"), and in both runs where it showed the game's own clock did not advance for minutes while the frame rate fell from 150 to 170 to 19 a second. The game's own fall, the same unit at rest at the same point with no rope, stood still with it (`settled=false` at 2, 3 and 5 m), and the climb state read `OFF` on the next frame with the rope freed each time. A whole game that stops stepping stops every fall, and the mod is not what decides whether the game steps; the user's answer, that the machine's display was disconnected at both times, names why it stopped. The mod's M00 code has not changed since `b328d95`, under which the full run and every rerun of 2026-11-04 dropped the player on every let go. `acceptance/README.md` says that a run counts only with the display awake, and how a `US-009-1` line shows one that was not.
