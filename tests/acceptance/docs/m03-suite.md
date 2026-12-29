---
type: Documentation
title: The acceptance suite of M03
description: "How the checks share one rope between players, forge requests as a modified client, and read a watcher's view."
---

# The acceptance suite of M03

What the checks are and what each holds is in `suite.md`. This is how M03's helpers, `tests/_lib/acceptance_m03.sqf`, stand in for another player, forge requests and watch a climber.

## The other on the rope

In `dedicated-two-*` and `dedicated-late-*`, `p2` is the other player. Where one machine must do, the other is a soldier made on `p1`'s machine (`other`), with its movement AI off: a unit local to `p1`'s machine, as a second player's unit is local to theirs, so its requests pass AUTH-02 and the server treats it as any holder. `otherOn` and `otherOff` call the client functions the actions and keys call. A machine moves only its own player's climb, so that soldier is the server's holder and has no climb state, and p1 gets on first where both hold a rope.

## Reading what the mod does

- **Refusals.** `p1`'s machine listens to `agh_refused` (M02's `listen`), and each refusal is held by its reason, `taken` or `outOfReach`.
- **Never moved.** `track` logs the units given each frame. A refused unit is attached to nothing, has `agh_onRope` null and climb state `OFF`, and stays within 0.3 m of where it stood.
- **The server's state.** `srvState` reads the anchor's public variables and `agh_ropeCount`; a request that must change nothing leaves it equal.
- **Every player sees what the server holds.** `seenAlike` reads each player's holder against the server's and its `agh_ropeDrawn` within 1 m of the server's rope (MP-01).
- **A watcher's view.** `watch` logs where a machine draws `p1` (`getPosASLVisual`) each frame; `watchStop` reads the largest change of a frame's step while `p1` moved faster than 0.3 m/s, and the farthest it was drawn back against the climb. The bars are those of `spec/04-functional-requirements.md`, section 1, "A smooth climb as another machine draws it".

## Forging requests

A modified client is `p1`'s own machine sending the server functions of `spec/07-tech-stack.md`, section 6.5, itself, past the actions and their conditions. Each forged request is one the rules would grant were it not forged. A malformed request is a wrong count, a wrong type, a null or an object that is no rope; none may raise a script error or an `agh_refused`.

## What a check leaves to the user

The hints' text (FB-03), how a climber looks to another player, and a crash while holding or after placing (DEF-05).

## What building it learned

- A side passed to or returned from `skd_fnc_on` arrives as a hash map, so `other` takes an index into `[west, east, independent, civilian]`.
- A unit made on another machine travels by net id, and the receiver waits until `objectFromNetId` gives it.
- `agh_holderChanged` is raised on every machine with a player, which a dedicated server is not.
- `call` hands the caller's `_this` on, so a helper that takes nothing is called as `[] call`.
- A unit standing within about 1 m of `p1` while `p1` gets on is shoved by `p1`'s unit, not by the mod.
- Three game windows share one display, and the one that holds the focus takes the mouse, so p2's unit can turn by itself. `putAt` of M17's helpers sets p2's place and facing on p2's machine and waits for the place alone.
- A player who joins starves the other game on the same machine to a few frames a second for some seconds, which ends a check `invalid`. A check whose player leaves does not bring it back: the next check's reset does.
- A number loses its last digits between machines, so two machines' readings of a rope are compared within 1 cm (`alike` of M14's helpers).
- A missed hook has its loose rope only where it lies near the touch of the hook that flew: a forged landing for a late joiner to find is reported where the thrown hook touches.
