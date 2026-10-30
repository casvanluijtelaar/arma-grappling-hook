---
type: Research
title: "Engine test: a hook as a thrown and a fired projectile"
description: "Measures which projectile events a harmless thrown hook (grenade and shell simulation) and a harmless 40mm round raise, where they report landing and surface, and on which machines, and holds the shared aght_t08 test addon."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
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

1. In Eden on Stratis near Agia Marina, place one playable BLUFOR rifleman `p1` next to a two-storey building with a flat roof, and a second playable BLUFOR rifleman `p2` about 20 m away.
2. Save as `aght_hook_projectile.Stratis` and copy the files of `mission/` into the mission folder.

## Steps

1. Singleplayer as `p1`. Select the `AGHT test hook (shotGrenade)` throwable and throw it, three times each: onto the roof edge, against a wall face, onto open ground.
2. Same with `AGHT test hook (shotShell)`.
3. Fire `AGHT test 40mm hook` from the MX 3GL, three times each: at the roof edge, at a wall face, at the ground 30 m away. The magazine loading at all is result 5.
4. Dedicated server: `p1` repeats steps 1 to 3 with `p2` at 20 m, then with `p2` moved to 150 m.
5. Collect the RPT of the server and of both clients and read lines starting `AGHT_PROJ`.

## Expected

- shotGrenade: `FIRED`, then `DEFLECTED` lines (or none), then `REST` with a position and the surface under it, and `EXPLODE` at about 20 s; no `HITPART`.
- shotShell and 40mm: `FIRED`, `HITPART` with entity, position, normal and surface, then `DELETED` in the same second; no `REST`.
- `p2`'s RPT has `FIRED` lines at 20 m and none at 150 m.
- Whether `p2` or the server also logs `HITPART`, and at which position, is the open point; any value is a result.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods | |
| Setup | |
| shotGrenade: events seen, rest position vs. aim, surface | |
| shotShell thrown: events seen, HitPart position and normal | |
| 40mm: loads in MX 3GL (y/n), events seen | |
| Remote client at 20 m: FIRED / HITPART / position matches shooter | |
| Remote client at 150 m: FIRED / HITPART | |
| Server: FIRED / HITPART | |
| With ACE: differences | |
| Notes | |

[^r08]: research/08-engine-projectiles-and-sound.md
