---
type: Deferred
title: A crash a check can cause
description: "Letting a Shakedown check make a game client crash and judge what the mod does about it, so the crash half of PLAT-09, US-029 and US-031 is checked by itself as the disconnect half is; until then the user checks the crash by hand in G7, M03's fallback."
id: DEF-05
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-11-26T19:47:46+01:00 }
---

# A crash a check can cause

## Summary

PLAT-09, US-029 criterion 1 and US-031 criterion 1 promise what happens when a player's game leaves the mission or crashes. Under Shakedown 0.2.6 a check can make a client leave, and cannot make one crash (`spec/07-tech-stack.md`, section 6.7, "Late joiners, leaving and headless clients").

## Current behaviour

`skd_fnc_leave` has the server kick the client, which the server sees as a disconnect, and `skd_fnc_join` brings it back (Shakedown 0.2.6, `engineering/spec/contract/check-api.md`, "Joining and leaving"). A game process that ends without the runner asking is a lost machine: the check running ends `invalid` / `machine-lost` and the session is broken (`docs/outcomes-and-broken-sessions.md`). Shakedown's fixture mod can crash a client on demand, but a release holds no fixture mod (`docs/install.md`), and failure simulation is not in its contract yet (`engineering/spec/contract/check-api.md`, "Not in this contract yet"). M00's check of the placer leaving uses `skd_fnc_leave` in place of a crash.

M03 takes option 3, the fallback, under the user's standing instruction of 2026-12-09 that the coordinator asks no questions and takes the option a round recommends (`coordinator.md`): the crash half is a step of M03's G7, `backend/g7/US-029-crash-while-holding`, in which the user ends the game process of a client that holds the rope it put up, and the round reads from the server's log when the server freed the rope and that the rope stayed (`docs/milestones/m03.md`, "G7"). The user did that step on 2026-12-15, ending the client's game by hand, and the server freed the rope once, 76.2 s after the hand over, with the rope still up (`plan/milestones/m03.md`, "G7 results"); M03 takes the user's doing the step as their agreement to the fallback, and closed on it. The crash of a player who put a rope up, after which another player uses it (US-031 criterion 1), needs a second player and is carried by DEF-07 to M06. The leave half was run by itself in `dedicated-hc-*` and in `dedicated-two-*` (US-029, US-031), by tests that are deleted since 2026-12-28 and in git at `26bfd9d`; the test developer's checks of M14's step 5 hold it from then on. The mod frees a rope on the server's disconnect event, which a crash raises too once the server drops the player, so the two halves run the same code from that event on (`docs/multiplayer.md`, "Disconnect").

## The gap

A crash differs from a kick in what the server sees: no disconnect message, the player dropped only at the server's disconnect timeout. The crash half of PLAT-09, US-029 and US-031, which M03 lands, has no check that runs by itself.

## Options

1. Shakedown gains a way for a check to end a client's process that the runner expects, such as a crash mode of `skd_fnc_leave` or the failure simulation its contract names, and records it as the check's own act rather than a lost machine. The mod's checks then cover the crash as they cover the leave.
2. The mod's backend tests load a test-only addon of the mod's own with an extension that ends its process on demand, as Shakedown's fixture does, with the check marking that machine's end as expected. It needs Shakedown to accept a planned end, which is option 1's half anyway.
3. The checks cover the leave, and the user checks the crash by hand in M03's G7, ending a client's process on the machine while a check holds the situation through a hand over. It gives up running that half by itself, which GEN-01 promises, so it goes to the user.

## Recommendation

Option 1, asked of Shakedown's project before M03 starts, with option 3 as the fallback that goes to the user.

## Acceptance criteria

- On `dedicated-two-cba`, a check makes the client holding a rope crash, and the rope reads free on the server and every other machine as soon as the server drops that player (US-029 criterion 1).
- A check makes the client that put a rope up crash, and the rope stays and anyone can use it (US-031 criterion 1).
- Neither check ends `invalid`, and the session is not broken by the crash.
