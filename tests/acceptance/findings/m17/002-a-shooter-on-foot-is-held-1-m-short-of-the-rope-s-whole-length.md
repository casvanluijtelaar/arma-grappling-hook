---
type: Finding
title: "M17-002 A shooter on foot is held 1 m short of the rope's whole length"
description: "On the mod at bdd4d0e, a shooter tied to the gun's 15 m rope is held at 14.0 m from the rope's top, not at its whole length, and a catch near the rope's reach pulls them 0.8 m toward the wall from where they stood."
id: M17-002
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-077-4-the-rope-s-whole-length-holds-me-back-without-throwing-me, acceptance/m17/US-003-1-a-catch-ties-me-on-foot-where-i-stand]
stories: [US-077, US-003]
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T05:55:00+01:00, note: "The shooter is tied at the rope's whole length, its loose end at the hip (docs/grapple-gun.md, 'On foot'). Test backend/gun/GUN-02-a-catch-ties-the-shooter-on-foot holds the length. Both checks passed in sp-cba, r-20261219-034326-6 and r-20261219-043713-23." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T06:14:00+01:00 }
---

# M17-002 A shooter on foot is held 1 m short of the rope's whole length

## The promise

`spec/04-functional-requirements.md`, section 1, "The length on foot": "the whole rope for a shooter tied to the rope's loose end ... A holder who stands on, walks or runs against it stays within 0.1 m of that length." GUN-02: "the rope's loose end is clipped to their hip, standing where they stood", and "How far": "Once the rope from the anchor to their hip is taut at its full length, the length on foot (section 1), they can move any way that keeps them within it". US-077: held back at the rope's end; US-003: tied on foot where I stand.

## What the mod does

In `sp-cba`, p1 fires the short hook (15 m) from the ground at the 9 m wall of the M17 suite and catches, ON_FOOT. It then walks straight away from the wall by the game's movement for several seconds and along the arc the rope allows:

| Run | Walking away: most from the rope's top to the hip | Least and most in the last 3 s | Along the arc | Rope length |
|---|---|---|---|---|
| `r-20261219-013907-47` | 14.0 m | 14.0, 14.0 | 14.0 m | 15 m |
| `r-20261219-013949-48` | 14.000 m | 14.000, 14.000 | 14.000 m | 15 m |

It is held firmly, does not bounce (0.05 m back toward the wall at most) and stays ON_FOOT; only the length is 1 m short.

The same shows at a catch: p1 fires the short hook from 13 m out from the face, where the straight line from the rope's top to its hip is about 14.7 m, under the whole rope. The catch puts it ON_FOOT within 0.02 s, then pulls it from y 111.75 to 112.55, 0.80 m toward the wall (`r-20261219-010714-5`). From 10 m out, and with the long hook from 12 m, nothing moves it.

## What it costs the player

A shooter who fires from as far as the rope reaches is dragged a step toward the wall at the catch, out of the cover they fired from, and every shooter has a metre less rope to move in than the rope they chose, so a window or corner they measured to the rope's length is out of reach.

## The checks

- `acceptance/m17/US-077-4-the-rope-s-whole-length-holds-me-back-without-throwing-me` fails with "p1 is held at the rope's whole length, 15 m, within 0.1 m".
- `acceptance/m17/US-003-1-a-catch-ties-me-on-foot-where-i-stand` fails with "p1 is tied where it stood when it fired (short, 13 m)": expected < 0.3, got 0.80.

## The verify

On the mod at 66e218d, in `sp-cba`, `US-003-1` passed (`r-20261219-045936-2`), and p1 walking away is held at 15.000 m, least and most in the last 3 s, ON_FOOT. In that run `US-077-4` failed with "p1 is never thrown back toward the wall": 0.111 m. That was the check's error: it measured each frame's move away from the wall, south, as a move toward it, so a fast frame of the walk failed it. The check now measures the move north, toward the wall, and keeps the frames around the largest; it passed with no move toward the wall in any frame (`r-20261219-050747-7`).
