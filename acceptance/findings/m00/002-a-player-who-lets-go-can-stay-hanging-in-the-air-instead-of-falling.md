---
type: Finding
title: "A player who lets go can stay hanging in the air instead of falling"
description: "In one singleplayer run, letting go while holding 2 m, 3 m and 5 m up put the player off the rope but left them in the air for more than 14 s, with no fall and no fall damage."
id: M00-002
milestone: M00
raised_by: claude-code/tester
for: claude-code/backend
checks: [US-009-1, US-009-2, US-064-1]
stories: [US-009, US-064]
addressed: []
verified: []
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
