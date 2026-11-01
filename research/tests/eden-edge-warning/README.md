---
type: Research
title: "Engine test: an editor or Zeus rope snaps to an edge or warns"
description: "Checks that a placeable helper object's Eden event handlers can snap it to an edge and show a warning banner when there is none, that it removes itself at mission start without an edge, and how a Zeus placement of it can be checked and refused."
status: stable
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

`mission/init.sqf` places a `Land_Cargo_HQ_V1_F` 20 m north, finds its roof from above at the middle and 0.3 m inside the north face, creates one helper there each and one on open ground, and after 5 s logs which still exist. Steps 1 to 4 of the manual run (Eden placement, dragging, the banner, the save check, Zeus) need Eden or Zeus and are in-game checks. The runner does not open Eden: the game is started by hand with CBA and the `@aght_eden` the runner built in `%TEMP%ght-addons`, as described under the manual run in the result.

## Expected

- Steps 1–2: snap on edges; red banner on open ground and on a plain wall face.
- Step 3: the open-ground helper is deleted on the server at mission start; the edge helper stays.
- Step 4: `CuratorObjectPlaced` fires on the Zeus client; the open-ground helper is refused with a curator feedback message. Whether the server's `init` handler also runs for the Zeus-placed helper is recorded.

## Result

| Check | Observed |
|---|---|
| `init` EH fires in Eden on placement | yes, see the manual run below |
| `Dragged3DEN` fires while dragging / on release | all through the drag, many times a second; see the manual run below |
| Banner shows (red) | yes, see the manual run below |
| Snap lands on the lip | yes, on a container, see the manual run below |
| `OnMissionSave` check runs | yes, see the manual run below |
| Open-ground helper removed at mission start | yes: the init handler ran on the server at once and removed it ("no edge"). The helper in the middle of the roof (8.1 m) was removed too |
| Zeus: `CuratorObjectPlaced` fires on | the Zeus client only, on a dedicated server; see the manual runs below |
| Zeus: server `init` EH fires for the placed helper | yes: on a dedicated server the init handler runs on every machine, and the server removes a helper with no edge; see the manual runs below |
| Zeus: refusal and feedback message | yes, see the manual run below |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (450814997), `aght_eden` (HEMTT 1.23.1) · Date: 2026-10-31

Notes: the "edge" helper did not land on the roof: the point 0.3 m inside the bounding box's north face is outside the building, and the lookup hit the ground (5 m ASL). Whether a helper on a real edge is kept is therefore not shown; `edge-probe` also found no edge on `Land_Cargo_HQ_V1_F`.


### Manual run: Eden and Zeus

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC. The game was started by hand (`arma3_x64.exe` with `-mod=` CBA and `%TEMP%\aght-addons\@aght_eden`, `-world=empty`, its own `-profiles` folder), the user opened Eden on VR, placed a `Land_Cargo40_military_green_F` ("Cargo Container (Long, Military, Green)") and two helpers, saved the scenario, played it, and placed helpers through a Game Master module owned by the player. The quotes are theirs. The session's log lines, with repeated lines counted, are in [manual-2026-11-01.txt](manual-2026-11-01.txt).

| Step | Observed | Logged |
|---|---|---|
| Helper placed on open ground in Eden | a red banner: "No edge a hook can catch here. This rope will not appear in the mission" | `warn` |
| Helper placed on the container's roof within 0.5 m of a long side | "it snaps to the edge on 180 deg": with Rotation Z 180 (facing out over the side) it moved to the lip | `snap` to the lip at 7.6 m ASL, host `Land_Cargo40_military_green_F` |
| Dragging the snapped helper along the roof, off it and back | "it spams the error message whilst dragging, but does snap to the edge" | `Dragged3DEN` ran the check all through each drag: up to about 200 checks a second |
| Saving the scenario (Ctrl+S) | "after saving it shows the error again" | `OnMissionSave` checked both helpers: `warn` for the one on open ground, `snap` (in place) for the one on the container |
| Playing the scenario | "arrow on open ground is gone, the one on the container is still there" | at time 0 the init handler removed the open-ground helper ("no edge") and kept the container one, with its lip |
| Zeus lists the helper | at first not listed, and opening Zeus showed "No entry 'bin\config.bin/CfgEditorCategories.EdObjects'": the test addon named an editor category that does not exist. With the category left to the parent class (`Sign_Arrow_Large_F`), it is listed under Empty | — |
| Zeus places the helper on open ground | the Zeus message "No edge a hook can catch here", and the helper is gone | the helper's init handler ran at placement and removed it ("no edge"); then `CuratorObjectPlaced`, added to the curator by a debug-console line, logged `edge=[]` |
| Zeus places the helper on the container's roof near a long side, twice | "same message" | both removed by the init handler and refused by the curator handler with `edge=[]`. Where Zeus put the helper and which way it faced are not logged, so whether it landed on the roof facing out is not shown |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997), `aght_eden` built by HEMTT · Date: 2026-11-01 · Setup: singleplayer, Eden and an Eden preview. Zeus on a dedicated server is the next section.


### Manual run: Zeus on a dedicated server

Observed by human:casvanluijtelaar at the screen, with `run-test.ps1 -Test mp-zeus-identity -Setup dedicated -Clients 2 -Mods cba,eden-edge-warning/aght_eden -Manual`. With `aght_eden` loaded, that mission lets its Zeus (the client named p1) place the helper and attaches `AGHT_fnc_curatorPlaced` on the Zeus client, where the curator logic is local. The helper's functions log its position and facing. The run's log lines are in [manual-2026-11-01-zeus-dedicated.txt](manual-2026-11-01-zeus-dedicated.txt).

| Step | Observed | Logged |
|---|---|---|
| The helper in Zeus's list | listed under Empty | — |
| Zeus places a `Land_Cargo40_military_green_F` | placed | `CuratorObjectPlaced` on the Zeus client only |
| Zeus places the helper on open ground, twice | the message "No edge a hook can catch here" | the init handler ran on all three machines (the Zeus client, where the helper is local; the server; the other client). The server removed the helper ("no edge"). `CuratorObjectPlaced` fired on the Zeus client only, where `AGHT_fnc_curatorPlaced` found no edge. Each helper faced 0° |
| Zeus places the helper on the container's roof near its north side, four tries | "same message every time" | every helper was placed at ground level (5.0 and 5.145 m ASL on ground at 5.0 m; the roof is at about 7.6 m), facing 0°, two of them inside the container's footprint. Zeus put the helper on the ground under the cursor, not on the roof |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997), `aght_eden` built by HEMTT · Date: 2026-11-01 · Setup: dedicated server, two clients.

[^edge07]: research/07-engine-edge-detection.md
[^r14]: research/14-test-automation.md
