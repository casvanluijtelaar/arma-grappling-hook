---
type: Research
title: "Engine test: two clients claim one rope in the same frame"
description: "Checks that a server-side claim handler run by remoteExecCall grants a free rope to exactly one of two clients that ask in the same frame, and whether a scheduled handler with a gap between check and write opens a race."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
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

The test runs through `research/tests/run-test.ps1`[^r14], which builds the mission with playable riflemen `p1` and `p2`. The server creates `rope1`, a `Land_Can_V3_F` that stands in for a rope, and publishes it. Each client tells the server it is ready (`AGHT_fnc_ready`) once `rope1` has arrived; the server starts the rounds when two clients are ready and ends the run after both summaries. `AGHT_fnc_startRounds` can still be sent by hand from a client.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test mp-claim-race -Setup dedicated -Clients 2 -Mods cba -CeilingSec 900
```

The server runs 50 rounds of the unscheduled handler, then 50 rounds of the scheduled handler, 4 s each. In each round it sends every client a server time; both clients send their claim in the first frame where `serverTime` reaches it. The `AGHT_RACE` lines of every machine are in `result.txt` in the run folder under `%TEMP%`. The player-hosted repeat was not run; SPK-04 adds that setup to Shakedown before M16.

## Expected

- `AGHT_RACE SUMMARY unscheduled granted_both=0 granted_none=0` (exactly one winner every round).
- `AGHT_RACE SUMMARY scheduled granted_both>0` is likely but not required; any value is a result.
- Some rounds log both requests with the same `frame`, which shows the requests were simultaneous at the server.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | CBA_A3 (Workshop 450814997) |
| Setup | dedicated server, two game clients, one machine; BattlEye off. Player-hosted not run |
| Unscheduled: rounds / both granted / none granted / same-frame rounds | 50 / 0 / 0 / 29 |
| Scheduled: rounds / both granted / none granted / same-frame rounds | 50 / 0 / 0 / 16 |
| Notes | Of the 100 rounds, 45 had both claims in the same server frame, 52 one frame apart and 3 two frames apart. The clients logged 100 replies `granted=true` and 100 `granted=false`: one winner every round. The scheduled handler, with `uiSleep 0` between its check and its write, did not grant both in any round, including its 16 same-frame rounds. Whole run 435 s. |

The unscheduled handler held. The scheduled handler not failing in 50 rounds does not show it is safe: nothing read says when the scheduler runs a suspended script again, and the design keeps the unscheduled handler for that reason[^mp06].

[^mp06]: research/06-engine-multiplayer.md
[^r14]: research/14-test-automation.md
