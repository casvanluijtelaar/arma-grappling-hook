---
type: Research
title: "Engine test: who sent a remote-executed request"
description: "Records what remoteExecutedOwner, isRemoteExecuted, clientOwner and owner return on the server in singleplayer, on a player-hosted server for the host and a client, and on a dedicated server for game clients and a headless client, and whether a forged unit argument is caught."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: who sent a remote-executed request

The wiki says `remoteExecutedOwner` returns 0 in singleplayer and outside a remote-executed context, and that requests a server sends to itself skip the client-side check. It does not say what the server sees when the **host** of a player-hosted server sends a request to the server (target 2), and a community note says `clientOwner`, `owner` and the creator ID can disagree on a hosted server. The server-side identity check proposed in `research/06-engine-multiplayer.md`[^mp06] (`owner _unit == remoteExecutedOwner`) depends on these values, so they are recorded here. A headless client sends the same request, because the mod's server code must not mistake one for a player or refuse one by accident.

## Record

- Game version (`productVersion`), date. Mods: none, then CBA_A3.
- Setups: **singleplayer**, **player-hosted** (host plus one client), **dedicated** (two game clients and one headless client).

## Setup

The test runs through `research/tests/run-test.ps1`[^r14], which builds the mission with playable riflemen `p1`, `p2` and a headless-client slot `hc1`. Its files:

- `initPlayerLocal.sqf`: on every player and headless client, sends `[player, player]` to `AGHT_fnc_whoAmI` on the server by `remoteExecCall`, and logs `AGHT_OWNER_SENT` with its `clientOwner`. In multiplayer `p1` also sends a forged request naming another player's unit.
- `fn/fn_whoAmI.sqf`: on the server, logs one `AGHT_OWNER` line per request and counts distinct sender and claimed pairs.
- `initServer.sqf`: ends the run when every expected distinct request has arrived.
- `description.ext`: `CfgFunctions` and a `CfgRemoteExec` whitelist (`mode = 1`) that allows only `AGHT_fnc_whoAmI` to target 2.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test mp-remote-owner -Setup sp -Mods @()
powershell -File research/tests/run-test.ps1 -Test mp-remote-owner -Setup dedicated -Clients 2 -HeadlessClients 1 -Mods @()
powershell -File research/tests/run-test.ps1 -Test mp-remote-owner -Setup dedicated -Clients 2 -HeadlessClients 1 -Mods cba
```

Each prints the `AGHT_` lines of every machine and writes them to `result.txt` in its run folder under `%TEMP%`. The player-hosted setup was not run; SPK-04 adds it to Shakedown before M16 (see `research/14-test-automation.md`[^r14]).

## Expected

- Singleplayer: `isRemoteExecuted=false`, `remoteExecutedOwner=0`, `isMultiplayer=false`.
- Dedicated, client request: `remoteExecutedOwner` equals `owner` of the sender's unit (3 or higher); `match=true`.
- Forged request: `match=false` for the named unit.
- Hosted, host request: unknown. Either `isRemoteExecuted=false, remoteExecutedOwner=0` or `remoteExecutedOwner=2`; `owner` of the host's unit is expected to be 2. The design needs whichever it is.
- Headless client: not predicted by the wiki pages read; recorded.

## Result

| Setup | Sender | isRemoteExecuted | remoteExecutedOwner | owner unit | clientOwner (sender) | match |
|---|---|---|---|---|---|---|
| SP | player | false | 0 | 0 | — | true |
| Hosted | host | not run | | | | |
| Hosted | client | not run | | | | |
| Dedicated | client 1 | true | 5 | 5 | 5 | true |
| Dedicated | client 2 | true | 6 | 6 | 6 | true |
| Dedicated | client 1 forging client 2 | true | 5 | 6 (claimed) | 5 | false |
| Dedicated | headless client | **false** | **0** | 4 | 4 | false |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none, and CBA_A3 (Workshop 450814997), same values in both · Date: 2026-10-31

Notes:

- The dedicated rows are the same in three runs, with and without CBA. The server's own `clientOwner` is 2.
- In singleplayer the check `owner _unit == remoteExecutedOwner` holds only because both are 0.
- A headless client's request reaches the server and runs, but the server sees it as not remote-executed, with `remoteExecutedOwner=0`, while `owner` of the headless client's entity is 4. This is what the wiki states for headless clients[^mp06], and the same `0` showed in the `harness-smoke` run, where the function was not whitelisted. The proposed owner check refuses every request from a headless client.
- A headless client runs `initPlayerLocal.sqf`: the first runs, which also sent from `init.sqf` on headless clients, logged two sends from the headless client.

[^mp06]: research/06-engine-multiplayer.md
[^r14]: research/14-test-automation.md
