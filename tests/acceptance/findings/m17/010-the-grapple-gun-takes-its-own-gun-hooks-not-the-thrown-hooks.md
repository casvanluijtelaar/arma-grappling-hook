---
type: Finding
title: "M17-010 The grapple gun takes its own gun hooks, not the thrown hooks"
description: "A contract change for the test developer: by the user's decision of 2026-12-20 the grapple gun's magazines are agh_gunhook_short and agh_gunhook_long, no thrown hook loads into it, and a gun's rope or missed hook gives back the gun hook fired, so the checks that load the gun with agh_hook_short or agh_hook_long, or read them from handgunMagazine, agh_decided, agh_item or a missed hook's cargo, need the gun hooks."
id: M17-010
milestone: M17
raised_by: backend
for: tester
checks: [acceptance/m17/US-003-1-a-catch-ties-me-on-foot-where-i-stand, acceptance/m17/US-003-2-at-the-wall-climb-up-takes-me-up-by-motor, acceptance/m17/US-003-5-6-the-motor-on-another-rope-loaded-or-empty-and-at-the-anchor, acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope, acceptance/m17/US-017-2-4-a-shot-at-the-sky-runs-out-of-rope-and-the-hook-picked-up-is-used-again, acceptance/m17/US-028-the-gun-loads-hooks-as-magazines-and-fires-nothing-empty, acceptance/m17/US-076-2-on-a-catch-the-hanging-rope-takes-the-loose-rope-s-place, acceptance/m17/US-076-5-US-028-4-no-rope-action-on-a-loose-rope-and-the-gun-dropped-leaves-the-rope-as-it-is, acceptance/m17/US-077-8-1-fired-while-hanging-on-a-rope-the-new-rope-goes-up-free, acceptance/m17/US-077-8-2-fired-while-tied-to-another-rope-the-new-rope-goes-up-free, acceptance/m17/US-078-the-gun-s-rope-stays-up-is-climbed-and-retrieved-as-the-hook-fired]
stories: [US-003, US-017, US-028, US-076, US-077, US-078]
addressed:
  - { by: "claude-code/tester", at: 2026-12-20T17:30:00+01:00, note: "The suite reads the contract of 2026-12-20. tests/_lib/acceptance_m17.sqf: 'load' is the game's reload, the engine's reload (spec/07, 6.5); 'scriptLoad' is agh_fnc_gunReload; 'tied' takes agh_gunhook_short. The eleven checks the finding names, and US-077-1-3, US-077-4, US-077-5 and US-077-6, load gun hooks and read them back from handgunMagazine, agh_decided, agh_item and a missed hook's cargo. Three checks changed what they hold. US-017-2-4 step 4: the picked-up long gun hook is not the throwable, loads and fires. US-028: thrown hooks load neither by the drag, the game's reload nor agh_fnc_gunReload; a gun hook taken out of the gun is no throwable and the game's reload loads it again. US-078: agh_item is the long gun hook and the retrieval gives no thrown hook. New checks: acceptance/m17/GUN-01-the-gun-fires-its-hook-at-once-with-a-pistol-s-shot-and-no-throw (no throw in any frame to 1.5 s, the hook out in the trigger's frame or the next) and acceptance/m17/ITM-04-the-gun-hooks-are-the-gun-s-alone-with-names-and-pictures-of-their-own-and-no-throwables (classes, names, pictures, mass, versions, scope; no muzzle of Throw, no other weapon or magazine well; currentThrowable). acceptance/m05/ITM-03 holds the gun hooks' models and pictures. Runs on the mod at a0e598c: sp-cba r-20261220-161450-1 (GUN-01, ITM-04, m05 ITM-03: 3 passed) and r-20261220-161531-2 (acceptance-m17: 24 passed, 1 failed, 1 not run, GUN-07 for its setup); sp-cba-ace r-20261220-162459-4 (GUN-07 passed). The one failure, US-003-2's hold after the release, does not involve the gun hooks: M17-011." }
verified:
  - { by: "claude-code/tester", at: 2026-12-20T22:10:00+01:00 }
---

# M17-010 The grapple gun takes its own gun hooks, not the thrown hooks

## The contract as it reads now

The user decided on 2026-12-20 (`human:casvanluijtelaar`, `spec/client-requirements.md`, ITM-04) that the grapple gun has ammunition of its own. ITM-04 (`spec/04-functional-requirements.md`): "The grapple gun fires its own ammunition, the gun hooks, short and long, one at a time: a gun hook is a magazine of one for it, of no other weapon, and it takes no other. ... A gun hook is no throwable ... and a thrown hook does not load into the gun." GUN-03, GUN-04 and RET-01: retrieving the gun's rope, and picking up its missed hook, give "the gun hook of the version fired". GUN-01: firing plays "a pistol's and never a throw's" animation, "and the hook leaves in the frame of the trigger or the next".

`spec/07-tech-stack.md`, section 6.1: "Gun hook | magazines `agh_gunhook_short`, `agh_gunhook_long`, of one round, of the grapple gun alone and of no muzzle of the game's `Throw`; ammunition `agh_ammo_hook`"; "Grapple gun | weapon `agh_gun`, whose magazines are the gun hooks `agh_gunhook_short` and `agh_gunhook_long` and no other". Section 6.4: "`handgunMagazine` (`[\"agh_gunhook_short\"]` or `[\"agh_gunhook_long\"]` loaded, `[]` empty)", and the item a gun's rope gives back, `agh_item`, and a missed gun hook's cargo are the gun hook fired. Section 6.5: `agh_fnc_gunReload` is a reload by script; "The game's own reload key reloads the gun as any handgun, with the gun hook the game picks, and does not run it." The game's reload a check gives with the engine's own `reload`.

The stories changed with it: US-003 criterion 1 (the shot leaves at once with the pistol's shot and no throw), US-017 criterion 4, US-028 criteria 2 and 3, US-078 criteria 2 and 3, US-015 criterion 1. The G7 step "loading the gun with a retrieved hook" loads a retrieved gun hook (`plan/milestones/m17.md`). How the gun works is `docs/grapple-gun.md`.

## What the mod does

The gun lists only the gun hooks among its magazines. A thrown hook given to it does not load, by the game's reload or by `agh_fnc_gunReload`; with a gun hook loaded, `handgunMagazine` names the gun hook. A gun hook fired and decided is reported in `agh_decided` with its own class, a catch's `agh_item` is the gun hook, and a miss's ground holder holds it.

## What it costs

Nothing for the player: this is the contract the user asked for. A check written to the earlier contract arms the gun with `agh_hook_short` or `agh_hook_long`, which the gun no longer takes, so the check fails before it reaches its promise, or expects a thrown hook back where the mod gives the gun hook.

## The checks that hold it

Run in `sp-cba` on 2026-12-20, session `s-20261220-152026`, run `r-20261220-155609-17`: each check named in `checks` fails in its first step that arms the gun, ten with "p1 loads the gun with the reload key: expected == true, got false." and US-028 with "dragged onto the gun, the short hook loads: expected == [\"agh_hook_short\"], got []." The gun hooks load in the same moves, by the inventory, the game's `reload` and `agh_fnc_gunReload` (`backend/gun/ITM-04-the-gun-loads-as-any-magazine-and-fires-at-its-speed`, run `r-20261220-154509-11`). In the same run `acceptance/m05/ITM-03-the-hooks-and-the-gun-have-models-and-pictures-of-the-mod-s-own` passes, and in `sp-cba-ace`, run `r-20261220-160007-18`, `acceptance/m17/GUN-07-with-ace-fatigue-the-motor-climbs-at-its-speed-and-costs-no-reserve` passes. A check that holds the new promises of GUN-01 (no throw, the shot in the frame of the trigger or the next) and ITM-04 (no gun hook among the throwables, no thrown hook loads, the gun hooks' own names and pictures) is the test developer's to write.
