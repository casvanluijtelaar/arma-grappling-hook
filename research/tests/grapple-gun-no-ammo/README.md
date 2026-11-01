---
type: Research
title: "Engine test: a grapple gun that uses no ammunition"
description: "Compares a one-round magazine refilled by setAmmo with a magazine-less weapon fired by script, for a gun that holds one hook and cannot fire while it is out."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: a grapple gun that uses no ammunition

Settles the claims in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` for ITM-04, GUN-01, GUN-04 and US-028.

## What it checks

Approach A, `AGHT_gun_A`: a magazine `AGHT_mag_gunhook` of one round, `deleteIfEmpty = 0`, weapon `autoReload = 0`. The engine fires the round; script sets the ammo back to 1 with `setAmmo` when the hook is back.

1. After the shot the empty magazine stays in the gun (`handgunMagazine` still lists it, `weaponState` ammo 0).
2. Pulling the trigger while empty fires nothing and plays only the dry click.
3. The reload key does nothing (no other magazine), and no `Reloaded` event fires.
4. `setAmmo` back to 1 makes the gun fire again, with no reload animation.
5. Whether the player can drag the empty magazine out in the inventory screen, drop it, or put it in a crate; what `Put` and `Take` report.
6. Whether a second `AGHT_mag_gunhook` in the vest is loaded by the reload key while the hook is out (it would let the gun fire twice).

Approach B, `AGHT_gun_B`: the weapon lists no magazine. A `defaultAction` user action handler creates the hook projectile by script.

7. The player can raise and aim a weapon with no magazine.
8. `addUserActionEventHandler ["defaultAction", "Activate", ...]` fires when the trigger is pulled on an empty weapon.
9. A projectile made with `createVehicle` from the ammo class flies with `setVelocity`, keeps gravity, and raises `HitPart`. What `getShotParents` and `getShotInfo` say about it.
10. On a dedicated server, whether a second client sees the scripted hook fly.

## Record

- Game version (`productVersion`), branch, date.
- Mods: `@aght_t08` (from `../hook-projectile/addons`). Repeat once with CBA_A3 and ACE3 (versions).
- Setup: singleplayer for 1 to 9; dedicated server with two clients for 10.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer with `@aght_t08`, which the runner builds with HEMTT. The mission is `mission/`; when the runner's files are in it, `init.sqf` starts `mission/drive.sqf`, which places a wall 10 m ahead and does the steps below. Without the runner the mission runs by hand.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test grapple-gun-no-ammo -Setup sp -Mods hook-projectile/aght_t08
powershell -File research/tests/run-test.ps1 -Test grapple-gun-no-ammo -Setup sp -Mods cba,ace,hook-projectile/aght_t08
```

`drive.sqf` follows steps 1 to 5 of the manual run with `forceWeaponFire` for the trigger, `reload` for the reload key, and `AGHT_fnc_fireB` called directly for gun B's fire key (the function the `defaultAction` handler calls). Dragging the magazine in the inventory, whether the fire key itself raises `defaultAction` on an empty weapon, and a second client watching gun B are in-game checks. The `AGHT_GUN` lines are in `result.txt` in the run folder under `%TEMP%`.

The in-game checks run in manual mode:

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test grapple-gun-no-ammo -Setup sp -Mods hook-projectile/aght_t08 -Manual"
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test grapple-gun-no-ammo -Setup dedicated -Clients 2 -Mods hook-projectile/aght_t08 -Manual"
```

`manual.sqf` places the wall 10 m ahead and an empty ammo crate 2 m to the right (made once, by the singleplayer player or p1), and gives scroll actions to equip gun A, add a spare gun A magazine, equip gun B and log the gun state. On a dedicated server, a shot from p1's gun B is watched from p2 with two debug-console lines (Local Exec): on p1, a delayed shot; on p2, a logger of every hook near p1 for 25 s:

```
[] spawn { sleep 15; [] call AGHT_fnc_fireB; };
[] spawn { diag_log "AGHT_GUN p2 watch start"; private _p1 = (allPlayers select { name _x == "p1" }) select 0; private _t = time + 25; while { time < _t } do { { diag_log format ["AGHT_GUN p2 sees %1 at %2", typeOf _x, getPosASL _x]; } forEach (_p1 nearObjects ["AGHT_ammo_gunhook", 50]); sleep 0.02; }; diag_log "AGHT_GUN p2 watch end"; };
```

## Expected

- A: 1 to 4 hold; 5 shows the magazine can be taken out (a weakness to note); 6 shows the second magazine is loaded (a weakness to note).
- B: 7 and 8 hold; 9 shows `HitPart`; `getShotParents` is `[objNull, objNull]` unless set with `setShotParents` on the server; 10 is the open point.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | `@aght_t08` (HEMTT 1.23.1); then CBA_A3 (450814997), ACE3 (463939057) and `@aght_t08` |
| A1 empty magazine stays | yes: after the shot the gun holds `AGHT_mag_gunhook` with 0 rounds |
| A2 dry click only | yes: two more trigger pulls with the hook out fired nothing |
| A3 reload key with no spare | nothing changes; the empty magazine stays in the gun |
| A4 setAmmo refill fires again | yes: `setAmmo` puts the round back, and the gun fires again, three times in a row |
| A5 magazine can be removed / dropped / stored | see the manual run below: the inventory shows no magazine in the gun to drag |
| A6 spare magazine loads while hook out | yes: `reload` with a spare loaded it (`Reloaded`), so the gun had a round with its hook out; `Take` reported the spare taken from the uniform |
| B7 empty weapon raised and aimed | `AGHT_gun_B` is selected with no magazine (`weaponState` magazine empty); raised, aimed and fired by the user, see the manual run below |
| B8 defaultAction fires on empty weapon | yes, in the manual run below |
| B9 scripted projectile flies, HitPart, parents, info | flies at 80 m/s and raises `HitPart` on the wall with position, normal and surface; `getShotParents` is `[objNull, objNull]`. `HitPart` repeated about 40 times per shot as the slug slid down the wall face, 0.1 m lower each time. A second fire with the hook out was refused, and a fire after `B hook back` worked |
| B10 remote client sees scripted hook | see the manual run below |
| With ACE: differences | none in any row above |
| Notes | Approach A holds except that a spare magazine can be loaded while the hook is out. Approach B's handler must act on the first `HitPart` only. |

### Manual run: the inventory, the fire key and a second client

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with the manual runs above. The quotes are theirs. The runs' log lines, without the repeated `HITPART` lines of a slug sliding down the wall, are in [manual-2026-11-01-sp.txt](manual-2026-11-01-sp.txt) and [manual-2026-11-01-dedicated.txt](manual-2026-11-01-dedicated.txt).

| Check | Observed | Logged |
|---|---|---|
| Gun A: fire, then pull twice while the hook is out | "the first shot fired, then the second shot didn't; when I waited a while, I could shoot once again" | `firedA`, then `refilledA` 5 s later |
| Gun A's magazine in the inventory | "there is no magazine in the gun": the handgun row shows gun A with an empty magazine slot. The HUD shows "AGHT test gun A (1-round magazine)", the magazine as "AGHT hook" and 1 round (described from a screenshot and confirmed by the user) | `weaponState` and `handgunMagazine` hold `AGHT_mag_gunhook` with 1 round |
| Gun A dropped and picked up | "I can drop and pick up the gun"; afterwards it "still fires" | — |
| The fire key in the inventory | — | each left click in the inventory raised `defaultAction` |
| Gun B: raise, aim, fire, fire again | "works, as described, fires a hook, doesn't fire for 5 seconds, then fires again. There are no gun sounds or animations though" | `defaultAction` on `AGHT_gun_B` with no magazine, `B created`, `HITPART` on the concrete wall; every pull in the next 5 s `B refused: hook out` |
| Dedicated: p1 fires gun B by the trigger, seen from p1 | "on p1 I see it hit the wall" | `B created`, `HITPART` on the wall |
| Dedicated: p1's gun B shot seen from p2 | "I saw something come out of p1's gun for a frame or two, either it disappeared or traveled really fast"; on a second try, "again saw something for a frame or so on p2" | both times p2 logged the hook in two samples at one spot 1.35 m in front of p1 at eye height, not moving, and then no more. Those shots were fired while p1's window was in the background (one by `remoteExec` from p2, one by the delayed line); on p1 each was created and deleted in the same second, with no `HITPART`. A delayed shot fired at another time hit the wall, while p2's logger was not running |

Game version: 2.22.154089 Stable, Windows x64 · Mods: `@aght_t08` built by HEMTT · Date: 2026-11-01 · Setups: singleplayer; dedicated server with two clients. Not run: dragging a spare gun A magazine (A6 is covered by the unattended run).

With CBA_A3 (Workshop 450814997) and ACE3 (463939057) loaded, in singleplayer, the user saw "no difference it seems": gun A "fires once, then doesn't fire again, and fires again after 5 seconds", with "no magazine in the weapon even though it is loaded"; gun B "can fire once every 5 seconds, but no sounds or animations". The log shows the same events as without ACE. Log lines in [manual-2026-11-01-sp-ace.txt](manual-2026-11-01-sp-ace.txt).

[^r08]: research/08-engine-projectiles-and-sound.md
[^r14]: research/14-test-automation.md
