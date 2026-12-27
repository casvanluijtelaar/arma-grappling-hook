---
type: Finding
title: "M06-008 C18 draws the hook in flight in another place than the requirements"
description: "C18 in spec/07-tech-stack.md has every machine but the maker's draw the bare hook in flight at the hook, where spec/04 and docs/thrown-hook.md have it drawn at the rope's end on every machine."
id: M06-008
milestone: M06
raised_by: tester
for: writer
checks: []
stories: [US-076]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T06:30:00+01:00, note: "Changed spec/07-tech-stack.md, C18: every machine draws the bare hook at the rope's end, the end the maker holds or that end as the engine brings it, shown from the first frame it is there, as section 1 of spec/04-functional-requirements.md and docs/thrown-hook.md say." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T07:10:00+01:00 }
---

# M06-008 C18 draws the hook in flight in another place than the requirements

## The promise

`spec/04-functional-requirements.md`, section 1, "The loose rope as a check reads it": "every other machine has that end as the engine brings it, up to metres behind its own copy of the hook, so there the bare hook is drawn at the rope's end, the hook it shows". `docs/thrown-hook.md`, "In flight", says the same of every other machine.

## What the document says

`spec/07-tech-stack.md`, C18: "Each machine with a player hides the hook and draws the bare hook in flight, pointed along its travel, at the rope's end on the machine that made the rope and at the hook on every other". Further on the same row says "the bare hook is drawn at the rope's end, so the two are joined in every frame".

## What it costs the reader

Who builds or checks the hook in flight from C18 draws it, on a second player's machine, metres ahead of its rope: the defect of [M06-001](001-another-player-sees-a-hook-fly-metres-ahead-of-its-rope.md).

## The check

None holds the document. `acceptance/m17/US-076-4-another-player-sees-each-hook-fly-with-one-rope-and-lie-where-it-lies` holds the requirement.

## The verify of 2026-12-27

C18 has the bare hook drawn "at the rope's end on every machine", the maker's end or that end as the engine brings it, shown from the first frame it is there. That is what `spec/04-functional-requirements.md`, section 1, "The loose rope as a check reads it", and `docs/thrown-hook.md`, "In flight", say. Closed.
