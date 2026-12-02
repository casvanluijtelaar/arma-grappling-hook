---
type: Deferred
title: A throw the server does not see
description: "Tying a landing report to a throw when the throw raises no event the server sees, as Animated Grenade Throwing's throw without the admin's entry does, so such a hook can still catch or miss; for M11."
id: DEF-04
state: planned
milestone: M11
generated: { by: "claude-code/backend", at: 2026-11-04T10:35:52-08:00 }
---

# A throw the server does not see

## Summary

A landing report counts only for a throw the server saw (AUTH-03, `spec/04-functional-requirements.md`, section 1, "Throw a landing report belongs to"). The server sees a throw through CBA's fired handler. Animated Grenade Throwing's throw without the admin's entry raises nothing (`spec/05-integrations.md`, section 4), so its hook's report would be dropped.

## Current behaviour

The server notes a throw in CBA's fired handler, which a vanilla throw raises on every machine (`docs/thrown-hook.md`). A report with no noted throw waits 2 s and is dropped, leaving no rope and no missed hook, so a forged or repeated report cannot make an item.

## The gap

CMP-02 and THR-01 promise that a hook thrown with Animated Grenade Throwing's throw catches, with and without the entry (M11). Without the entry, the thrower's machine finds its hook by looking near the thrower, and the server has no throw to tie the report to.

## Options

1. The server looks for the mod's own hooks in flight near each player, as the thrower's machine does, and notes each as a throw. It is the evidence the server can see for itself (P1); it costs a look per player while hooks fly.
2. The server notes a throw when a hook item leaves a player's inventory between two of its own looks. It needs a look at inventories, and an item moved to a crate looks the same.
3. Without the entry, a report is taken with no throw behind it, as long as the player carries one hook fewer than the server last saw. It gives up part of AUTH-03's tie.

## Recommendation

Option 1: the server sees the hook itself, as it sees a vanilla throw, and the tie of AUTH-03 holds for every throw.

## Acceptance criteria

- With Animated Grenade Throwing and without the admin's entry, a hook thrown at an edge catches and one thrown at a wall face misses, in singleplayer and on a dedicated server.
- A forged or repeated report still leaves neither a rope nor a missed hook (M01's backend checks of forged landing reports).
