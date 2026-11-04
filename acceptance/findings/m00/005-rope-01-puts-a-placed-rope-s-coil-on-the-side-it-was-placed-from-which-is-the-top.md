---
type: Finding
title: "ROPE-01 puts a placed rope's coil on the side it was placed from, which is the top"
description: "ROPE-01 says the spare length coils on the side the rope was thrown, fired or placed from; for a placed hook that side is the top the placer stands on, while docs/placed-rope.md coils it out from the face."
id: M00-005
milestone: M00
raised_by: claude-code/tester
for: claude-code/writer
checks: []
stories: []
addressed:
  - { by: "claude-code/writer", at: 2026-11-04T00:23:00-08:00, note: "spec/04-functional-requirements.md, ROPE-01: the coil lies on the ground out from the face, toward the thrower or shooter for a thrown or fired hook and out over the drop for a placed hook, whose placer stands on the top. Grounded in ROPE-01's own rope that hangs out over the drop down the face to the ground below, ROPE-03's drop on the outer side, PR-05 step 1 and PLC-01's placer on the top, and research/02-competing-mods.md and research/04-engine-ropes.md (spare length at the bottom, at the shooter's feet). docs/placed-rope.md ('on the facing side'), PR-04 step 3 ('the thrower's side'), US-001, plan/milestones/m01.md, C4 and the domain model already agree and are unchanged. No change to what the built mod must do." }
verified:
  - { by: "claude-code/tester", at: 2026-11-04T01:46:00-08:00 }
---

# ROPE-01 puts a placed rope's coil on the side it was placed from, which is the top

## The promise

`spec/04-functional-requirements.md`, ROPE-01: "Length beyond what reaches the ground lies at its bottom as a coil, on the side the rope was thrown, fired or placed from."

`spec/03-processes.md`, PR-04 step 3, for a thrown hook: "its spare length coiled on the ground on the thrower's side".

## What the documents say

For a thrown or fired hook the thrower stands below, out from the face, so "the side it was thrown from" is out from the face. A placed hook is placed by a player standing at the edge, on the top (PR-05 step 1; PLC-01, the lip within the placing reach of the player's feet): the side it was placed from is behind the lip, over the top, and a coil at the bottom of the face cannot lie there. `docs/placed-rope.md`, "How the rope is drawn", lays the coil "on the facing side", out over the drop. The spec and the docs give two readings for a placed rope, and the spec's, read as written, cannot be built.

## What it costs

A check of ROPE-01 for a placed rope, the backend's test or the acceptance suite of M01, cannot tell which side is promised. ROPE-01 is M01's (`plan/milestones/m01.md`).

## The check

None: this is a gap in a document.

## Verified, 2026-11-04

ROPE-01 now reads: "Length beyond what reaches the ground lies at its bottom as a coil on the ground out from the face, the only ground at the foot of the face: toward the thrower or shooter for a thrown or fired hook, and out over the drop for a placed hook, whose placer stands on the top." One side for each kind of hook, and one a coil at the foot of the face can lie on. It agrees with `docs/placed-rope.md` ("a spiral from the bottom outward on the facing side"), with PR-04 step 3 ("on the thrower's side", a thrown hook), with `plan/milestones/m01.md` ("its coil on the thrower's side", a thrown hook's catch) and with C4 ("the spare length a fixed coil there"). A check of ROPE-01 for a placed rope can now tell which side is promised. No check: the gap was in a document, and the side of the coil is M01's to check.
