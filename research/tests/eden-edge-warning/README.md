---
type: Research
title: "Engine test: an editor or Zeus rope snaps to an edge or warns"
description: "Checks that a placeable helper object's Eden event handlers can snap it to an edge and show a warning banner when there is none, that it removes itself at mission start without an edge, and how a Zeus placement of it can be checked and refused."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: edge07, resource: "research/07-engine-edge-detection.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: an editor or Zeus rope snaps to an edge or warns

The wiki documents the Eden object event handlers `Dragged3DEN` and `AttributesChanged3DEN`, `BIS_fnc_3DENNotification` with a red warning type, `is3DEN`, and the curator event handler `CuratorObjectPlaced`, which runs where the curator is local. It does not say whether a config `init` event handler fires in the Eden workspace, or whether a Zeus-placed object of a custom class reaches the server's `init` handler in time for the server to delete it. `research/07-engine-edge-detection.md`[^edge07] proposes this flow for MSN-01, MSN-02 and US-039.

## Record

- Game version, date. Mods: CBA_A3 (version), this test addon; once more with ZEN (version).
- Setups: Eden (singleplayer preview), then the same mission on a **dedicated** server with a Zeus client.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR with CBA and the `aght_eden` addon, which the runner builds with HEMTT under the prefix `aght_eden`. The mission is `mission/`. It covers the mission-start half only: creating `AGHT_RopeHelper` in a running mission fires its init event handler, which runs `AGHT_fnc_missionStart`, as at mission start for a helper placed in Eden.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test eden-edge-warning -Setup sp -Mods cba,eden-edge-warning/aght_eden
```

`mission/init.sqf` places a `Land_Cargo_HQ_V1_F` 20 m north, finds its roof from above at the middle and 0.3 m inside the north face, creates one helper there each and one on open ground, and after 5 s logs which still exist. Steps 1 to 4 of the manual run (Eden placement, dragging, the banner, the save check, Zeus) need Eden or Zeus and are in-game checks.

## Expected

- Steps 1–2: snap on edges; red banner on open ground and on a plain wall face.
- Step 3: the open-ground helper is deleted on the server at mission start; the edge helper stays.
- Step 4: `CuratorObjectPlaced` fires on the Zeus client; the open-ground helper is refused with a curator feedback message. Whether the server's `init` handler also runs for the Zeus-placed helper is recorded.

## Result

| Check | Observed |
|---|---|
| `init` EH fires in Eden on placement | not run (Eden) |
| `Dragged3DEN` fires while dragging / on release | not run (Eden) |
| Banner shows (red) | not run (Eden) |
| Snap lands on the lip | not run (Eden) |
| `OnMissionSave` check runs | not run (Eden) |
| Open-ground helper removed at mission start | yes: the init handler ran on the server at once and removed it ("no edge"). The helper in the middle of the roof (8.1 m) was removed too |
| Zeus: `CuratorObjectPlaced` fires on | not run |
| Zeus: server `init` EH fires for the placed helper | not run |
| Zeus: refusal and feedback message | not run |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (450814997), `aght_eden` (HEMTT 1.23.1) · Date: 2026-10-31

Notes: the "edge" helper did not land on the roof: the point 0.3 m inside the bounding box's north face is outside the building, and the lookup hit the ground (5 m ASL). Whether a helper on a real edge is kept is therefore not shown; `edge-probe` also found no edge on `Land_Cargo_HQ_V1_F`.

[^edge07]: research/07-engine-edge-detection.md
[^r14]: research/14-test-automation.md
