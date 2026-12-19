---
type: Finding
title: "M17-001 The loose rope in flight trails metres behind its hook"
description: "On the mod at bdd4d0e, the end of the loose rope that is tied to a fired or thrown hook lies 1.5 m to 6.8 m behind the hook the same machine draws while it flies, against a bar of 0.3 m."
id: M17-001
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope, acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground]
stories: [US-017, US-076]
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T05:55:00+01:00, note: "The loose rope's points start at the hook's eye in flight, every piece drawn from its end nearer the hook back along the rope so no segment of the game's rope reaches ahead of the hook (docs/thrown-hook.md, 'The loose rope'). Test backend/gun/ROPE-11-the-loose-rope-is-tied-at-the-hook-and-leaves-the-hand. Both checks passed in sp-cba, r-20261219-035808-16." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T06:14:00+01:00 }
---

# M17-001 The loose rope in flight trails metres behind its hook

## The promise

ROPE-11: "From the moment it leaves the hand or the muzzle, a rope of the length of its version is tied to it and trails behind it along the path it flew", and "Its end is held to the hook the machine draws, in flight and where it lies". `spec/04-functional-requirements.md`, section 1, "The loose rope as a check reads it": "Its end at the hook is within 0.3 m of the hook the same machine draws".

## What the mod does

In `sp-cba`, each frame from the shot, the check reads the hook p1's machine draws (the simple object of `hook_bare_fly.p3d`) and the first point of `agh_looseRope`, "from the hook to its loose end":

| Run | Hook | Most the rope's hook end lay from the drawn hook |
|---|---|---|
| `r-20261219-011349-10` | the gun's short hook at a flat wall | 6.84 m |
| `r-20261219-011439-12` | the same | 4.04 m |
| `r-20261219-011507-13` | the same | 3.99 m |
| `r-20261219-011758-14` | the same | 4.15 m |
| `r-20261219-030614-80`, `r-20261219-031442-82` | the same | 4.07 m, 4.16 m |
| `r-20261219-030614-80` | the short hook thrown at open ground | 1.54 m, 1.3 s after the throw |

In the first frames of a shot the rope's first point is still at the muzzle while the drawn hook is 4 m to 6.8 m ahead of it (at 0.079 s in r-20261219-031442-82: the rope's end at [100.163, 115.703, 6.746], where the shot left, the drawn hook at [100.054, 119.788, 7.530]). A thrown hook, at about a seventh of the speed, has its rope 1.5 m behind.

## What it costs the player

The hook flies ahead of its rope, with a gap of metres between them, at every shot: the rope does not look tied to the hook, which is the look ROPE-11 is for and the user chose, the rope following the hook's own path behind it.

## The checks

- `acceptance/m17/US-017-1-3-a-shot-that-does-not-catch-falls-and-lies-with-its-rope` fails with "the loose rope's end at the hook lies within 0.3 m of the drawn hook every frame".
- `acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground` holds the thrown hook to the same bar.
