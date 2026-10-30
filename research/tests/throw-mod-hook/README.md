---
type: Research
title: "Mod test: which events a thrown hook raises under ACE and Animated Grenade Throwing"
description: "Logs the engine, CBA XEH and ACE events and a projectile scan for a test throwable thrown the vanilla way, with ACE advanced throwing and with Animated Grenade Throwing, in singleplayer and on a dedicated server."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: r09, resource: "research/09-cba-and-ace.md", read: 2026-10-30 }
  - { id: r10, resource: "research/10-throw-mods-launchers-buildings.md", read: 2026-10-30 }
---

# Mod test: which events a thrown hook raises under ACE and Animated Grenade Throwing

Settles the `(unconfirmed)` and `(inference)` claims about throwing in `research/09-cba-and-ace.md` section 8[^r09] and `research/10-throw-mods-launchers-buildings.md` section 1[^r10] (CMP-01, CMP-02, US-044, THR-03):

1. ACE advanced throwing raises CBA XEH `fired` and `ace_throwableThrown`, but not engine `Fired` or `FiredMan` (read in ACE's source; confirm in game).
2. Animated Grenade Throwing (AGT) raises no engine `Fired`/`FiredMan` for a throwable it does not know, and runs only scripts listed in its "External scripts for grenades" setting (author's comments only).
3. A projectile scan near the player finds the thrown hook under every throw path.
4. Under ACE and AGT, a test hook that lands and rests is offered by their grenade pick-up.

## Record

- Game version (`productVersion`), date.
- Mods and versions: CBA_A3 (v3.19.0 at the time of writing), ACE3 (v3.21.2), Animated Grenade Throwing (Workshop 2935338016, update of 2026-02-19 at the time of writing), `@aght_t08` from `research/tests/hook-projectile/addons/aght_t08` (pack it as that test says).
- Setup: singleplayer, then a dedicated server with one client, as in `research/tests/hook-projectile/README.md`.

## Steps

Four runs, each in Eden on VR with one playable rifleman (`player`), each starting the scenario and pasting `throw_probe.sqf` into the debug console (LOCAL EXEC):

1. Run V: CBA_A3 and `@aght_t08`. Select `AGHT test hook (shotGrenade)` and throw it three times with the vanilla throw key. Throw one vanilla `HandGrenade` for comparison.
2. Run A: add ACE3. With ACE advanced throwing on (default), throw the test hook three times with ACE's "Prepare/Throw" key (Shift+G, then left mouse). Throw once with the vanilla throw key. After a hook comes to rest, hold the ACE interaction key near it and note whether "Pick up" is offered.
3. Run G: CBA_A3, AGT and `@aght_t08`, no ACE. Throw the test hook three times with AGT's grenade key and left mouse, once each in high, middle and low throw. Throw one `HandGrenade`. Note whether the hook leaves the hand, flies, and whether it is removed from the inventory.
4. Run GA: CBA_A3, ACE3, AGT and `@aght_t08`, with ACE advanced throwing switched off as AGT's author advises. Repeat run G.
5. Repeat runs A and G on the dedicated server, and copy the server's and the client's RPT.
6. Copy every `AGHT_THROW` line into `result-<run>.txt` in this folder.

## Expected

- Run V: `ENGINE_FIRED`, `ENGINE_FIREDMAN`, `CBA_XEH_FIRED` and `SCAN_FOUND` for each throw.
- Run A, ACE throw: `CBA_XEH_FIRED`, `ACE_THROWABLETHROWN`, `ACE_FIREDPLAYER` and `SCAN_FOUND`; no `ENGINE_FIRED` or `ENGINE_FIREDMAN`. "Pick up" offered on the rested hook.
- Run G: `GESTURE` lines and `SCAN_FOUND`; whether any `ENGINE_*` or `CBA_XEH_FIRED` line appears is the open point, and any outcome is a result.
- Which machines log what on the dedicated server is recorded as seen.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods and versions | |
| Run V | |
| Run A | |
| Run G | |
| Run GA | |
| Dedicated server differences | |
| Pick-up offered (ACE / AGT) | |

[^r09]: research/09-cba-and-ace.md
[^r10]: research/10-throw-mods-launchers-buildings.md
