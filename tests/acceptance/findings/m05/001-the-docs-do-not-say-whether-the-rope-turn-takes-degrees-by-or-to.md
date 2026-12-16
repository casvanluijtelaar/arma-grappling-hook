---
type: Finding
title: "M05-001 docs/climbing.md does not say whether agh_fnc_ropeTurn turns by or to its degrees"
description: "The contract's turn function on the rope takes \"degrees\" and returns \"the turn\" without saying whether the argument is how far to turn or where to turn to; the mod turns by it, which a check could only learn by running it."
id: M05-001
milestone: M05
raised_by: tester
for: backend
checks: [acceptance/m05/US-008-2-switch-turn-aim-fire-and-reload-on-the-rope, acceptance/m05/US-008-2-2-weapon-up-swinging-and-turned-all-the-way-round-swung-clear]
stories: [US-008]
addressed: []
verified: []
---

# M05-001 docs/climbing.md does not say whether agh_fnc_ropeTurn turns by or to its degrees

**The promise.** A check uses only what the contract names (`spec/07-tech-stack.md`, section 6), and turning on the rope is reached through `docs/climbing.md`, "State, functions and events":

> `agh_fnc_ropeTurn [unit, degrees]` | the climber's machine | Turns the climber about the rope in their hands, if the keep-out allows; returns the turn, -180 to 180 degrees from facing the face (CLB-03, CLB-14)

The return value is defined, "from facing the face"; the argument is not. It reads as either "turn to this many degrees from facing the face" or "turn by this many degrees", as the mouse does.

**What the mod does.** It turns by the argument. In `sp-cba`, at rest against M00's face, `[player, 60]` turned p1 to 60 and returned 60; `[player, -60]` after it turned p1 back to 0 and returned 0; `[player, 0]` changed nothing; `[player, 180]` from 0 was not taken and returned 0 (runs `r-20261216-003251-2`, `r-20261216-004257-9`). The checks were rewritten to that reading and pass in every setup (`tests/acceptance/coverage/m05.md`).

**What it costs.** Nothing in game: the player turns with the mouse. It costs whoever drives the mod from the contract, a check, another mod or a mission, a guess at what the call does, and a reading the docs do not back: a check written to the other reading fails against a mod that is right.

**What would close it.** `docs/climbing.md` says the argument is the turn to make, in degrees, positive to the climber's right, as a mouse turn gives it, and the return value where the climber ends. The checks named hold the mod to it.
