---
type: Finding
title: "M06-005 The loose rope's end opens as an inventory that takes items"
description: "The hidden end of a missed hook's loose rope is a container with room for 3 weapons, 20 magazines and a backpack: the game's inventory opens on it and it takes a magazine in, against ROPE-08's no inventory."
id: M06-005
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m06/ROPE-08-the-hook-in-flight-is-nothing-other-mods-act-on]
stories: [US-076]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T07:50:00+01:00, note: "agh_loose_end (addons/throw/config.cpp) has a maximumLoad of 0 and room for no weapon, magazine or backpack, so nothing goes into it (14ad9c7). backend/throw/ROPE-08-the-mod-s-hidden-objects-take-no-item-in holds it and fails without it. docs/thrown-hook.md, The loose rope, says so. What the inventory key and the scroll menu offer beside a missed hook is a look of G7 (backend/g7/US-076-hooks-thrown-and-fired-with-their-rope, step 5; plan/milestones/m06.md)." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T09:10:00+01:00 }
---

# M06-005 The loose rope's end opens as an inventory that takes items

## The promise

ROPE-08: "A loose rope (ROPE-11) is the game's own rope, local to the machine that makes it, from a hidden end object of the mod's own class with no inventory and no damage, which takes no part in play". `docs/thrown-hook.md`, "The loose rope": "an `agh_loose_end`, a transport class of the mod's own with an empty model and no damage, crew or cargo".

## What the mod does

In `sp-cba`, on the mod of `backend/m06-perf2` at `9e522a6`, p1 throws the short hook on open ground and it misses. With the hook at rest:

- the config of `agh_loose_end` gives it room for 3 weapons, 20 magazines and 1 backpack;
- `canAdd "30Rnd_65x39_caseless_mag"` on the missed hook's loose end is true;
- the game's "Gear" action asked for the loose end opens p1's inventory with `agh_loose_end` as the container, the missed hook's holder beside it.

The same in `r-20261227-035344-17`, `r-20261227-035741-19`, `r-20261227-040421-21` and `r-20261227-041654-26`, and in `sp-cba-ace` in `r-20261227-041907-27`. A Mk 82 bomb 1 m from a loose end left it at damage 0 and wrecked a car 5 m off (`r-20261227-040421-21`), so its "no damage" holds, and it has no crew and no action. The check asks for the inventory by the game's action command; whether the scroll menu or the inventory key offers it to a player by itself was not looked at.

## What it costs the player

A player can put a weapon, magazines or a backpack into an object nobody sees. The end goes with its missed hook (`docs/thrown-hook.md`), so once anyone takes that hook, what was put there goes with it.

## The check

`acceptance/m06/ROPE-08-the-hook-in-flight-is-nothing-other-mods-act-on` fails with "the loose rope's end takes no item in" in every run.

## The verify of 2026-12-27

ROPE-08 promises an end "with no inventory", and US-055 criterion 3 says for whom: "No object of the mod has an inventory a player can open, except a missed hook's own ground holder". It promises nothing of an inventory a script opens on a named object.

On the mod of `main` at `2b40081`:

- **The end takes nothing in.** Its `maxLoad` is 0, and `canAdd` is false for a magazine, a weapon, an item and a backpack, where the missed hook's own holder beside it takes in each.
- **The game's "Gear" action says nothing of an inventory.** Given an object it opens on that object, whatever it is: `RoadCone_F` and `Land_HelipadEmpty_F`, which have no room either, open as `agh_loose_end` does (`r-20261227-054044-3`). Given none it opens on the ground, beside an ammunition box too (`r-20261227-054301-4`). So the check's expectation that this action does not open on the end asked for more than the contract, and it is out of the check. In its place the check holds the end's room, for every kind of item.

The check passes in `sp-cba` (`r-20261227-054723-7`, 2 of 2) and in `sp-cba-ace` (`r-20261227-060547-13`, 2 of 2). The defect the finding shows, an end that takes items in, does not show. What the player's own inventory key and scroll menu offer beside a missed hook, no check can press; it is a look by hand (`tests/acceptance/docs/m06-suite.md`, "What no check drives").

The finding stays open in its keys until the backend developer's `addressed` entry names what it changed; a `verified` entry after it closes it on these runs.

## The verify of the answer, 2026-12-27

On the mod of `main` at `5f45933`, the check passes in `sp-cba`, 2 of 2 in `r-20261227-075551-1` and 2 of 2 in `r-20261227-075900-2`, and in `sp-cba-ace`, 2 of 2 in `r-20261227-080751-5`. A loose end at rest has a `maxLoad` of 0 and takes in no magazine, weapon, item or backpack, where the missed hook's holder beside it takes in each, and a blast harms neither it nor the hook in flight.

`docs/thrown-hook.md` gives the end no room and no load, which is ROPE-08's "no inventory" and US-055 criterion 3. What the player's own inventory key and scroll menu offer beside a missed hook is a look of M06's G7 (`plan/milestones/m06.md`, "Exit criteria"), and is not verified here. Closed.
