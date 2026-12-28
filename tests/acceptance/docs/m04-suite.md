---
type: Documentation
title: The acceptance suite of M04
description: "How the check of the grapple gun's sound reads what AI hear of a shot and of a hook's landing."
---

# The acceptance suite of M04

What the checks are and what each holds is in `suite.md`. M04's helpers, `tests/_lib/acceptance_m04.sqf`, give the gun, build the scene, and read with `rate` the climb's speed from M02's frame log from 0.3 s after the start.

## What the game does that the sound check allows for

- A side's knowledge of a unit outlives a session reset, so the check holds its own soldier to learn nothing and its side to learn nothing new.
- A rifle takes up a magazine the unit already carries when it is added, so the magazine goes in before the weapon.
- A soldier behind a 9 m block does not stir at a rifle fired on its far side, so the control fires in the open beside the soldier.

How the shot, the catch and the miss sound, and how far a player hears them, is the user's to judge (US-013 criterion 1).
