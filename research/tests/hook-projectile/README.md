---
type: Research
title: "Engine test: a hook as a thrown and a fired projectile"
description: "Measures which projectile events a harmless thrown hook (grenade and shell simulation) and a harmless 40mm round raise, where they report landing and surface, and on which machines, and holds the shared aght_t08 test addon."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: a hook as a thrown and a fired projectile

Settles the claims in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` for THR-01, THR-02, GL-01 and ROPE-02:

1. A thrown magazine whose ammo has `simulation = "shotGrenade"` bounces and rests without raising `HitPart`, so its landing point must be read from where it comes to rest, or from `Deflected`.
2. A thrown or fired ammo with `simulation = "shotShell"`, `hit = 0` and `explosive = 0` raises `HitPart` on first contact with the hit object, position and surface normal, and is then deleted.
3. Projectile event handlers fire on the shooter's machine. Whether they also fire on other machines that see the shot (through their own `FiredMan` handler on the remote unit), and with the same position, is unknown.
4. `FiredMan` on a remote unit fires only within a range set by the ammo's `audibleFire` and `visibleFire`; with both at 0.5 a client 150 m away gets no event.
5. A custom muzzle added to `Throw` with `muzzles[] +=` throws like a grenade, and a magazine added to the `UGL_40x36` magazine well loads in the vanilla MX 3GL.

## The shared addon

`addons/aght_t08/config.cpp` is the test addon for every topic 8 test: `hook-projectile`, `grapple-gun-no-ammo`, `ai-hearing`, `hook-ground-item` and `vanilla-config-values`. Pack it to `@aght_t08/addons/aght_t08.pbo` with HEMTT, Addon Builder or any PBO packer, and record which. It holds only test classes, all prefixed `AGHT_`.

## Record

- Game version (`productVersion`), branch, date.
- Mods: `@aght_t08` only. Repeat once with CBA_A3 and ACE3 loaded (versions) to see whether ACE's advanced throwing changes the events.
- Setup: singleplayer first, then a **dedicated** server with two clients, as the wiki's local multiplayer testing describes (`loopback = true;` in server.cfg, BattlEye off, two game instances with `-showScriptErrors -noPause -window`).

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] with `@aght_t08`, which the runner builds with HEMTT (`-Mods hook-projectile/aght_t08`). The mission is `mission/`; when the runner's files are in it, `init.sqf` starts `mission/drive.sqf`. It runs on VR instead of Stratis: a flat-roofed `Land_Cargo_HQ_V1_F` is placed 15 m north of `p1`. Without the runner the mission runs by hand as the steps below describe.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test hook-projectile -Setup sp -Mods hook-projectile/aght_t08
powershell -File research/tests/run-test.ps1 -Test hook-projectile -Setup dedicated -Clients 2 -Mods hook-projectile/aght_t08
```

`drive.sqf`, in place of the player (a script cannot aim, so the roof-edge throws are left out):

1. `p1` throws each test hook (`AGHT_muzzle_hook_grenadeSim`, `AGHT_muzzle_hook_shellSim`) with `forceWeaponFire`, facing north (the building), south and east (open ground).
2. `p1` loads `AGHT_mag_hook_40mm` into the MX 3GL with `addWeaponItem` and fires it level, north (into the building) and south (open ground).
3. On the dedicated server, `p2` stands 20 m east of `p1` for one round of steps 1 and 2, then 150 m east for another.

Every machine logs `AGHT_PROJ` lines; they are in `result.txt` in the run folder under `%TEMP%`. The ACE repeat is not run.

## Expected

- shotGrenade: `FIRED`, then `DEFLECTED` lines (or none), then `REST` with a position and the surface under it, and `EXPLODE` at about 20 s; no `HITPART`.
- shotShell and 40mm: `FIRED`, `HITPART` with entity, position, normal and surface, then `DELETED` in the same second; no `REST`.
- `p2`'s RPT has `FIRED` lines at 20 m and none at 150 m.
- Whether `p2` or the server also logs `HITPART`, and at which position, is the open point; any value is a result.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | `@aght_t08`, built with HEMTT 1.23.1 |
| Setup | singleplayer on VR; dedicated server with two clients on one machine |
| shotGrenade: events seen, rest position vs. aim, surface | `FIRED`, no `HITPART`, no `DEFLECTED`; `REST` about 31 m out within 4 s on the VR ground; `EXPLODE` and `DELETED` at 20 s |
| shotShell thrown: events seen, HitPart position and normal | at the building: `HITPART` on `Land_Cargo_HQ_V1_F` at 6.8 m, normal `[0,-1,0]`, surface `armour_plate`; it then fell to rest at the foot of the wall and was deleted at 30 s (its `timeToLive`). On open ground: `HITPART` at 18 m, normal `[0,0,1]`, deleted in the same frame |
| 40mm: loads in MX 3GL (y/n), events seen | yes (loaded with `addWeaponItem`). Into the building: `HITPART` at 6.6 m, then it fell to rest at the wall's foot instead of being deleted. Over open ground: `HITPART` at 51 m, deleted in the same frame |
| Remote client at 20 m: FIRED / HITPART / position matches shooter | `FIRED` for every shot and throw that went off (8 of 8). `HITPART` for ground hits only, within 0.2 m of the shooter's position at 18 m and 0.6 m at 51 m, along the line of fire; none for hits on the building |
| Remote client at 150 m: FIRED / HITPART | `FIRED` for all six shots and throws that went off (two throws did not leave the hand); `HITPART` for ground hits only, within 0.7 m of the shooter's at 67 m |
| Server: FIRED / HITPART | `FIRED` for every shot; `HITPART` for ground hits only |
| With ACE: differences | not run |
| Notes | Some throws sent with `forceWeaponFire` did not leave the hand: one of six in singleplayer, two of six in the 150 m round, none in the 20 m round. One ground `HITPART` was logged by the server only. |

Notes:

- `FiredMan` on a remote unit reached a client 150 m away for a hook with `audibleFire` and `visibleFire` 0.5, against the expectation of none.
- `HitPart` on an object (the building) was raised only on the shooter's machine; on the ground it was raised on every machine.

[^r08]: research/08-engine-projectiles-and-sound.md
[^r14]: research/14-test-automation.md
