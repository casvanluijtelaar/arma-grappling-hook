---
type: Documentation
title: The acceptance suite of M06
description: "How the checks time a frame and a look, stall a game, block one of the mod's calls to the server, put a climber elsewhere, and which texts the tester reads."
---

# The acceptance suite of M06

What the checks are and what each holds is in `suite.md`. This is how M06's helpers, `tests/_lib/acceptance_m06.sqf`, time, stall and block.

## The cost of a frame and of a function

The display caps the game at 60 frames a second, so a cost under the cap does not show. `meter` holds each frame 18 ms and logs its length, and a cost is a difference between two spans on the same machine in the same scene. The game's clock moves in steps of about 1 ms once a session has run a while, so only means are held, never a single reading or a median.

`time` puts a timer round a function the documents name, and `giveBack` puts the function back. The bars of the checks are wide: an exact cost is the backend's to test.

## A game that stalls and a call that never arrives

`stall` holds a frame 0.3 s about once a second, with nested `for` loops: the game ends an unscheduled `while` after 10 000 rounds. A connection that loses packets cannot be made on Shakedown.

A whitelist or BattlEye stops a call before the server runs it. `block` has the server's function do nothing but count, which a climber's machine cannot tell from that. A call that was never made counts as none, and the check fails on it.

## Put elsewhere

A mission that puts the climber into a vehicle takes them off the rope (CLB-10, MP-02). The vehicle is parked nearer than 5 m to the climber, so that the vehicle alone takes them off and not the move of over 5 m in one frame.

## What a machine runs

`running` counts CBA's per-frame handlers, the mission's `EachFrame`, `Draw3D` and `Draw2D` handlers and the mod's scheduled scripts. No command reads the network traffic or the join queue.

## The Workshop page, the change note and the README

A check reads what the mod loads against what the README's table of settings and the item names say: each setting's title, category, default, range and that the server decides it, from CBA's store `CBA_settings_default`, and the names of all settings. No check reads the prose. Before a release the test developer reads the description, the change note and the list of pictures as `hemtt publish --dry-run` prints them, `README.md` and `docs/releasing.md` against US-063, US-081 and US-082, and looks at every picture. Only a `--dry-run` is ever run: `hemtt publish` publishes without asking in a shell that is not interactive.

## What no check drives

A mission that whitelists remote execution, BattlEye, the player's own inventory key beside a missed hook, and whether names, logo and pictures read as the mod's own. The user does these by hand at G7 (`plan/milestones/m06.md`, "Exit criteria").
