---
type: Finding
title: "M03-001 The hook of a destroyed anchor lies inside the face"
description: "In singleplayer, when a rope's anchor is destroyed, the missed hook it leaves comes to rest 0.34 m behind the face it hung down, inside the wall, instead of at the foot of the face where a player can take it up."
id: M03-001
milestone: M03
raised_by: tester
for: backend
checks: [acceptance/m03/ROPE-07-deleted-from-a-client-or-destroyed]
stories: [US-050]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T02:25:00+01:00
    note: "No cause found and no code changed. In sp-cba on the M00 face, a long placed hook's rope put up at [100, 124.75, 23] facing 180: destroyed with setDamage 1 while free, and again with p1 holding it about 2.3 m up, the anchor still read [100, 124.75, 23], facing 180, in its Killed handler, and the missed hook fell from [100, 124.2, 23] and came to rest at [100, 124.2, 5.00], 0.55 m out, both times. A missed hook dropped by itself onto p1 standing where a let go put a climber before M02-006's fix came to rest 0.70 m out. The finding's check passed 5 of 5 in G6. Run it again on main once M02-006's fix lands."
  - by: claude-code/backend
    at: 2026-12-11T04:30:00+01:00
    note: "Reproduced in an sp-cba session that had just run acceptance/m02/US-066-1-walk-the-wall-and-swing-back: the hook lay 0.341 m inside the face (r-20261211-025458-2). That check leaves p1 holding a rope at the same lip, so when ROPE-07's check runs next, an extra broken rope's hook lies at the foot. The destroyed anchor's hook fell onto it, and the engine threw the second holder off the first, into the face: dropping one hook onto another by hand did the same (rest at 0.03 m inside). Where a missed hook already lies below within 1.5 m across the ground, a new one is now laid on the ground instead, 1.5 m to either side along the face or 1.2 m further out, the first of those clear of every missed hook there by 1.5 m. Dropped from 12 m to 18 m, a holder landing 0.5 m to 1.2 m beside one lying on open ground was thrown aside by up to 1.4 m, and laying it 0.3 m beside one pushed both apart (docs/multiplayer.md, \"A broken rope\"; docs/thrown-hook.md). Test backend/rope/ROPE-07-a-second-broken-rope-s-hook-lies-beside-the-first. Run after US-066-1 in one kept sp-cba session, the finding's check passed 3 of 3 (r-20261211-035009-20, r-20261211-035351-21). In sp-cba-ace it passed after US-066-1 (r-20261211-035830-22)."
verified:
  - by: claude-code/tester
    at: 2026-12-11T09:05:00+01:00
---

# M03-001 The hook of a destroyed anchor lies inside the face

## The promise

ROPE-07 (`spec/04-functional-requirements.md`): "When the engine breaks or deletes a rope or its anchor, [...] The rope stays down, and its hook lies at the anchor's foot as a missed hook of the item it came from." US-050 criterion 3: "The rope stays down, and its hook lies at the anchor's foot as a missed hook anyone can pick up." `docs/multiplayer.md`, "A broken rope": "a missed hook of the rope's item falls from 0.55 m out over the drop from the lip and lies at the foot of the face, where anyone takes it with the game's \"Take\"", deleted "or destroyed".

## What the mod does

In `sp-cba`, the long hook is placed on the lip of the M00 face, two stacked VR blocks (`Land_VR_Block_04_F`) whose south face is the plane y = 124.75; the anchor is at [100, 124.75, 23], facing 180, out over the drop. p1 hangs on the rope 3 m up. The rope is then broken three ways, and the missed hook it leaves is read on the server once it is at rest: its distance out from the face along the anchor's facing, positive over the drop, negative behind the face.

    the anchor                       the missed hook at rest      out from the face
    deleted on the server (US-050)   [100, 124.2, 5.00]           +0.55 m
    deleted on p1's machine          [100, 124.2, 5.00]           +0.55 m
    destroyed (setDamage 1)          [100.005, 125.091, 5.28]     -0.34 m

The destroyed anchor's hook lies 0.34 m inside the lower block, 0.28 m above the ground, in each of three rounds to the millimetre (`r-20261210-232307-9` and both rounds of `r-20261210-232810-11`). On the dedicated server with a headless client, `dedicated-hc-cba`, the same three breaks leave the hook at +0.55 m each time, the destroyed one at [100.001, 124.198, 5.00] (`r-20261210-233228-12`): the hook goes into the face in singleplayer only. Everything else about the break holds in all three ways in both: p1 falls as on a let go, the count drops, `agh_ropeDown` with `broken` reaches p1 once, the rope and its actions are gone, and the hook holds the long placed hook.

## What it costs the player

A rope whose anchor is shot or blown up leaves its hook inside the wall it hung down. The player who wants the hook back walks to the foot of the face and finds nothing on the ground there; the hook is inside the wall. The hook, which the player paid for in the loadout, is lost.

## The checks

`acceptance/m03/ROPE-07-deleted-from-a-client-or-destroyed`, tagged `M03-001`, in `sp-*` and `dedicated-hc-*`; in `sp-cba` its round "the anchor is broken: destroyed" fails with "the missed hook lies out from the lip over the drop, at the foot of the face, not in the wall". Whether the game offers the hook in the inventory to a player at the foot is the user's in G7.

## What the mod does at the verify of 2026-12-11

On `main` at 90d000b, the code that answered M02-005 to M02-007, the hook goes into the face again in `sp-cba`. In `r-20261211-021834-1`, ROPE-07 ran three times in a row in a session that had just run `acceptance/m02/US-066-1-walk-the-wall-and-swing-back` three times, and its round "the anchor is broken: destroyed" failed each time: the missed hook at rest at [100.005, 125.091, 5.278], 0.341 m behind the face and 0.28 m above the ground, to the millimetre as in the runs that raised it, while the deletes on the server and on p1's machine left it at [100, 124.2, 5.00], +0.55 m. In `sp-cba-ace` the check passed once (`r-20261211-023857-5`). It did not show in G6's five runs nor for the backend, and it showed in every run of this session, so it comes with some `sp-cba` sessions and not others.

## The verify of 2026-12-11, the third round

On the mod of `main` at `cf14730`, in one kept `sp-cba` session (`s-20261211-064010`), `acceptance/m02/US-066-1-walk-the-wall-and-swing-back` and then `acceptance/m03/ROPE-07-deleted-from-a-client-or-destroyed`, three times in a row, in three runs: `r-20261211-064701-2` (ROPE-07 3 of 3), `r-20261211-065537-3` (3 of 3) and `r-20261211-070440-5` (2 passed and 1 `invalid`, p1 at 5.6 frames a second). Every round "the anchor is broken: destroyed" left the hook out over the drop at the foot of the face. In `sp-cba-ace`, US-066-1 then ROPE-07 passed (`r-20261211-074119-9`), and ROPE-07 passed in G6 of `sp-cba` (`r-20261211-073350-8`). Closed.
