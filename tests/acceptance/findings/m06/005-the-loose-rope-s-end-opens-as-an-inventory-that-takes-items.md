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
addressed: []
verified: []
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
