---
type: Finding
title: "M00-006 A respawned player has none of the grappling hook actions"
description: "After a player dies and respawns, the new unit carries none of the mod's scroll-menu actions: no place hook, get on, retrieve or let go."
id: M00-006
milestone: M00
raised_by: tester
for: backend
checks: [acceptance/m00/CTL-02-2-actions-after-respawn, acceptance/m00/CTL-02-3-respawn-on-the-rope]
stories: [US-009]
addressed:
  - by: claude-code/backend
    at: 2026-12-09T04:09:00+01:00
    note: "Fixed in 25ce4d2: a respawned unit gets the five actions, a climb state OFF and agh_onRope null (C6, docs/placed-rope.md). acceptance/m00/CTL-02-2-actions-after-respawn passed in dedicated-hc-cba (r-20261209-022508-7, kept session; r-20261209-023513-11), dedicated-hc-cba-ace (r-20261209-023749-12), dedicated-two-cba (r-20261209-024102-13) and dedicated-two-cba-ace (r-20261209-024351-14). Backend test backend/rope/CTL-02-actions-after-respawn failed before the fix (r-20261209-022025-1) and passes in dedicated-hc-cba and dedicated-hc-cba-ace."
verified:
  - by: claude-code/tester
    at: 2026-12-09T05:26:00+01:00
    runs: [r-20261209-042113-3, r-20261209-042338-4, r-20261209-041602-1, r-20261209-041828-2]
    note: "shakedown run --tag M00-006 --repeat 3 in each dedicated setup, the finding's four: dedicated-hc-cba (r-20261209-042113-3), dedicated-hc-cba-ace (r-20261209-042338-4), dedicated-two-cba (r-20261209-041602-1) and dedicated-two-cba-ace (r-20261209-041828-2), 3 of 3 pass for each check in each. The check added, acceptance/m00/CTL-02-3-respawn-on-the-rope, holds a death on the rope 3 m up: the rope freed on the server and every machine with a player, the new unit at climb state OFF and agh_onRope null on p1 and the server, the five actions carried, let go not offered, and get on, let go and retrieve offered and working at the rope's foot. Matches docs/placed-rope.md and PR-14."
---

# M00-006 A respawned player has none of the grappling hook actions

## The promise

CTL-02 (`spec/client-requirements.md`): "Every action is in the interaction menu, the game's scroll menu: the other actions, such as get on, retrieve, place and pick up a hook that missed, and the rope actions of CTL-01 too, beside their keys." `spec/05-integrations.md` has them defined on every client "so a player who joins in progress has them". US-009 has the player let go in the scroll menu at any height.

## What the mod does

On a dedicated server (`dedicated-hc-cba`, `dedicated-hc-cba-ace`, `dedicated-two-cba-ace`), p1's first unit carries "Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope" and "Let go of the rope". p1 dies (`setDamage 1`, or with ACE a fall from the top of a rope) and the mission respawns it at once. The new unit's actions are "Inventory" and "OpenBag" only, and stay so: none of the five is on it, so none is offered, even with the long placed hook in its inventory. A session reset does not bring them back; leaving and joining again does.

## What it costs the player

A player who died once in a mission can no longer place a hook, get on a rope, take a rope down or let go of one from the scroll menu, for the rest of the mission, unless they leave the server and join again.

## The check

`acceptance/m00/CTL-02-2-actions-after-respawn`, tagged `M00-006`, in every dedicated setup. It fails with "the respawned unit carries the five actions: expected == [], got [the five titles]".
