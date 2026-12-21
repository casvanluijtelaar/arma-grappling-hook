---
type: Finding
title: "M17-016 The weapon key function a check presses is not in the contract's functions"
description: "A contract gap for the backend: docs/climbing.md and M17-013 name agh_fnc_weaponKey [unit, \"primary\" | \"handgun\"] as the press of the player's own weapon keys on the rope, the one way a check can press them, but spec/07-tech-stack.md, section 6.5, which lists the functions a check calls, does not."
id: M17-016
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-003-4-the-gun-put-away-halfway-up-climbs-by-hand-and-drawn-again-by-motor]
stories: [US-003, US-008]
addressed:
  - { by: "claude-code/backend", at: 2026-12-21T00:45:00+01:00, note: "spec/07-tech-stack.md, section 6.5, lists agh_fnc_weaponKey [unit, \"primary\" | \"handgun\"] with CLB-03 and GUN-07: the press of the player's own key for that weapon on a rope, holding still or climbing by hand or by motor, which selects that weapon and has the hold play the switch; it answers true if it switched and false, changing nothing, with no such weapon carried or that weapon already in hand; a check presses the key by it. The table's lead says that it is the one function of 6.5 that returns a result. No mod change. Check: US-003-4 passed in sp-cba, run r-20261221-003135-1." }
verified:
  - { by: "claude-code/tester", at: 2026-12-21T01:46:00+01:00 }
---

# M17-016 The weapon key function a check presses is not in the contract's functions

## The promise

CLB-03 and GUN-07, as M17-013 quotes them: "on a rope the player's own keys for the primary weapon and the sidearm switch to that weapon, holding still and while climbing by hand or by motor". `docs/climbing.md`, "Weapons on the rope": "the hold reads the two keys itself, a press each (`inputAction` of `SwitchPrimary` and `SwitchHandgun`, with no dialog open), and selects that weapon (`agh_fnc_weaponKey [unit, "primary" | "handgun"]`)", and its table of functions lists it. M17-013: "`agh_fnc_weaponKey [unit, "primary" | "handgun"]` is the switch a key press takes."

`spec/07-tech-stack.md`, section 6.7, "Actions are called, not pressed": "A check calls the functions of 6.5". Section 6.5 does not list `agh_fnc_weaponKey`.

## What the mod does

`agh_fnc_weaponKey` switches as the docs say: on the rope by motor it answers `true` and the rifle is in hand, by hand it answers `true` and the gun is in hand, and holding still the same (`acceptance/m17/US-003-4`, run `r-20261220-235132-2`, passed).

## What it costs

Nothing for the player. A check cannot press the game's `SwitchPrimary` key, and `selectWeapon`, which the docs say plays the switch the same way, switched where the user's key did not (M17-013). Without the function in the contract, the one stand-in for the key that holds the user's fault rests on a document that section 6.7 does not name as what a check calls.

## The check that holds it

`acceptance/m17/US-003-4-the-gun-put-away-halfway-up-climbs-by-hand-and-drawn-again-by-motor` presses both keys by `agh_fnc_weaponKey` (`tests/acceptance/docs/m17-suite.md`, "The player's keys and the mouse").
