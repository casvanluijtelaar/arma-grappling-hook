---
type: Research
title: "Mod test: which events a thrown hook raises under ACE and Animated Grenade Throwing"
description: "Logs the engine, CBA XEH and ACE events and a projectile scan for a test throwable thrown the vanilla way, with ACE advanced throwing and with Animated Grenade Throwing, in singleplayer and on a dedicated server."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: r09, resource: "research/09-cba-and-ace.md", read: 2026-10-30 }
  - { id: r10, resource: "research/10-throw-mods-launchers-buildings.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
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

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR with `@aght_t08`, which the runner builds with HEMTT. Its `init.sqf` runs `throw_probe.sqf`, then throws three test hooks and one `HandGrenade` with `forceWeaponFire` on the throw muzzle, the vanilla way, and ends the run.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test throw-mod-hook -Setup sp -Mods cba,hook-projectile/aght_t08
powershell -File research/tests/run-test.ps1 -Test throw-mod-hook -Setup sp -Mods cba,ace,hook-projectile/aght_t08
powershell -File research/tests/run-test.ps1 -Test throw-mod-hook -Setup sp -Mods cba,agt,hook-projectile/aght_t08
powershell -File research/tests/run-test.ps1 -Test throw-mod-hook -Setup sp -Mods cba,ace,agt,hook-projectile/aght_t08
```

These are runs V, A, G and GA with the vanilla throw only. ACE's own throw (Shift+G, left mouse), AGT's grenade key and its high, middle and low throws, ACE's "Pick up" on a rested hook, switching ACE advanced throwing off for GA, and the dedicated server repeats need the keys and are in-game checks. The `AGHT_THROW` lines are in `result.txt` in the run folder under `%TEMP%`.

## Expected

- Run V: `ENGINE_FIRED`, `ENGINE_FIREDMAN`, `CBA_XEH_FIRED` and `SCAN_FOUND` for each throw.
- Run A, ACE throw: `CBA_XEH_FIRED`, `ACE_THROWABLETHROWN`, `ACE_FIREDPLAYER` and `SCAN_FOUND`; no `ENGINE_FIRED` or `ENGINE_FIREDMAN`. "Pick up" offered on the rested hook.
- Run G: `GESTURE` lines and `SCAN_FOUND`; whether any `ENGINE_*` or `CBA_XEH_FIRED` line appears is the open point, and any outcome is a result.
- Which machines log what on the dedicated server is recorded as seen.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods and versions | CBA_A3 (Workshop 450814997, v3.19.0), ACE3 (463939057), Animated Grenade Throwing (2935338016), `@aght_t08` (HEMTT 1.23.1); as subscribed on 2026-10-31 |
| Run V | vanilla throw of the hook: `ENGINE_FIREDMAN`, `ENGINE_FIRED`, `CBA_XEH_FIRED` and `SCAN_FOUND`, 0.54 s after the `gesturethrowgrenade` gesture; the same events for the `HandGrenade` |
| Run A | vanilla throw: the same plus `ACE_FIREDPLAYER`; no `ACE_THROWABLETHROWN`. ACE's own throw: not run |
| Run G | vanilla throw with AGT loaded: `ENGINE_FIREDMAN`, `ENGINE_FIRED`, `CBA_XEH_FIRED`, 1.2 s after the gesture; no `SCAN_FOUND` within 15 m. AGT's own throw: not run |
| Run GA | as run G plus `ACE_FIREDPLAYER`, with ACE advanced throwing left on |
| Dedicated server differences | not run |
| Pick-up offered (ACE / AGT) | not run |

Notes:

- Of the three `forceWeaponFire` calls on the hook's muzzle, one threw in runs V and A and two in runs G and GA; the `HandGrenade` threw every time. That is how the script throws, not a property of the mods.
- With AGT loaded, the throw left the hand 1.2 s after the gesture instead of 0.54 s, so AGT changes the vanilla throw too.

[^r09]: research/09-cba-and-ace.md
[^r10]: research/10-throw-mods-launchers-buildings.md
[^r14]: research/14-test-automation.md
