---
type: Research
title: "Engine test: an editor or Zeus rope snaps to an edge or warns"
description: "Checks that a placeable helper object's Eden event handlers can snap it to an edge and show a warning banner when there is none, that it removes itself at mission start without an edge, and how a Zeus placement of it can be checked and refused."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: edge07, resource: "research/07-engine-edge-detection.md", read: 2026-10-30 }
---

# Engine test: an editor or Zeus rope snaps to an edge or warns

The wiki documents the Eden object event handlers `Dragged3DEN` and `AttributesChanged3DEN`, `BIS_fnc_3DENNotification` with a red warning type, `is3DEN`, and the curator event handler `CuratorObjectPlaced`, which runs where the curator is local. It does not say whether a config `init` event handler fires in the Eden workspace, or whether a Zeus-placed object of a custom class reaches the server's `init` handler in time for the server to delete it. `research/07-engine-edge-detection.md`[^edge07] proposes this flow for MSN-01, MSN-02 and US-039.

## Record

- Game version, date. Mods: CBA_A3 (version), this test addon; once more with ZEN (version).
- Setups: Eden (singleplayer preview), then the same mission on a **dedicated** server with a Zeus client.

## Setup

1. Pack `addons/aght_eden` into `@aght_eden_test/addons/aght_eden.pbo` with Addon Builder or HEMTT; load it with CBA.
2. In Eden on Altis or Stratis, near a town and a cliff, place a playable rifleman and a Game Master module owned by that unit. Save as `aght_eden_edge.Altis`.

## Steps

1. Eden: place "AGHT test: rope on edge" (Props > Objects) on a flat roof edge, facing out. Note whether it snaps and whether a banner shows.
2. Drag it to the middle of the roof, then to open ground, then onto a wall face. Note the banner each time.
3. Leave one helper on an edge and one on open ground. Save (note the save-time check), then preview. Read the RPT: the open-ground one should be removed (`AGHT_EDEN removed`).
4. Dedicated server: run the mission, become Zeus, in the debug console (local exec) run `{ _x addEventHandler ["CuratorObjectPlaced", { _this call AGHT_fnc_curatorPlaced }]; } forEach allCurators;` and place the helper on an edge and on open ground. Read both RPTs.

## Expected

- Steps 1–2: snap on edges; red banner on open ground and on a plain wall face.
- Step 3: the open-ground helper is deleted on the server at mission start; the edge helper stays.
- Step 4: `CuratorObjectPlaced` fires on the Zeus client; the open-ground helper is refused with a curator feedback message. Whether the server's `init` handler also runs for the Zeus-placed helper is recorded.

## Result

(blank until run)

| Check | Observed |
|---|---|
| `init` EH fires in Eden on placement | |
| `Dragged3DEN` fires while dragging / on release | |
| Banner shows (red) | |
| Snap lands on the lip | |
| `OnMissionSave` check runs | |
| Open-ground helper removed at mission start | |
| Zeus: `CuratorObjectPlaced` fires on | |
| Zeus: server `init` EH fires for the placed helper | |
| Zeus: refusal and feedback message | |

Game version: · Mods: · Date:

[^edge07]: research/07-engine-edge-detection.md
