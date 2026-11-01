---
type: Research
title: "Mod test: an optional ACE addon on a server without ACE"
description: "Starts a dedicated server and a client without ACE, once with an addon that requires ace_main without skipWhenMissingDependencies and once with it set, and records whether the server starts, what it logs and what the client sees."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: r09, resource: "research/09-cba-and-ace.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Mod test: an optional ACE addon on a server without ACE

Settles the `(unconfirmed)` claim in section 10 of `research/09-cba-and-ace.md`[^r09] (CMP-01, CMP-05, US-033):

1. An addon whose `requiredAddons[]` names `ace_main`, without `skipWhenMissingDependencies`, raises a missing-addon error when ACE is absent. Whether that error stops a dedicated server from starting, or only warns, is unknown.
2. With `skipWhenMissingDependencies = 1` the same addon is skipped with only an RPT line, and the server starts cleanly (wiki, since 2.14).

## Record

- Game version of server and client (`productVersion`), date.
- Mods: CBA_A3 (v3.19.0 at the time of writing) and the test mod below. ACE3 is **not** loaded, except in step 5.
- Setup: dedicated server (`arma3server_x64.exe`) and one client, as in `research/tests/hook-projectile/README.md`.

## The test mod

Pack each folder under `addons/` to its own PBO (HEMTT, Addon Builder or any PBO packer; record which):

- `@aght_t09_noskip/addons/aght_t09_noskip.pbo`: requires `ace_main`, no skip.
- `@aght_t09_skip/addons/aght_t09_skip.pbo`: requires `ace_main`, `skipWhenMissingDependencies = 1`.

Each defines one hidden marker class (`AGHT_t09_noskip_marker`, `AGHT_t09_skip_marker`) so its presence can be checked.

## Steps

The test runs through `research/tests/run-test.ps1`[^r14], which builds each test addon with HEMTT. The mission is `mission/`: the server and the client log whether each test addon and its marker class are loaded (`AGHT_T09` lines), and the run ends when the client has logged.

```
powershell -File research/tests/run-test.ps1 -Test ace-optional-addon-start -Setup dedicated -Clients 1 -Mods cba,ace-optional-addon-start/aght_t09_noskip
powershell -File research/tests/run-test.ps1 -Test ace-optional-addon-start -Setup dedicated -Clients 1 -Mods cba,ace-optional-addon-start/aght_t09_skip
powershell -File research/tests/run-test.ps1 -Test ace-optional-addon-start -Setup dedicated -Clients 1 -Mods cba,ace-optional-addon-start/aght_t09_noskip,ace-optional-addon-start/aght_t09_skip
powershell -File research/tests/run-test.ps1 -Test ace-optional-addon-start -Setup dedicated -Clients 1 -Mods cba,ace,ace-optional-addon-start/aght_t09_skip
```

These are runs N, S, SN and SA. Whether the client shows a pop-up on start is an in-game check, done in manual runs (the commands with `-Manual`, and run N's client as `-Setup sp -Mods cba,ace-optional-addon-start/aght_t09_noskip -Manual`); in runs N and SN no client joined, because the server never loaded the mission.

## Expected

- Run N: the RPT logs that `aght_t09_noskip` requires `ace_main`, which is missing. The open point is whether the server stops or carries on; either is a result.
- Run S: the server starts, the RPT has one line about skipping `aght_t09_skip`, and both `isClass` checks return `false` on server and client. No pop-up.
- Run SA: both `isClass` checks return `true`.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods and versions | CBA_A3 (450814997, v3.19.0); ACE3 (463939057) in run SA only |
| Packer used | HEMTT 1.23.1 |
| Run N: server starts? RPT lines | no: the process keeps running but stops at `Warning Message: Addon 'aght_t09_noskip' requires addon 'ace_main'`, the last line in its RPT; it did not load the mission in 15 minutes and was stopped by the runner |
| Run N: client pop-up? | no client joined the server. A client started normally with the same addon shows the pop-up "Addon 'aght_t09_noskip' requires addon 'ace_main'"; see the manual runs below |
| Run S | the server starts and loads the mission; one RPT line on server and client: `Skipped loading of addon 'aght_t09_skip' as required addon 'ace_main' is not present`. Addon and marker absent on both (`isClass` false) |
| Run SN | as run N: the server stops at the warning for `aght_t09_noskip`, after logging that it skipped `aght_t09_skip` |
| Run SA | the server and client load `aght_t09_skip` and its marker (`isClass` true on both) |

One addon without `skipWhenMissingDependencies` whose required addon is missing is enough to stop a dedicated server before it loads a mission, and it fails silently: the process stays up.


### Manual runs: what the client shows

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC. The quotes are theirs. The runs' log lines are in [manual-2026-11-01-S.txt](manual-2026-11-01-S.txt) and [manual-2026-11-01-N-client.txt](manual-2026-11-01-N-client.txt).

| Run | Observed | Logged |
|---|---|---|
| S on a dedicated server: CBA and `aght_t09_skip`, no ACE; the client watched from its first frame after a restart of the client alone | "nothing shows": no pop-up, warning or error from the window opening to standing in the mission | server and client: "Skipped loading of addon 'aght_t09_skip' as required addon 'ace_main' is not present"; both `isClass` checks `false`, `ace=false` |
| N's client alone, in singleplayer: CBA and `aght_t09_noskip`, no ACE | "didn't say anything"; the game went on into the mission, "I'm standing in the mission" | "Warning Message: Addon 'aght_t09_noskip' requires addon 'ace_main'" (twice); the mission then loaded and its script ran |
| N's client alone, started normally: `arma3_x64.exe` with CBA and `aght_t09_noskip`, no ACE, no `-autotest`, to the main menu | an error message: "addon aght_t09_noskip requires addon ace_main"; after it is clicked away, "it goes to the main menu it seems" | "Warning Message: Addon 'aght_t09_noskip' requires addon 'ace_main'"; the start waited at the box for 7 minutes, until it was clicked away. Log lines in [manual-2026-11-01-N-normal-start.txt](manual-2026-11-01-N-normal-start.txt) |

The singleplayer start runs under `-autotest`, which hides the warning box: started normally (the last row), the same game shows it.

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997), the test addons built by HEMTT · Date: 2026-11-01.

[^r09]: research/09-cba-and-ace.md
[^r14]: research/14-test-automation.md
