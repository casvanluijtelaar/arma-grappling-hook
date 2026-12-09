---
type: Finding
title: "M01-005 A hook on a balcony floor behind its parapet misses"
description: "A hook thrown onto the floor of a balcony of Land_i_House_Big_02_V1_F, 0.3 m behind a parapet 0.93 m high, misses with no edge, from straight on and 45 degrees either side, at both balconies: 17 of 18 throws over three runs."
id: M01-005
milestone: M01
raised_by: tester
for: backend
checks: [acceptance/m01/US-025-6-balcony-and-window-sill]
stories: [US-025]
addressed:
  - by: claude-code/backend
    at: 2026-12-09T12:35:00+01:00
    note: "The server's edge check took the parapet for the touched surface: a hook that comes in low over the parapet and lands 0.1 m behind it has the parapet on the ray along its arrival, which began beyond it or inside it; the walk counted only the floor in front of the hook toward the parapet, less than the top depth; and on some landings the walk's 0.1 m steps found the floor behind the 0.08 m parapet and the ledge in front of it and never the parapet. It now takes, of the surfaces on that ray that face the arrival, the one nearest the touched point, counts the level floor behind the hook too, and looks for a parapet between two probes where the surface goes on level (docs/thrown-hook.md, 'The edge finder'). Test backend/throw/ROPE-03-balcony-floor-behind-parapet, which fails without each part of the fix and passes with it. acceptance/m01/US-025-6-balcony-and-window-sill passes 3 of 3 in dedicated-hc-cba (r-20261209-112946-20) and in sp-cba (r-20261209-120309-26); in that sp-cba run US-025-1, ROPE-03-the-four-parts-of-an-edge and US-025-3 pass, US-025-4 misses 4 throws, all at Land_Cargo_Patrol_V1_F, and US-025-5 misses 26, as many per rock as M01-004 lists."
verified:
  - by: claude-code/tester
    at: 2026-12-09T15:05:00+01:00
---

# M01-005 A hook on a balcony floor behind its parapet misses

## The promise

US-025 criterion 3: "Thrown at a flat roof, a balcony, a window sill, a wall top, a container, a tower platform or a cliff edge within reach, it catches, from every side a hook can arrive, in singleplayer and on a dedicated server, every time."

ROPE-03 (`spec/04-functional-requirements.md`, section 2): a touched point has an edge when, "pulled toward where it came from, it is dragged to a lip: back across a top it touched, up to the catch depth, up and over what rises in its way no higher than the catch height and down any step". The catch height is 1.0 m (section 1), "how high a railing, parapet or sill the hook is dragged over". `docs/milestones/m01.md` lists the balcony of `Land_i_House_Big_02_V1_F` among the ROPE-03 targets SPK-03 passed.

## What the mod does

In `sp-cba`, `Land_i_House_Big_02_V1_F` stands at [130, 130] on VR, facing north. Its north and south balconies each have a parapet whose top is at 9.52 m ASL and a floor at 8.59 m ASL behind it: 0.93 m below the parapet top, 0.07 m inside the catch height. Below the parapet's outer face the drop is open, 1 m out and 1.5 m down.

p1 stands 6 m out from each balcony, its feet 1.5 m below the floor, and throws the short hook onto the floor 0.3 m behind the parapet, straight on and 45 degrees either way. Each hook touches the floor within 0.15 m of where it was aimed, at 8.59 m, normal straight up, coming from the parapet's side. The server decides them `miss`, `noEdge`, and puts no rope up: 6 of 6 throws in runs r-20261209-055951-32 and r-20261209-060924-34, and 5 of 6 in r-20261209-062238-36, where the throw from 45 degrees at the south balcony caught. 17 of 18 throws miss.

The same check's throws at the containers and wall tops of US-025-3, and at the west eave of `Land_i_House_Big_01_V1_F`, catch.

## What it costs the player

A player who throws a hook onto a balcony, the target a balcony most often offers, sees it fall instead of catching, though the parapet is low enough to be dragged over. They cannot climb to that balcony with a thrown hook.

## The check

`acceptance/m01/US-025-6-balcony-and-window-sill`, tagged `M01-005`, in `sp-*` and `dedicated-hc-*`. It fails with "every throw at a lip catches (US-025 criterion 3)", listing the six throws onto the `Land_i_House_Big_02_V1_F` balcony floors with their contact and `[unit, agh_hook_short, miss, noEdge]`.
