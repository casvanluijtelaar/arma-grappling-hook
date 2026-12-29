---
type: Deferred
title: Taking back a missed hook from its rope
description: "Letting a player take back a missed hook, thrown or fired, from any point of the loose rope that lies tied to it, and not only at the hook itself, the user's wish of 2026-12-20; done in M14, where every hook that lies still has a laid rope that is taken back from any point."
id: DEF-15
state: done
milestone: M14
generated: { by: "claude-code/backend", at: 2026-12-20T23:30:00+01:00 }
---

# Taking back a missed hook from its rope

## Summary

A hook that misses lies on what it came down on with its loose rope tied at its eye (THR-03, GUN-04, ROPE-11), and a player takes it back with the game's Take, or ACE's "Pick up hook", at the hook. The user wishes to take it back from the rope as well: "I would like to be able to pick up a missed hook, not only from the hook aprt, but also from the rope" (`human:casvanluijtelaar`, 2026-12-20, from their look at US-076). They named it "a future nice to have not a fix for this round", so it is not built in M17's G7 fix round. M14 took it up, by the user's decision of 2026-12-22 (`human:casvanluijtelaar`), and built it: every hook that lies still has a laid rope, the same on every machine, and it is taken back from any point along it (`plan/milestones/m14.md`).

## Current behaviour

A hook that finds no edge has a laid rope, and "Retrieve rope" is offered within 2.0 m of any point of it (RET-01, `docs/placed-rope.md`). A miss is only a hook that may leave no rope (THR-03): it is a ground holder of the mod's own, `agh_hook_holder`, a game weapon holder with the hook item in its cargo; the game offers Take at it, and ACE its interaction, within the game's reach of the holder. The loose rope is the game's own rope, from a hidden end object of the mod's own attached at the hook's eye; the game moves it by its own physics on each machine, so where its free part lies differs from machine to machine (ROPE-11), and it offers no action.

## The gap

None is left for a hook that leaves a rope. For a miss, which keeps its loose rope: the rope is up to 30 m long, and its free part may lie far from the hook, across a roof or down a wall. No action is offered along it, and the game's rope has no place every machine agrees on: a player looking at the rope on their own machine sees it where their own machine laid it.

## Options

1. **A scroll-menu action near the rope, read on the player's own machine.** "Pick up hook" is offered while the player is within the reach to get on (section 1 of `spec/04-functional-requirements.md`) of any point of the loose rope as their own machine has it, read from the game's `ropeSegments` at most twice a second; the server takes it as the Take at the holder, checking only that the player is within the rope's length of the hook. The rope lies differently on other machines, which is harmless: only the player who picks it up acts on where they see it.
2. **A reach from the hook as long as its rope.** Offer the action within the rope's length of the hook, with no reading of the rope. Cheap, and the server can check it exactly, but it offers the pick-up where no rope lies, such as on the other side of a wall.
3. **Pull the hook in along the rope.** The action draws the hook along the ground to the player before it is taken, as a real rope is pulled in. Most like the real thing, and the most work: a hook dragged across rough ground and through buildings.

## Recommendation

Built in M14, where every hook that finds no edge leaves a laid rope: the server knows where that rope lies, so "Retrieve rope" is offered within its reach of any point along it, as on every rope, and the server checks the player's distance to it (RET-01, THR-03). A hook that is a miss, switched off or over the rope limit, keeps its loose rope and is picked up at the hook. It acts on what the player sees, as the user asked, and asks the server for nothing it cannot check.

## Acceptance criteria

- A player within 2.0 m of any point of the rope of a hook that found no edge is offered "Retrieve rope"; taking it gives them the item it was thrown or fired as, and the hook and its rope are gone on every machine.
- A player further from every point of it is refused by the server.
- A backend test throws a hook that finds no edge, puts p1 by the rope's far part, more than 5 m from the hook, and retrieves it from there. `backend/throw/THR-03-every-hook-leaves-a-rope` and `backend/rope/MP-01-a-late-joiner-has-every-rope-as-it-lies` take a rope back from its middle.
- The user tries it in G7 and accepts it. Met on 2026-12-29 (`plan/milestones/m14.md`, "Sign-off").
- The same retrieve in ACE's interaction menu is M10's (`plan/milestones/m10.md`).
