---
type: Finding
title: "M00-006 A respawned player has none of the grappling hook actions"
description: "After a player dies and respawns, the new unit carries none of the mod's scroll-menu actions: no place hook, get on, retrieve or let go."
id: M00-006
milestone: M00
raised_by: tester
for: backend
checks: [acceptance/m00/CTL-02-2-actions-after-respawn]
stories: [US-009]
addressed: []
verified: []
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
