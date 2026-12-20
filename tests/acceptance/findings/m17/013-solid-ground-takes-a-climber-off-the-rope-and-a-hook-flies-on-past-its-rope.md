---
type: Finding
title: "M17-013 Solid ground takes a climber off the rope, and a hook flies on past its rope"
description: "A contract change for the test developer: by the user's decisions of 2026-12-20 a climber whose feet come down on solid ground is off the rope as at its foot, with no holder on foot, agh_onFoot or ON_FOOT; a hook's rope does not stop it in flight; a climb stops at a surface the posed rope runs through; the player's own weapon keys switch weapons on the rope; the sideways speed is 1.2 m/s; and US-079 is deprecated for US-080."
id: M17-013
milestone: M17
raised_by: backend
for: tester
checks: [acceptance/m17/CLB-16-standing-tied-a-vehicle-or-unconsciousness-frees-the-rope-at-once, acceptance/m17/GUN-02-2-fired-while-standing-tied-on-a-ledge-the-new-rope-goes-up-free-and-i-stay-tied, acceptance/m17/US-017-2-4-a-shot-at-the-sky-runs-out-of-rope-and-the-hook-picked-up-is-used-again, acceptance/m17/US-079-1-climbed-down-onto-a-ledge-i-stand-tied-let-go-or-get-on-again, acceptance/m17/US-079-3-standing-tied-on-a-ledge-i-switch-weapons-shoot-and-reload-as-ever, acceptance/m17/US-079-4-2-stepping-off-a-ledge-tied-the-rope-catches-me-unhurt, acceptance/m17/US-079-4-walking-on-a-ledge-the-rope-holds-me-back-on-my-feet, acceptance/m17/US-079-5-1-on-a-ledge-climb-down-at-the-edge-puts-me-back-on-the-rope, acceptance/m17/US-079-5-2-on-a-ledge-climb-up-and-back-down-onto-it-i-stand-again]
stories: [US-003, US-017, US-029, US-030, US-066, US-069, US-072, US-076, US-079, US-080]
addressed: []
verified: []
---

# M17-013 Solid ground takes a climber off the rope, and a hook flies on past its rope

## The contract as it reads now

The user looked at M17's G7 checks on 2026-12-20 (`human:casvanluijtelaar`, `spec/client-requirements.md`, THR-03, GUN-06, CLB-11, CLB-14 and CLB-16, in their words) and decided three things; the round that built them fixed two faults they saw with it.

- **CLB-16** (`spec/04-functional-requirements.md`): "Feet on solid ground ... they go onto their feet on it, standing where there is room and crouched where there is room for a crouch alone, and are off the rope, OFF, as at the rope's foot (CLB-07): free of it, with every move of a soldier on foot, and nothing of the mod holds them. The rope stays where it was, its anchor, length and bottom as before, free for anyone to get on (PR-02) or retrieve (RET-01)". The holder on foot is gone: no `agh_onFoot` on the anchor, no `ON_FOOT` in `agh_climbState`, no `agh_fnc_srvOnFoot`, and `agh_fnc_srvLeave` takes `"letGo"`, `"ground"` and `"down"` (`spec/07-tech-stack.md`, sections 6.4 and 6.5, C19). Section 1's rows "At the wall, on foot", "The length on foot" and "A fall caught on foot" are gone, and "The grapple gun as a check times it" no longer times a hold on foot. CLB-10, CLB-13, CLB-15, FB-04, CTL-01, CTL-02, AUTH-06, PERF-02 and PLAT-08 read so; the domain model's rope and player tables (`spec/02-domain-model.md`) and PR-06, PR-07 and PR-09 (`spec/03-processes.md`) too.
- **CLB-14** and section 1's new row "A surface over the head or under the feet": "A climb up stops with the top of the climber's head, 0.8 m above the hip, 0.1 m below a surface over it, and a climb down or a slide stops with the hip 1.0 m above a surface below it that is no ground under the feet ... The posed rope runs on straight through such a surface (ROPE-01); the climber does not". ROPE-01 and US-072 criterion 5 read so.
- **ROPE-11**, "The rope does not stop the hook": "A hook flies the whole of its throw or shot, whatever its rope's length, and comes down where its flight takes it, its loose rope with it; how far it catches is the server's landing decision (PR-04, outOfReach), not its flight." The domain model's IN_FLIGHT row for a rope that has run out is gone. US-017 criterion 2: "the hook flies on as the shot takes it, its rope does not stop it, and it lies where it comes down with all its rope, nothing of it left where I fired from."
- **CLB-11** and section 1's row "Sideways speed along the face": the default is 1.2 m/s (range 0.05–2 m/s), a quick and loose walk; the push is still 4.9 m/s², so the walk holds at 30°, and a walk from rest swings a few degrees past it and back before it holds. US-066's criteria are unchanged.
- **CLB-03, GUN-07**: on a rope the player's own keys for the primary weapon and the sidearm switch to that weapon, holding still and while climbing by hand or by motor (`spec/05-integrations.md`, "Keybinds"; `docs/climbing.md`, "Weapons on the rope"). `agh_fnc_weaponKey [unit, "primary" | "handgun"]` is the switch a key press takes.
- **Stories**: US-079 is deprecated (`status: deprecated`, kept and tested by nothing) for US-080 "Land on a balcony and step off the rope". US-029 has no criterion 3; US-030 criterion 2 names no holder on foot; US-069 criterion 4 and US-072 criterion 5 read the new CLB-16. M17's stories, exit criteria and G7 list are in `plan/milestones/m17.md`; how it works is in `docs/climbing.md`, "Ground under the feet" and "A surface over the head or under the feet", `docs/grapple-gun.md`, "Firing", and `docs/thrown-hook.md`.

## What the mod does

A climber whose swing or climb puts their feet on a balcony or a ledge stands there `OFF`, and the server has the rope free with its anchor, length and bottom unchanged. A climb up a rope that runs through a balcony stops with the head under its floor. A hook thrown or fired at nothing flies on past its rope's length and lies where it comes down, `outOfReach`. With the grapple gun in hand on a rope, the player's primary-weapon key brings the main weapon through `agh_rope_pst_rfl`. Walking the wall runs at up to 1.2 m/s.

## What it costs

Nothing for the player: this is the contract the user asked for. A check written to the earlier contract ties a climber on foot that the mod no longer ties, reads `agh_onFoot` or `ON_FOOT`, or expects a hook to fall where its rope runs out.

## The checks that hold it

Run in `sp-cba` on 2026-12-20, session `s-20261220-223306`, on the mod of branch `backend/m17-g7b`, run `r-20261220-231551-13` (`--tag acceptance-m17`): 13 passed, 11 failed, 0 invalid, 1 not run (GUN-07 with ACE, for its setup).

- Each check named in `checks` but US-017-2-4 fails at its set up with "p1 stands up on the ledge, still tied: expected == \"ON_FOOT\", got \"OFF\"": the climber is off the rope on the ledge, as CLB-16 says. They hold US-079, which is deprecated, or a holder on foot (GUN-02-2), which the contract has no more; what US-080 promises is the test developer's to check.
- `acceptance/m17/US-017-2-4-...` fails waiting for `agh_decided` within 8 s of a shot at the sky: the hook flies on, and comes down where the shot takes it, which at 80 m/s at the sky is later than 8 s. US-017 criterion 2 and GUN-06 say what a check of it reads.
- Two other checks failed in that run, which the round reads as the machine's frame rate and not this contract: `acceptance/m17/US-003-3-...` (the loaded climb down 12.4 % off the motor speed, bar 10 %) passed run again (`r-20261220-232308-14`); `acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope` failed again with the rope's end 3.20 m from the hook in one frame, bar 2.5 m (`r-20261220-232308-14`). `p1` ran at 23 to 28 frames a second in this session, idle too, where it ran at 60 in the earlier rounds of M17, and a fired hook at 80 m/s goes 3.2 m in a frame of 40 ms; the end is held behind the hook as drawn each frame (`docs/thrown-hook.md`, "The loose rope"). The test developer may want that check's bar to follow the frame time, or to run it at 60 frames a second.

The checks of US-003, US-017, US-076, US-078, GUN-01, GUN-02-1 and ITM-04 that pass read nothing this finding changes.
