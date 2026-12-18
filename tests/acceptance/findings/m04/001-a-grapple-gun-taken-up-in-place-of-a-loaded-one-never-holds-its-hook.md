---
type: Finding
title: "M04-001 A grapple gun taken up in place of a loaded one never holds its hook"
description: "On the mod of main at be991c3, a player whose grapple gun is loaded and who takes another gun in its place, from a weapon holder with the game's take action or by a script in one frame, holds an empty gun that never loads, while the server has it LOADED."
id: M04-001
milestone: M04
raised_by: tester
for: backend
checks: [acceptance/m04/ITM-04-a-gun-taken-up-in-place-of-the-loaded-one-holds-its-hook-and-fires]
stories: [US-028]
addressed:
  - by: claude-code/backend
    at: 2026-12-18T15:45:00Z
    note: "A unit that goes on carrying a gun the server has LOADED but that holds no round at two of the server's looks in a row has it loaded again, and the hook is put in at once, with no magazine load (ITM-04; docs/grapple-gun.md, One hook). backend/gun/ITM-04-a-gun-swapped-for-the-loaded-one-loads fails without it (r-20261218-153217-1) and passes with it (r-20261218-153503-7); the check passed in sp-cba (r-20261218-153522-8)."
verified:
  - by: claude-code/tester
    at: 2026-12-18T15:53:00Z
---

# M04-001 A grapple gun taken up in place of a loaded one never holds its hook

## The promise

ITM-04 (`spec/04-functional-requirements.md`): "The grapple gun needs nothing to fire but its own hook." ITM-04 (`spec/client-requirements.md`): "It holds one hook on its line, and cannot fire again until that hook is back in the gun." `docs/grapple-gun.md`: "The server's word alone loads the hook: on `LOADED` it calls `agh_fnc_clGunLoad` on the carrier's machine, which puts the hook in the gun with one round", and "A unit that takes one up whose own hook is not out has it `LOADED`, so a gun from the arsenal, a crate or the editor is loaded within half a second."

## What the mod does

In `sp-cba`, on the mod of `main` at `be991c3`, p1 stands on the ground with no hook out. It carries no gun for 2 s, then takes one up, and the gun is loaded: the server has it `LOADED` and p1's gun holds one round. Then p1 takes another, empty `agh_gun` in place of that loaded one, two ways:

| Case | How the gun is taken up | 3 s later: p1's gun | rounds | gun state p1 reads | the server's gun state |
|---|---|---|---|---|---|
| crate | the game's take action (`action ["TakeWeapon", holder, "agh_gun"]`) from a weapon holder beside p1; the loaded gun goes into the holder with its one round | `agh_gun`, in hand | 0 | `LOADED` | `LOADED` |
| script | `removeWeapon "agh_gun"` and `addWeapon "agh_gun"` in one frame | `agh_gun`, in hand | 0 | `LOADED` | `LOADED` |

So the trigger launches nothing. Run `r-20261218-152455-3`, both cases, and `r-20261218-152408-2`, the crate case. Before the check was written, in the same session: a gun swapped by a script in one frame was still empty 40 s later with the server's state `LOADED` throughout (`shakedown exec`, session `s-20261218-150520`; p1 then still hung on a rope a check had left up). The same take-up with 2 s of no gun between loads the gun within the check's ceiling every time.

The suite met it first by chance: `acceptance/m04/US-028-1-the-trigger-launches-nothing-while-the-hook-is-out` gives p1 a gun at its start right after a check that ended with p1's gun loaded, and failed before any step of its own with "the gun holds its hook" not met within 10 s, the server having the gun `LOADED` (`r-20261218-150607-1`); it passed on its run again (`r-20261218-152455-3`). `US-013-3` failed the same way once in each of the two full runs before (`tests/acceptance/coverage/m04.md`).

## What it costs the player

A player who swaps their grapple gun for another at a crate, or whose loadout a mission or arsenal script gives again, carries a gun that clicks dry for the rest of the mission, though nothing says its hook is out: they count on it at a wall and it does not fire. US-028's player wants "to know at once when the grapple gun cannot fire, so that I do not count on it under fire."

## The check

`acceptance/m04/ITM-04-a-gun-taken-up-in-place-of-the-loaded-one-holds-its-hook-and-fires`, tagged `M04-001`, in `sp-cba`, `sp-cba-ace` and the `dedicated-hc-*` setups: it fails with "each gun taken up in place of the loaded one holds its hook within 3 s and fires". Its evidence holds, for each case, p1's handgun, its rounds, the gun state p1 reads, its magazines and the server's gun state 3 s after the take-up.
