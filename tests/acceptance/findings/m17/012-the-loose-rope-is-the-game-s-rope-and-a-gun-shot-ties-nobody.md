---
type: Finding
title: "M17-012 The loose rope is the game's rope, and a gun shot ties nobody"
description: "A contract change for the test developer: by the user's decisions of 2026-12-20 the loose rope is the game's own rope, agh_looseRope is a rope object and its lie is the engine's, a grapple gun catch ties nobody, the motor has its own pose agh_rope_motor, and US-077 is deprecated, so the checks that read agh_looseRope as points, tie a shooter on foot or read agh_rope_up_gun_<pace> need the new contract."
id: M17-012
milestone: M17
raised_by: backend
for: tester
checks: [acceptance/m17/US-003-1-a-catch-ties-me-on-foot-where-i-stand, acceptance/m17/US-003-2-at-the-wall-climb-up-takes-me-up-by-motor, acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope, acceptance/m17/US-017-2-4-a-shot-at-the-sky-runs-out-of-rope-and-the-hook-picked-up-is-used-again, acceptance/m17/US-028-the-gun-loads-hooks-as-magazines-and-fires-nothing-empty, acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground, acceptance/m17/US-076-2-on-a-catch-the-hanging-rope-takes-the-loose-rope-s-place, acceptance/m17/US-076-3-a-hook-that-misses-on-a-roof-lies-with-its-rope-over-the-edge, acceptance/m17/US-076-5-US-028-4-no-rope-action-on-a-loose-rope-and-the-gun-dropped-leaves-the-rope-as-it-is, acceptance/m17/US-077-1-3-tied-on-foot-i-move-and-fight-as-ever-and-let-go-where-i-stand, acceptance/m17/US-077-4-the-rope-s-whole-length-holds-me-back-without-throwing-me, acceptance/m17/US-077-5-stepping-off-a-roof-tied-the-rope-catches-me-unhurt, acceptance/m17/US-077-6-a-vehicle-or-unconsciousness-frees-the-rope-at-once, acceptance/m17/US-077-8-1-fired-while-hanging-on-a-rope-the-new-rope-goes-up-free, acceptance/m17/US-077-8-2-fired-while-tied-to-another-rope-the-new-rope-goes-up-free, acceptance/m17/US-078-the-gun-s-rope-stays-up-is-climbed-and-retrieved-as-the-hook-fired]
stories: [US-003, US-017, US-028, US-030, US-076, US-077, US-078]
addressed: []
verified: []
---

# M17-012 The loose rope is the game's rope, and a gun shot ties nobody

## The contract as it reads now

The user decided on 2026-12-20 (`human:casvanluijtelaar`, `spec/client-requirements.md`, ROPE-11 and GUN-02), after their second look at US-076: the loose rope in flight and lying is the game's own rope physics, and a grapple gun shot is a throw from the gun. Later the same day: "for flying through the air, not everyone will see the same thing. but thats fine, as soon as it becomes an actual climbing rope. everyone sees the same".

- **ROPE-11** (`spec/04-functional-requirements.md`): the loose rope is the game's own rope; it trails behind the hook, its other end free, falls and lies by the game's physics, tied to the missed hook after a miss; it meets the ground and not buildings, so over a roof it may hang through it; how it flies and lies may differ between machines. What a check reads of it is in section 1's rows "The loose rope as a check reads it" and "The loose rope's physics".
- **`spec/07-tech-stack.md`, section 6.4**: `agh_looseRope` is the rope object, not an array of points: on the hook in flight, local to the machine that made it (the thrower's), `objNull` on every other machine; on a missed hook's holder, public, with `agh_loose_end`, the end it hangs from. Its ends are read with `ropeEndPosition` and its length with `ropeLength`. C18 says how it is made; section 8 holds the posed loose rope as an alternative not taken.
- **GUN-02**: a catch is decided and placed by the thrown hook's code, the rope tied to nobody, the shooter `OFF`; a miss lies as a thrown hook's. The holder on foot is CLB-16's alone, a climber whose feet come down on a balcony or a ledge (US-079). PR-03 steps 3 to 5 (`spec/03-processes.md`) and the domain model's rows (`spec/02-domain-model.md`) read so.
- **GUN-07**: with the gun in hand the climber goes up and down by motor in the motor's own pose, `agh_rope_motor` (on the wall; `agh_rope_swing_climb_gun` hanging free), never a hand climb's state; drawing the main weapon or any other weapon goes back to the hand climb. The states `agh_rope_up_gun_<pace>` and `agh_rope_down_gun_<pace>` are gone (`docs/animations.md`). Section 1's row "The grapple gun as a check times it" says what a check reads.
- **Stories**: US-077 is deprecated (`status: deprecated`, kept and tested by nothing). US-003 criteria 1, 2 and 4, US-076 criteria 1, 3 and 4, US-028 criterion 4, US-029 criterion 3, US-030 criterion 2 and US-079 criterion 4 read the new contract. M17's stories, exit criteria and G7 list are in `plan/milestones/m17.md`; how it works is in `docs/thrown-hook.md`, "The loose rope", `docs/grapple-gun.md` and `docs/climbing.md`, "On foot".

## What the mod does

A hook thrown or fired flies with the game's rope behind it, made by the thrower's machine; after a miss the rope lies tied to the missed hook where the engine lays it, and goes with the hook. A gun catch hangs a free rope and the shooter stays `OFF`. With the gun in hand on any rope the climber is in `agh_rope_motor` while the motor runs.

## What it costs

Nothing for the player: this is the contract the user asked for. A check written to the earlier contract reads `agh_looseRope` as points and stops on a script error, ties a shooter on foot that the mod no longer ties, or reads the gun's walking states.

## The checks that hold it

Run in `sp-cba` on 2026-12-20, session `s-20261220-171820`, run `r-20261220-191216-46` (`--tag acceptance-m17`): 9 passed, and each check named in `checks` fails with the same script error on `p1`, "+: Type Object, expected Number,Array,Not a Number,HashMap", from code the suite runs in a handler (line 245, no file), where it reads `agh_looseRope`. What each holds beyond that cannot be seen until the suite reads the new contract. The four US-079 checks, US-003-3, US-003-4, US-003-5-6, GUN-01 and ITM-04 pass. In `sp-cba-ace`, `acceptance/m17/GUN-07-with-ace-fatigue-the-motor-climbs-at-its-speed-and-costs-no-reserve` passes (`r-20261220-192240-48`). The checks of US-077 hold a deprecated story; checks of the new promises of GUN-02 (a catch ties nobody), GUN-07 (the motor's own pose, the main weapon back to the hand climb, no bob at a stop) and ROPE-11 (the game's rope, one per thrown hook, tied to the missed hook and gone with it) are the test developer's to write.
