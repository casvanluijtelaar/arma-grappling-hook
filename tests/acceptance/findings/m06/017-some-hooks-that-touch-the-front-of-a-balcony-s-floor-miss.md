---
type: Finding
title: "M06-017 Some hooks that touch the front of a balcony's floor miss"
description: "Of the thrown hooks that touch the front of the floor of a balcony of Land_i_House_Big_02_V1_F with the parapet's top within the catch height above, 71 of 78 catch, 91 in 100 against the 95 of ROPE-03; the seven that miss touched 0.945 to 0.951 m below the parapet's top."
id: M06-017
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m01/US-025-6-2-the-edge-of-a-balcony-s-floor-below-its-parapet]
stories: [US-025]
addressed:
  - { by: "claude-code/backend", at: 2026-12-28T11:35:56+01:00, note: "On the geometry LOD the floor's front stands 1 cm out from the parapet and a slit of some 3 mm lies between them, and the seven landings came in at that centimetre or at the slit: the first was taken as a top with nothing behind it to hold, the second as no surface. A hook that touched a ledge narrower than the top depth with a face behind it, or arrived at a gap in a face narrower than 0.1 m, touched the face. The second reading is settled by ROPE-03's own example, a rim 1.003 m up that counts at a catch height of 1 m: a lip up to 0.05 m further up than the catch height counts, from a face, below a rounded top and for a placement as well as over a parapet. spec/04-functional-requirements.md (ROPE-03) and docs/thrown-hook.md say both. In sp-cba the check passes, 55 of 55 judged throws caught (r-20261228-093645-13), and backend/throw/ROPE-03-the-front-of-a-balcony-s-floor-below-its-parapet holds the front at every 2 mm of its height (r-20261228-092423-7)." }
verified:
  - { by: "claude-code/tester", at: 2026-12-29T00:08:00+01:00 }
---

# M06-017 Some hooks that touch the front of a balcony's floor miss

## The promise

ROPE-03 (`spec/04-functional-requirements.md`): a hook's touched point has an edge when it is dragged to a lip, "from a face it touched, over the face's end up to the catch height above", and "of each kind's landings at least 95% are decided right". The balcony is one of its catch targets, and `Land_i_House_Big_02_V1_F` one of its objects. The catch height is 1.0 m by default.

## What the mod does

In `sp-cba`, on the mod of `28a7c76`, p1 stands 6 m from the balcony and throws the short hook at the front of its floor, under the parapet, a centimetre apart and from straight on and 45 degrees either way. In `r-20261227-183204-12`, 78 of 90 throws touched that front with the parapet's top 0.932 m to 0.992 m above. 71 caught and seven missed:

| Thrown toward | Judged | Caught | The misses: the parapet's top above the touch |
|---|---|---|---|
| 0 degrees | 42 | 35 | 0.945, 0.950, 0.951, 0.950, 0.950, 0.950, 0.950 m |
| 180 degrees | 36 | 36 | |

The misses lie in a strip less than 0.01 m high on one of the two balconies. Touches in that strip also catch, at 0.948 m and 0.951 m among others, and so do all those judged above and below it. An earlier sweep, `r-20261227-181727-9`, whose throws were spaced otherwise, caught all of its throws, 36 in each of three executions.

A second reading is open. ROPE-03 says that "Heights against the catch height are judged to 0.05 m, so a 1 m parapet counts". In `r-20261227-182609-11` 18 of the 65 judged throws missed, each with the parapet's top 1.009 m to 1.046 m above; three others at 1.010 m to 1.016 m caught. If the sentence means that a lip up to 1.05 m above counts, those are misses of the same kind; if it only says how exact the judgement is, they are right. The check does not judge them.

## What it costs the player

A throw a little short of a balcony that strikes the edge of its floor now and then falls to the ground where one a centimetre higher or lower holds. The player picks the hook up and throws again. Hooks thrown onto the balcony, as US-025-6 throws them, catch: 21 of 21 in `r-20261227-174702-2`.

## The checks

`acceptance/m01/US-025-6-2-the-edge-of-a-balcony-s-floor-below-its-parapet` fails with "of the hooks that touch the front of a balcony's floor, its parapet's top within the catch height above, at least 95 in 100 catch", and lists each miss.
