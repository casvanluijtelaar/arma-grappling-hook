---
type: Finding
title: "M17-008 The loose rope's other end starts on the ground under the hand, not where the hook left"
description: "On the mod at bdd4d0e, in the first frame a fired or thrown hook's loose rope is drawn, all of it but the hook's end lies coiled on the ground, its loose end 1.4 m to 1.8 m below where the hook left, against a bar of 0.5 m."
id: M17-008
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope, acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground]
stories: [US-017, US-076]
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T05:55:00+01:00, note: "The coil starts at the height the hook left from and falls from there as a body falls from rest onto the surface below (docs/thrown-hook.md, 'The loose rope'). Test backend/gun/ROPE-11-the-loose-rope-is-tied-at-the-hook-and-leaves-the-hand. Both checks passed in sp-cba, r-20261219-035808-16." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T06:14:00+01:00 }
---

# M17-008 The loose rope's other end starts on the ground under the hand, not where the hook left

## The promise

ROPE-11: the rope "trails behind it along the path it flew, its other end loose where the hook left, with the length not yet pulled out coiled there; each part of it falls from where the hook passed it until it lies on what is below". Section 1, "The loose rope as a check reads it": "its other end starts within 0.5 m of where the hook left the hand or the muzzle". Section 1, "The loose rope's fall": "Each part of the loose rope falls from where its hook passed it, as a body falls from rest".

`docs/thrown-hook.md`, "The loose rope", says the length not yet pulled out "lies coiled where the hook left, a flat spiral on the surface below". Where the surface below is more than 0.5 m under the hand, that sentence and the bar disagree; the suite holds the bar (`tests/acceptance/docs/m17-suite.md`, "How the loose rope is read").

## What the mod does

In `sp-cba`, in the first frame p1's machine draws a loose rope, 0.008 s after the shot, `agh_looseRope`'s first point is at the muzzle, [100.163, 115.703, 6.746], and every point after it lies at 5.02 m, on the ground 1.7 m below, as a flat spiral round the shooter's feet; its last point, the loose end, lies 1.79 m from where the hook left (`r-20261219-031442-82`). A thrown hook's rope is the same in its first frame, its coil at 5.02 m under a hand at 6.46 m, 1.4 m below (`r-20261219-030614-80`).

## What it costs the player

The rope does not leave the hand with the hook: from the first frame the coil lies at the feet, as if dropped there before the throw, and a single strand runs up from it to the hook. A thrown rope's coil pays out from the hand, which is the look ROPE-11 promises.

## The checks

- `acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope` reads it in its flight step ("the loose rope's other end starts within 0.5 m of where the hook left"); it fails first on M17-001 in the same step, and its evidence holds the value, 1.79 m.
- `acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground` holds the thrown hook to the same bar.
