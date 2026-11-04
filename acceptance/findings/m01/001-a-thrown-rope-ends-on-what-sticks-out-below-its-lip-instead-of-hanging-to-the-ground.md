---
type: Finding
title: "A thrown rope ends on what sticks out below its lip instead of hanging to the ground"
description: "A hook that catches on a lip with a lower platform, a rock overhang, a step or a wall's footing below it leaves a rope that ends there, up to 17.9 m above the ground with no coil, where ROPE-01 has the posed rope run straight down through what sticks out to the ground, or hang its whole length."
id: M01-001
milestone: M01
raised_by: claude-code/tester
for: claude-code/backend
checks: [FB-01, US-001-2]
stories: [US-001]
addressed: []
verified: []
---

# A thrown rope ends on what sticks out below its lip instead of hanging to the ground

## The promise

`spec/04-functional-requirements.md`, ROPE-01: "A rope hangs from its anchor on the lip, out over the drop, and runs taut straight down the face to the ground below; a rope shorter than the drop hangs its whole length. Length beyond what reaches the ground lies at its bottom as a coil on the ground out from the face, the only ground at the foot of the face: toward the thrower or shooter for a thrown or fired hook". And: "The rope is posed until the rope that swings of ROPE-09 and ROPE-10 is built in M14: it runs straight down from the lip, through anything that sticks out below the lip on its way down, such as a lower roof, a ledge or a balcony".

US-001 criterion 1: "within one second a rope hangs taut from the lip down the face"; criterion 2: "its spare length lies on the ground toward me".

## What the mod does

Singleplayer, CBA, the build of `c5ff96d`, run of 2026-11-04 13:23 Pacific (`m01-throws`). Each hook caught. The rope this machine draws (`agh_ropeDrawn`) and the anchor's `agh_bottomASL` end on what lies below the lip, not on the ground:

| Target | Hook | Lip above the ground | Rope's bottom above the ground | Points on the ground (coil) |
|---|---|---|---|---|
| `Land_Cargo_Tower_V1_F`, the top platform's lip | 15 m | 20.5 m | 17.9 m, on the platform below | 0 |
| `Land_SharpRock_monolith` | 30 m | 15.3 m | 9.9 m | 0 |
| `Land_Cargo_HQ_V1_F` | 30 m | 3.1 m | 1.9 m | 0 |
| `Land_CncWall4_F`, its top | 15 m | 3.5 m | 0.48 m | 41, all 0.48 m up |

On a wall top, a container or a roof with nothing below its lip, every rope ran down to the ground with its coil toward the thrower (the other 27 catches of the same run). The 15 m rope on the cargo tower's 20.5 m lip ends 2.6 m down it, where ROPE-01 has it hang its whole length, its end 5.5 m above the ground.

`docs/placed-rope.md` gives the bottom as "the first surface below the rope's line within its length", which is what the mod does; ROPE-01 has the posed rope run through such a surface.

## What it costs the player

A player who throws a hook onto a tower platform or a rock with a ledge below it gets a rope that ends on that ledge, far above them: they cannot get on it from the ground, and the squad cannot climb it. On a roof with a step below its lip the rope ends short of the ground with no spare length at their feet.

## The check

`FB-01` (the drawn rope's lowest point on the ground) and `US-001-2` (the coil on the ground toward the thrower), cases `cargotower`, `monolith`, `hq`, `cncwall`: `.\acceptance\run.ps1 -Milestone m01 -Checks FB-01#cargotower,FB-01#monolith,FB-01#hq,FB-01#cncwall -NoBuild`. The flat roof, tower platform and rock targets wait on SPK-03 for whether a hook catches there; where it does catch, the rope it leaves is held to ROPE-01 like any other.
