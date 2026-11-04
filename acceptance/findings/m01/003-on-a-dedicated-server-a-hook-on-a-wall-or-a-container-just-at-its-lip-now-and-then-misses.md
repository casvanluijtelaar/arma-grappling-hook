---
type: Finding
title: "On a dedicated server a hook on a wall or a container just at its lip now and then misses"
description: "On a dedicated server, a hook thrown at a container's or a concrete wall's face 0.35 m below its top, or onto a military wall's top, missed once in each of three server runs, where US-025 criterion 3 promises a catch every time; in singleplayer the same throws caught every time."
id: M01-003
milestone: M01
raised_by: claude-code/tester
for: claude-code/backend
checks: [US-025-3]
stories: [US-025]
addressed: []
verified: []
---

# On a dedicated server a hook on a wall or a container just at its lip now and then misses

## The promise

US-025 criterion 3: "Thrown at a flat roof, a balcony, a window sill, a wall top, a container, a tower platform or a cliff edge within reach, it catches, from every side a hook can arrive, in singleplayer and on a dedicated server, every time."

`spec/04-functional-requirements.md`, ROPE-03: a hook's touched point has an edge there when, pulled toward where it came from, it is dragged to a lip "back across a top it touched, up to the catch depth" (3.0 m), or "from a face it touched, over the face's end up to the catch height above" (1.0 m). The container and the wall tops are targets SPK-03 passed (`docs/milestones/m01.md`).

## What the mod does

On a dedicated server with two clients, a late client and a headless client, the build of `c5ff96d`, the thrower on `p1` (`m01-throws`):

| Run (2026-11-04, Pacific) | Mods | Target | The hook's first contact | Decision |
|---|---|---|---|---|
| 13:29 | CBA | `Land_CncWall4_F`, its top 3.47 m up | thrown level at the face, straight on: 0.34 m below the top, 0.39 m out from the face, a glance (`Deflected`, no `HitPart`) | `miss`, `noEdge` |
| 14:08 | CBA | `Land_Cargo40_military_green_F`, its top 2.60 m up | thrown level at the face, straight on: 0.35 m below the top, 0.40 m out from the face, a glance (`Deflected`, no `HitPart`) | `miss`, `noEdge` |
| 14:16 | CBA, ACE | `Land_Mil_WallBig_4m_F`, its 0.3 m deep top 4.03 m up | thrown 25° down onto the top 0.15 m behind the lip, from 45° to one side: a `HitPart` on the wall, 0.23 m from the point aimed at | `miss`, `noEdge` |

Every other throw at the containers and the walls in those three server runs caught, and in the three singleplayer runs of 13:23, 13:55 and 14:01, with and without ACE, the same throws from the same points caught every time. Each missed hook fell to the ground below.

## What it costs the player

On a server, a player who throws at the side of a container or a wall just below its top, or onto a wall's top, now and then gets a hook on the ground instead of a rope, and has to walk to it, take it and throw again, under fire.

## The check

`US-025-3`, cases `container40`, `cncwall` and `milwall`, on the dedicated server: `.\acceptance\run.ps1 -Milestone m01 -Checks US-025-3#container40,US-025-3#cncwall,US-025-3#milwall -Runs dedicated-cba -NoBuild`. Each case throws five or six times, so a fix round runs it more than once; the miss showed once in each server run.
