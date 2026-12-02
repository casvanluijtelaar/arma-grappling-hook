---
type: Deferred
title: A crash a check can cause
description: "Letting a Shakedown check make a game client crash and judge what the mod does about it, so the crash half of PLAT-09, US-029 and US-031 is checked by itself as the disconnect half is; for M03."
id: DEF-05
state: planned
milestone: M03
generated: { by: "claude-code/backend", at: 2026-11-26T19:47:46+01:00 }
---

# A crash a check can cause

## Summary

PLAT-09, US-029 criterion 1 and US-031 criterion 1 promise what happens when a player's game leaves the mission or crashes. Under Shakedown 0.2.0 a check can make a client leave, and cannot make one crash (`spec/07-tech-stack.md`, section 6.7, "Late joiners, leaving and headless clients").

## Current behaviour

`skd_fnc_leave` has the server kick the client, which the server sees as a disconnect, and `skd_fnc_join` brings it back (Shakedown 0.2.0, `spec/contract/check-api.md`, "Joining and leaving"). A game process that ends without the runner asking is a lost machine: the check running ends `invalid` / `machine-lost` and the session is broken (`docs/outcomes-and-broken-sessions.md`). Shakedown's fixture mod can crash a client on demand, but a release holds no fixture mod (`docs/install.md`), and failure simulation is not in its contract yet (`spec/contract/check-api.md`, "Not in this contract yet"). Before M15, `tests/m00-placed-rope` ended the placer's process through the harness, and M15 ports that step as a leave.

## The gap

A crash differs from a kick in what the server sees: no disconnect message, the player dropped only at the server's disconnect timeout. The crash half of PLAT-09, US-029 and US-031, which M03 lands, has no check that runs by itself.

## Options

1. Shakedown gains a way for a check to end a client's process that the runner expects, such as a crash mode of `skd_fnc_leave` or the failure simulation its contract names, and records it as the check's own act rather than a lost machine. The mod's checks then cover the crash as they cover the leave.
2. The mod's backend tests load a test-only addon of the mod's own with an extension that ends its process on demand, as Shakedown's fixture does, with the check marking that machine's end as expected. It needs Shakedown to accept a planned end, which is option 1's half anyway.
3. The checks cover the leave, and the user checks the crash by hand in M03's G7, ending a client's process from the test machine while a check holds the situation through a hand over. It gives up running that half by itself, which GEN-01 promises, so it goes to the user.

## Recommendation

Option 1, asked of Shakedown's project before M03 starts, with option 3 as the fallback that goes to the user.

## Acceptance criteria

- On `dedicated-cba`, a check makes the client holding a rope crash, and the rope reads free on the server and every other machine as soon as the server drops that player (US-029 criterion 1).
- A check makes the client that put a rope up crash, and the rope stays and anyone can use it (US-031 criterion 1).
- Neither check ends `invalid`, and the session is not broken by the crash.
