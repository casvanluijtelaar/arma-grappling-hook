---
type: Finding
title: "M01-006 A thrown hook is sometimes neither caught nor missed"
description: "On a dedicated server, the server once refused the landing report of a hook p1 really threw: no decision, no rope and no missed hook followed, so the hook was gone."
id: M01-006
milestone: M01
raised_by: tester
for: backend
checks: [acceptance/m01/US-025-3-container-and-wall-top, acceptance/m01/US-025-4-flat-roof-and-tower-platform, acceptance/m01/US-025-5-rock-cliff, acceptance/m01/US-025-6-balcony-and-window-sill]
stories: [US-001, US-025]
addressed: []
verified: []
---

# M01-006 A thrown hook is sometimes neither caught nor missed

## The promise

THR-02 and THR-03 (`spec/04-functional-requirements.md`): a thrown hook that lands on an edge catches, and one that does not falls as a missed hook the player can pick up. `docs/thrown-hook.md`, "The server's decision": a report tied to its throw is decided, and "Either way the server raises `agh_decided`". AUTH-03 drops only "a forged or repeated report". US-025 criterion 2: "It falls as a missed hook and I can pick it up."

## What the mod does

In `dedicated-hc-cba`, run r-20261209-080256-59, `acceptance/m01/US-025-5-rock-cliff` threw the short hook 26 times at rocks, each from p1's own throw with the game's throw, one throw at a time, and each was decided. The next throw, at `Land_BluntRock_spike`, left the hand and touched the rock, and the server logged

    9:05:10 AGH|refused|agh_fnc_srvLanding|5

and raised no `agh_decided` within 8 s. No rope went up and no missed hook appeared: the hook left p1's inventory and was nowhere. No forged or repeated report was sent in that check. The other runs of the same throws, in every setup, decided every throw (r-20261209-064452-46 to r-20261209-073503-49, r-20261209-080605-61), so it shows about once in some 200 throws on a dedicated server.

## What it costs the player

Now and then a hook the player throws is simply gone: it neither catches nor falls, and there is nothing to pick up. The player loses the item.

## The checks

The checks that throw at the catch targets, `acceptance/m01/US-025-3-container-and-wall-top` to `US-025-6-balcony-and-window-sill`, tagged `M01-006`, list a throw the server does not decide within 8 s as `"no decision"` among the throws the mod got wrong.
