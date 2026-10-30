---
type: Research
title: "Engine test: two clients claim one rope in the same frame"
description: "Checks that a server-side claim handler run by remoteExecCall grants a free rope to exactly one of two clients that ask in the same frame, and shows the race a scheduled handler opens."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
---

# Engine test: two clients claim one rope in the same frame

Settles the claims in `research/06-engine-multiplayer.md`[^mp06] marked `(unconfirmed)` for US-036 and ROPE-04: that a claim handler run unscheduled on the server through `remoteExecCall` cannot be interrupted between its check and its write, so two requests that arrive in the same server frame are handled one after the other, and exactly one is granted.

## What it checks

1. **Unscheduled handler** (`AGHT_fnc_claim`, sent with `remoteExecCall`): over 50 rounds, exactly one of two clients is granted each round.
2. **Scheduled handler with a gap** (`AGHT_fnc_claimScheduled`, sent with `remoteExec`, which runs functions scheduled, with a deliberate `uiSleep 0` between check and write): counts rounds in which both clients were granted. This shows the race the design must avoid; it is expected to double-grant at least once.
3. Whether the two requests really arrived in the same server frame (`diag_frameNo` logged for each).

## Record

- Game version (`productVersion`), branch (stable / profiling), date.
- Mods loaded: CBA_A3 only (version), or none.
- Setup: **dedicated** server with two clients on one machine, as the wiki's local multiplayer testing describes (`loopback = true; kickDuplicate = 0;` in server.cfg, BattlEye off, two game instances with `-showScriptErrors -noPause -window`). Repeat once on a **player-hosted** server where the host is one of the two claimers.

## Setup

1. In Eden on VR, place two playable BLUFOR riflemen named `p1` and `p2`, both "Playable". Place one object named `rope1` (any small prop, for example `Land_Can_V3_F`); it stands in for a rope.
2. Save the scenario as `aght_claim_race.VR` and copy every file of this folder except `README.md` into the mission folder.
3. Export to MP or copy the folder to the server's `mpmissions`.

## Steps

1. Start the dedicated server with the mission. Join with both clients, one in each slot.
2. Wait for the hint "AGHT ready". On client 1, open the debug console and run `[] remoteExecCall ["AGHT_fnc_startRounds", 2];` (or wait: the server starts the rounds 20 s after both players are in).
3. The server runs 50 rounds of the unscheduled handler, then 50 rounds of the scheduled handler. In each round it publishes a server time `AGHT_go`; both clients send their claim in the first frame where `serverTime >= AGHT_go`.
4. Read the server RPT for lines starting `AGHT_RACE`.

## Expected

- `AGHT_RACE SUMMARY unscheduled granted_both=0 granted_none=0` (exactly one winner every round).
- `AGHT_RACE SUMMARY scheduled granted_both>0` is likely but not required; any value is a result.
- Some rounds log both requests with the same `frame`, which shows the requests were simultaneous at the server.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods | |
| Setup | |
| Unscheduled: rounds / both granted / none granted / same-frame rounds | |
| Scheduled: rounds / both granted / none granted / same-frame rounds | |
| Notes | |

[^mp06]: research/06-engine-multiplayer.md
