---
type: Finding
title: "M17-014 The loose rope's 2.5 m bar to the hook breaks its own reason below 36 frames a second"
description: "A spec gap for the backend: section 1 bars the loose rope's end in flight to within 2.5 m of the hook, 'a frame's travel at the gun's speed', and holds the end 0.3 m behind the hook, which at 25 to 28 frames a second puts the end 3.2 m from a gun's hook while the bare hook the player sees is drawn on it; the check reads the bar by its reason until the spec settles it."
id: M17-014
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope, acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground]
stories: [US-017, US-076]
addressed: []
verified: []
---

# M17-014 The loose rope's 2.5 m bar to the hook breaks its own reason below 36 frames a second

## The promise

`spec/04-functional-requirements.md`, section 1, "The loose rope as a check reads it" (ROPE-11, US-076): "in flight its end at the hook is within 0.3 m of the bare hook the same machine draws in every frame, and within 2.5 m of the hook itself, a frame's travel at the gun's speed". "The loose rope's physics": "In flight its end is held 0.3 m behind the hook along the way it flies, reckoned one frame ahead, no further than a 0.05 s frame".

The two rows disagree with the number below 36 frames a second. A frame's travel at the gun's 80 m/s is 2.5 m in a frame of 31 ms; with the end held 0.3 m behind the hook, the 2.5 m holds only while the travel is 2.2 m or less, frames of 27 ms or shorter. "No further than a 0.05 s frame" allows frames to 50 ms, a travel of 4 m.

## What the mod does

In `sp-cba` on the mod of `main` at `49e8b59`, `p1` runs at 25 to 28 frames a second, idle too. A gun's short hook fired at the 9 m wall from 10 m (`acceptance/m17/US-017-1-3`), read once in every drawn frame (`Draw3D`): the rope's end at the hook lies one drawn frame's travel and 0.3 m behind the hidden projectile, to within 1e-5 m, in every frame: 3.05 m in the first frame, 3.20 m in a frame of 35 ms (`r-20261220-235512-5`). The bare hook the player sees is drawn on the end, within 0.18 m, in every frame, so the drawn hook and its rope stay joined. Held to 2.5 m the check fails in every run at this frame rate (`r-20261220-235132-2`, `r-20261220-235440-3`, and in `r-20261220-231551-13` and `r-20261220-232308-14` of M17-013 with 3.20 m), and it passed at 60 frames a second in the rounds before.

## What it costs

Nothing a player sees, as far as a check reads: the hidden projectile runs a frame ahead of the hook the player sees. It costs the suite a bar that holds the machine's frame rate and not the mod: a check written to the number fails on a machine at 30 frames a second however the rope is held.

## What the check reads until the spec settles it

`tests/acceptance/docs/m17-suite.md`, "How the loose rope is read": the bar is 2.5 m or, where the hook went further than 2.2 m since the frame drawn before, that frame's travel and 0.3 m, and 0.01 m for the rounding of positions read in different frames, the reason section 1 gives for the number. On that reading `US-017-1-3` passed three runs of three (`r-20261220-235821-9`), as did `US-076-1-6` (`r-20261220-235611-7`). If the spec settles on a fixed bar, the check follows it.

## The checks that hold it

`acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope` and `acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground`, through `flight` of `tests/_lib/acceptance_m17.sqf`.
