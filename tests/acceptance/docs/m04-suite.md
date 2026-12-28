---
type: Documentation
title: The acceptance suite of M04
description: "How the test developer's check of the grapple gun's sound reads what AI hear of a shot and of a hook's landing, what of M04's helper file M17's checks use, and what goes to G7."
---

# The acceptance suite of M04

`tests/acceptance/m04/` holds one check, `US-013-2`, for US-013 criterion 2 and SIG-01. The gun is a hook thrower (GUN-01 to GUN-07, ITM-04), whose checks are M17's (`m17-suite.md`). US-013 criterion 1, US-018 and US-030 have no check until M14's test round, and US-029 is held by M03's `PLAT-09` (`tests/acceptance/coverage/index.md`). It is written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/grapple-gun.md`, the story and `spec/04-functional-requirements.md`, and tagged `acceptance`, `acceptance-m04`, US-013 and SIG-01.

## The scene and the helpers

One VR block, `Land_VR_Block_04_F`, at [100, 130], made with M02's `make`: a face 9 m high whose top and face plane (y ≈ 124.75) `scene` reads by rays. `begin` cleans up, records `agh_decided` on the server, rests `p1`, makes the scene and gives `p1` the gun alone (`kit`).

The library `tests/_lib/acceptance_m04.sqf` also holds what M17's checks use: `ride` holds a CBA key by name for a time, or until `AT_TOP` or off the rope, with M02's frame log running, and `rate` reads the climb's speed from that log from 0.3 s after the start.

## What the game does that the check allows for

- **A side's knowledge of a unit outlives a session reset.** `east knowsAbout p1` stays as a run before left it, so US-013-2 holds its own soldier to learn nothing and its side to learn nothing new, rather than to an absolute 0.
- **A rifle takes up a magazine the unit already carries when it is added.** The magazine goes in before the weapon, or the rifle stays empty.
- **A soldier behind the 9 m block does not stir at a rifle fired on its far side** within 20 s. US-013-2's control fires in the open beside the soldier.

## What goes to G7

How the shot, the catch and the miss sound and how far a player hears them, with a second client listening (US-013 criterion 1).
