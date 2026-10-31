---
type: Research
title: "Engine test: a missed hook as an item on the ground"
description: "Checks that a hook magazine put in a ground weapon holder by the server is seen by every client and by players who join later, can be picked up by any player through the inventory, and that the pickup and the empty holder can be detected."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: a missed hook as an item on the ground

Settles the claims in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` for THR-03, GL-02 and US-016:

1. A holder created on the server with `createVehicle` and filled with `addMagazineCargoGlobal` shows the same content on every client and to a player who joins later.
2. Any player takes the hook from it through the inventory screen, and gets the magazine class it holds (the thrown hook, or the 40mm grapple round).
3. The `Take` event on the taking player names the item and the holder, so the mod can tie a pickup to its rope.
4. A holder that is emptied deletes itself (`forceSupply`), and the server sees its `Deleted` event.
5. Which holder classes exist and behave: `GroundWeaponHolder`, `GroundWeaponHolder_Scripted`, `WeaponHolderSimulated` (physics, falls), `WeaponHolderSimulated_Scripted`.

## Record

- Game version (`productVersion`), branch, date.
- Mods: `@aght_t08` (from `../hook-projectile/addons`). Repeat once with CBA_A3 and ACE3 (versions).
- Setup: **dedicated** server, two clients, then a third client that joins after the drops.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] on a dedicated server with `@aght_t08`, which the runner builds with HEMTT; clients 1 and 2 from the start and client 3 joining in progress. The mission is `mission/`; when the runner's files are in it, `init.sqf` starts `mission/drive.sqf` on every machine. Without the runner the mission runs by hand.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test hook-ground-item -Setup dedicated -Clients 2 -LateClients 1 -Mods hook-projectile/aght_t08
powershell -File research/tests/run-test.ps1 -Test hook-ground-item -Setup dedicated -Clients 2 -LateClients 1 -Mods cba,ace,hook-projectile/aght_t08
```

`drive.sqf`:

1. The server makes the five drops of step 1 itself, 3 to 15 m east of client 1, instead of client 1 asking for them.
2. Clients 1 and 2 run `AGHT_fnc_look` at each drop; then client 3 joins and does the same.
3. Client 2 stands 1.5 m from each holder and takes its hook with the `TakeMagazine` action instead of the inventory.
4. The server looks at each drop again.

Whether a vanilla Take action shows on a holder's scroll menu is an in-game check. The `AGHT_DROP` lines are in `result.txt` in the run folder under `%TEMP%`.

## Expected

- `DROPPED` on the server with `isClass=true` for the classes that exist.
- `LOOK` on clients 1, 2 and 3 lists each holder with one hook.
- `TAKE item=AGHT_mag_hook_grenadeSim` (or `AGHT_mag_hook_40mm`) on client 2, with the holder as `from`.
- `HOLDER DELETED` on the server for each holder once emptied.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | `@aght_t08` (HEMTT 1.23.1); then CBA_A3, ACE3 and `@aght_t08`; the same results |
| Holder classes present | all four: `GroundWeaponHolder`, `GroundWeaponHolder_Scripted`, `WeaponHolderSimulated`, `WeaponHolderSimulated_Scripted` |
| Content seen on client 1 / 2 / JIP client 3 | every holder with its one hook, on all three; local only on the server |
| Pickup by client 2: item received, TAKE line | from the two `GroundWeaponHolder`s (one grenade hook, one 40mm hook): `Take` fired on client 2 with the holder as `from`. From `GroundWeaponHolder_Scripted`, `WeaponHolderSimulated` and `WeaponHolderSimulated_Scripted`: no `Take`, and the hook was still there at the server's last look |
| Holder deleted when empty (per class) | both `GroundWeaponHolder`s deleted themselves on the server when emptied, in the same second as the `Take` |
| Simulated holder falls and rests | yes: the `WeaponHolderSimulated` made 3 m up was on the ground on every machine |
| Vanilla Take action on holder | not run (in-game check) |
| Notes | Why `TakeMagazine` did not take from the three other holders is not settled: the script's own lookup of the holder returned null for the two that did work, so its targeting is not reliable. A pickup through the inventory is the in-game check. |

[^r08]: research/08-engine-projectiles-and-sound.md
[^r14]: research/14-test-automation.md
