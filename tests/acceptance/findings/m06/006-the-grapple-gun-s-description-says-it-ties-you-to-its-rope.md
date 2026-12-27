---
type: Finding
title: "M06-006 The grapple gun's description says it ties you to its rope"
description: "The grapple gun's text in the inventory and the Arsenal says it ties you to its rope, where GUN-02 has its rope held by nobody, the shooter included."
id: M06-006
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m06/GUN-02-the-gun-s-description-does-not-say-its-rope-ties-you]
stories: [US-063]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T06:30:00+01:00, note: "The description reads: Fires a grappling hook whose rope hangs from the edge it catches; its motor takes you up and down any rope. No other text of the mod, the README or the documents says the gun ties its shooter to the rope. backend/gun/GUN-02-the-gun-s-text-says-its-rope-hangs-from-the-edge failed without it (r-20261227-044432-5) and passes; the named check passes in sp-cba (r-20261227-052100-7)." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T07:10:00+01:00 }
---

# M06-006 The grapple gun's description says it ties you to its rope

## The promise

GUN-02: "on a catch the rope hangs from the lip as ROPE-01 says, its coil toward where the hook left, held by nobody, the shooter included, who walks to it and gets on as on any rope". The README tells players the same: "Its rope ties nobody: walk to it and get on as on any rope."

## What the mod does

The description of `agh_gun` (`descriptionShort`) reads: "Fires a grappling hook to an edge and ties you to its rope; its motor takes you up and down any rope." The mod itself does as GUN-02 says (`acceptance/m17/US-003-1-a-catch-hangs-the-gun-s-rope-free-and-ties-me-to-nothing`).

## What it costs the player

A player who reads the gun's own text fires it at a roof from a ledge and expects to hang on its rope.

## The check

`acceptance/m06/GUN-02-the-gun-s-description-does-not-say-its-rope-ties-you` fails with "the gun's description does not say it ties you to its rope".

## The verify of 2026-12-27

On the mod of `main` at `2b40081` the description reads "Fires a grappling hook whose rope hangs from the edge it catches; its motor takes you up and down any rope.", as GUN-02 has it. The check passes in `sp-cba` (`r-20261227-053522-1`). None of the texts of the mod's six other items, read from the game in the same session, speaks of a tie, nor does the README but to say the gun's rope ties nobody. Closed.
