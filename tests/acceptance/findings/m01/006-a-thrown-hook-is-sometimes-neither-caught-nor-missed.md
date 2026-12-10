---
type: Finding
title: "M01-006 A thrown hook is sometimes neither caught nor missed"
description: "On a dedicated server, the server once refused the landing report of a hook p1 really threw: no decision, no rope and no missed hook followed, so the hook was gone."
id: M01-006
milestone: M01
raised_by: tester
for: backend
checks: [acceptance/m01/THR-03-a-thrown-hook-never-disappears]
stories: [US-001, US-025]
addressed:
  - by: claude-code/backend
    at: 2026-12-09T14:30:00+01:00
    note: "In dedicated-hc-cba (r-20261209-100430-13) the server got p1's throw with a null projectile, for a hook that touched within a frame of leaving the hand, and noted no throw, so the landing report a frame later had none to answer and was refused. The server now notes a throw whether or not its fired event carries the projectile (c20bd67; docs/thrown-hook.md, 'Finding the throw'). Test backend/throw/AUTH-03-throw-the-server-sees-without-its-hook fails before the fix and passes after. acceptance/m01/THR-03-a-thrown-hook-never-disappears passes 3 of 3 in dedicated-hc-cba, with the test 3 of 3 (r-20261209-140845-12)."
verified:
  - by: claude-code/tester
    at: 2026-12-10T00:30:00+01:00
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

`acceptance/m01/THR-03-a-thrown-hook-never-disappears`, tagged `M01-006`, in `sp-*` and `dedicated-hc-*`, holds this promise alone: p1 throws the short hook 30 times, at a wall face that misses and onto a container top, and the check fails with "the server decides every throw within 8 s" or "every thrown hook is a rope or a missed hook after its decision" when one is not, whichever way each throw is decided. Whether a throw at a lip catches is US-025 criterion 3, held by M01-004 and M01-005, so the catch targets' checks `US-025-3` to `US-025-6` carry no `M01-006` tag; they still list a throw the server does not decide within 8 s as `"no decision"`.

## At the verify of 2026-12-10

At `e9301ad`, `acceptance/m01/THR-03-a-thrown-hook-never-disappears` passes 3 of 3 in `sp-cba` (`r-20261209-230119-7`), once in `sp-cba-ace` (`r-20261210-000957-8`) and once in `dedicated-hc-cba` (`r-20261210-002425-9`): 30 throws a run, each decided within 8 s and each a rope or a missed hook after. The catch targets' checks threw over 500 more hooks in the same runs and listed none as `"no decision"`.
