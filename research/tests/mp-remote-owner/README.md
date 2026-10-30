---
type: Research
title: "Engine test: who sent a remote-executed request"
description: "Records what remoteExecutedOwner, isRemoteExecuted, clientOwner and owner return on the server in singleplayer, on a player-hosted server for the host and a client, and on a dedicated server, and whether a forged unit argument is caught."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
---

# Engine test: who sent a remote-executed request

The wiki says `remoteExecutedOwner` returns 0 in singleplayer and outside a remote-executed context, and that requests a server sends to itself skip the client-side check. It does not say what the server sees when the **host** of a player-hosted server sends a request to the server (target 2), and a community note says `clientOwner`, `owner` and the creator ID can disagree on a hosted server. The server-side identity check proposed in `research/06-engine-multiplayer.md`[^mp06] (`owner _unit == remoteExecutedOwner`) depends on these values, so they are recorded here.

## Record

- Game version (`productVersion`), date. Mods: none, then CBA_A3 (version).
- Setups: **singleplayer** (Eden preview), **player-hosted** (host plus one client), **dedicated** (two clients).

## Setup

1. In Eden on VR, place two playable riflemen named `p1` and `p2`.
2. Save as `aght_remote_owner.VR`, copy this folder's files except `README.md` into it.

## Steps

1. In each setup, on every player machine run in the debug console (local exec):
   `[player, player] remoteExecCall ["AGHT_fnc_whoAmI", 2];`
2. On a client (not the host), run the forged request, naming the other player's unit:
   `[player, (allPlayers - [player]) select 0] remoteExecCall ["AGHT_fnc_whoAmI", 2];`
3. Read the server RPT (in singleplayer and hosted, the host's RPT) for `AGHT_OWNER` lines.

## Expected

- Singleplayer: `isRemoteExecuted=false`, `remoteExecutedOwner=0`, `isMultiplayer=false`.
- Dedicated, client request: `remoteExecutedOwner` equals `owner` of the sender's unit (3 or higher); `match=true`.
- Forged request: `match=false` for the named unit.
- Hosted, host request: unknown. Either `isRemoteExecuted=false, remoteExecutedOwner=0` or `remoteExecutedOwner=2`; `owner` of the host's unit is expected to be 2. The design needs whichever it is.

## Result

(blank until run)

| Setup | Sender | isRemoteExecuted | remoteExecutedOwner | owner unit | clientOwner (sender) | match |
|---|---|---|---|---|---|---|
| SP | player | | | | | |
| Hosted | host | | | | | |
| Hosted | client | | | | | |
| Dedicated | client 1 | | | | | |
| Dedicated | client 2 | | | | | |
| Dedicated | client 1 forging client 2 | | | | | |

Game version: · Mods: · Date:

[^mp06]: research/06-engine-multiplayer.md
