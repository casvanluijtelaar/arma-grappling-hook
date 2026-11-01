---
type: Research
title: "Mod test: which events a thrown hook raises under ACE and Animated Grenade Throwing"
description: "Logs the engine, CBA XEH and ACE events and a projectile scan for a test throwable thrown the vanilla way, with ACE advanced throwing and with Animated Grenade Throwing, in singleplayer and on a dedicated server."
status: stable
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

The in-game checks run in manual mode:

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test throw-mod-hook -Setup sp -Mods cba,ace,hook-projectile/aght_t08 -Manual"
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test throw-mod-hook -Setup sp -Mods cba,agt,hook-projectile/aght_t08 -Manual"
```

`manual.sqf` starts `throw_probe.sqf`, so every event shows in the chat and the RPT as an `AGHT_THROW` line, and adds a scroll action that gives five more test hooks. The player selects "AGHT hook G" as their throwable and throws it with the mod's own key. ACE's interaction key is set under Options, Controls, Configure Addons, ACE Interaction. Two debug-console lines (Local Exec) help: one puts a red arrow over every test hook within 50 m, the other counts the hooks carried:

```
{ private _m = createVehicle ["Sign_Arrow_Large_F", [0,0,0], [], 0, "CAN_COLLIDE"]; _m setPos ((getPos _x) vectorAdd [0, 0, 1]); } forEach (player nearObjects ["AGHT_ammo_hook_grenadeSim", 50]);
hint format ["hooks: %1", {_x == "AGHT_mag_hook_grenadeSim"} count magazines player];
```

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
| Run A | vanilla throw: the same plus `ACE_FIREDPLAYER`; no `ACE_THROWABLETHROWN`. ACE's own throw: see manual run A below |
| Run G | vanilla throw with AGT loaded: `ENGINE_FIREDMAN`, `ENGINE_FIRED`, `CBA_XEH_FIRED`, 1.2 s after the gesture; no `SCAN_FOUND` within 15 m. AGT's own throw: see manual run G below |
| Run GA | as run G plus `ACE_FIREDPLAYER`, with ACE advanced throwing left on |
| Dedicated server differences | not run |
| Pick-up offered (ACE / AGT) | see manual runs A and G below |

Notes:

- Of the three `forceWeaponFire` calls on the hook's muzzle, one threw in runs V and A and two in runs G and GA; the `HandGrenade` threw every time. That is how the script throws, not a property of the mods.
- With AGT loaded, the throw left the hand 1.2 s after the gesture instead of 0.54 s, so AGT changes the vanilla throw too.

### Manual run A: ACE's own throw and pick-up

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with the first manual command above. The quotes are theirs. The run's log lines, without the idle `GESTURE` lines, are in [manual-2026-11-01-ace.txt](manual-2026-11-01-ace.txt).

| Check | Observed | Logged |
|---|---|---|
| The test hook in the throwable slot | shows as "AGHT hook G" | — |
| ACE throw (Shift+G, left mouse) | "it left my hand and flew" | `ACE_FIREDPLAYER`, `CBA_XEH_FIRED`, `ACE_THROWABLETHROWN`, `SCAN_FOUND`; no `ENGINE_FIRED` or `ENGINE_FIREDMAN`. When Shift+G readies the throw, `SCAN_FOUND` already sees a hook standing still at the hand |
| Vanilla throw (G) with ACE loaded | thrown | `ENGINE_FIREDMAN`, `ENGINE_FIRED`, `ACE_FIREDPLAYER`, `CBA_XEH_FIRED`, `SCAN_FOUND`; no `ACE_THROWABLETHROWN`, as in run A above |
| Thrown hook on the ground | it "explodes and disappears after a while" | `PROJ_DELETED` 58 s after one ACE throw and 20 s after one vanilla throw |
| Pick-up in the scroll menu | none offered, for hooks thrown either way | — |
| Pick-up in ACE interaction | offered on a hook thrown with Shift+G, and it picks the hook up. The first tries were made before the user could open ACE interaction (no Windows key over Shadow PC; rebound under Configure Addons) | — |
| What the pick-up gives back | "pick up did not give it back to me". Counted with the console line: "I had 2, threw one with Shift+G, had 1, picked it up, still had 1" | the ACE throw at 07:57:03 (RPT clock); no `PROJ_DELETED` for it was logged before the run was stopped. "Give me 5 more test hooks" was used 13 s before that throw, so the count of 2 may have been taken before it |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997), ACE3 (463939057), `@aght_t08` built by HEMTT, as subscribed on 2026-11-01 · Date: 2026-11-01 · Setup: singleplayer.


### Manual run G: Animated Grenade Throwing's own throw

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with the second manual command above. The quotes are theirs. The run's log lines, without the idle `GESTURE` lines, are in [manual-2026-11-01-agt.txt](manual-2026-11-01-agt.txt).

| Check | Observed | Logged |
|---|---|---|
| AGT's keys (Configure Addons) | Throw grenade: left mouse; Initiate grenade: right mouse; throw type: mouse wheel; throw force: Shift + mouse wheel; Laying trap: Caps Lock | — |
| AGT throw of the test hook | "it left the hand and threw, some weird explosion noise happened when I initiated it" | gestures `agt_grenade_in`, `agt_grenade_wait_2`, `agt_grenade_initiate_2`, `agt_grenade_swing_2`, `agt_grenade_throw_2`; `SCAN_FOUND` at the initiate, the hook attached to the player; no `ENGINE_FIRED`, `ENGINE_FIREDMAN` or `CBA_XEH_FIRED`, and no other event when it left the hand. An earlier sequence ended in `agt_grenade_out` without a throw |
| Pick-up of the thrown hook | "no option to pick it up" | — |
| Thrown hook on the ground | "grenade exploded after a while" | `PROJ_DELETED` 79 s after the initiate |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997), Animated Grenade Throwing (2935338016), `@aght_t08` built by HEMTT, as subscribed on 2026-11-01 · Date: 2026-11-01 · Setup: singleplayer. Not run: AGT's other throw types and forces, a vanilla throw with AGT loaded (run G above), and both mods together.

[^r09]: research/09-cba-and-ace.md
[^r10]: research/10-throw-mods-launchers-buildings.md
[^r14]: research/14-test-automation.md
