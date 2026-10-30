---
type: Research
title: "Engine test: a missed hook as an item on the ground"
description: "Checks that a hook magazine put in a ground weapon holder by the server is seen by every client and by players who join later, can be picked up by any player through the inventory, and that the pickup and the empty holder can be detected."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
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

1. Pack and load `@aght_t08` as `../hook-projectile/README.md` describes.
2. In Eden on VR, place three playable BLUFOR riflemen 5 m apart. Save as `aght_hook_ground.VR`, copy `mission/` into the mission folder, and run it on the dedicated server.

## Steps

1. With clients 1 and 2 in, client 1 runs in the debug console (Local Exec), moving a few metres between lines so the holders do not overlap. The mission has no `CfgRemoteExec`, so the call reaches the server:
   `["GroundWeaponHolder", "AGHT_mag_hook_grenadeSim", player getRelPos [3, 90]] remoteExec ["AGHT_fnc_drop", 2];`
   Then the same with `GroundWeaponHolder_Scripted`, `WeaponHolderSimulated` (dropped from 3 m: `(player getRelPos [3, 90]) vectorAdd [0,0,3]`) and `WeaponHolderSimulated_Scripted`, and one `GroundWeaponHolder` with `AGHT_mag_hook_40mm`.
2. On both clients run `[getPosATL player] call AGHT_fnc_look;` near each holder.
3. Client 3 joins. Run the same look on client 3.
4. Client 2 opens each holder (inventory key while looking at it) and takes the hook. Note whether a vanilla "Take" action appears on the holder's scroll menu without opening the inventory.
5. Read RPT lines starting `AGHT_DROP` on the server and the three clients.

## Expected

- `DROPPED` on the server with `isClass=true` for the classes that exist.
- `LOOK` on clients 1, 2 and 3 lists each holder with one hook.
- `TAKE item=AGHT_mag_hook_grenadeSim` (or `AGHT_mag_hook_40mm`) on client 2, with the holder as `from`.
- `HOLDER DELETED` on the server for each holder once emptied.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods | |
| Holder classes present | |
| Content seen on client 1 / 2 / JIP client 3 | |
| Pickup by client 2: item received, TAKE line | |
| Holder deleted when empty (per class) | |
| Simulated holder falls and rests | |
| Vanilla Take action on holder | |
| Notes | |

[^r08]: research/08-engine-projectiles-and-sound.md
