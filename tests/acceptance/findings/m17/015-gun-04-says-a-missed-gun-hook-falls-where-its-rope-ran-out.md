---
type: Finding
title: "M17-015 GUN-04 says a missed gun hook falls where its rope ran out"
description: "A spec contradiction for the backend: GUN-04 has a missed gun hook fall 'from where its rope ran out (ROPE-11)', where ROPE-11, US-017 criterion 2, section 1's grapple gun reach and the user's decision of 2026-12-20 say a hook flies its whole shot and its rope does not stop it."
id: M17-015
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-017-2-4-a-shot-at-the-sky-flies-on-past-its-rope-and-the-hook-picked-up-is-used-again]
stories: [US-017]
addressed:
  - { by: "claude-code/backend", at: 2026-12-21T00:45:00+01:00, note: "Settled in the spec by ROPE-11, US-017 criterion 2 and the user's decision of 2026-12-20 in spec/client-requirements.md (THR-03): GUN-04 in spec/04-functional-requirements.md reads 'On a miss the hook falls from where it touched, having flown its whole shot whatever its rope's length (ROPE-11), and lies on the ground with its loose rope as THR-03 says.' No other live document of spec/, docs/ or plan/ has a rope that runs out stop a hook; the run-out in docs/milestones/m17.md is the report of its removal. No mod change: the mod flies the hook on already. Check: US-017-2-4 passed in sp-cba, run r-20261221-003135-1." }
verified:
  - { by: "claude-code/tester", at: 2026-12-21T01:46:00+01:00 }
---

# M17-015 GUN-04 says a missed gun hook falls where its rope ran out

## The promises that disagree

- `spec/04-functional-requirements.md`, GUN-04: "On a miss the hook falls from where it touched, or from where its rope ran out (ROPE-11), and lies on the ground with its loose rope as THR-03 says."
- ROPE-11, as M17-013 quotes it, "The rope does not stop the hook": "A hook flies the whole of its throw or shot, whatever its rope's length, and comes down where its flight takes it, its loose rope with it; how far it catches is the server's landing decision (PR-04, outOfReach), not its flight."
- US-017 criterion 2: "Given I fire it where there is nothing within its rope's length, the sky included, then the hook flies on as the shot takes it, its rope does not stop it, and it lies where it comes down with all its rope, nothing of it left where I fired from."
- Section 1, "Grapple gun reach": "A hook catches no further than its rope (PR-04), though it flies on past it (ROPE-11)", and `spec/07-tech-stack.md`, section 8, rejects "A hook that stops in flight and falls where its rope runs out", the user's decision of 2026-12-20.

GUN-04's "or from where its rope ran out" is the one sentence that still has a rope that runs out stop a hook.

## What the mod does

As ROPE-11 and US-017 say: a gun hook fired at about 45° over open ground flies on past its rope, first touches the ground hundreds of metres out, is a miss with `outOfReach`, and lies there with its rope (`acceptance/m17/US-017-2-4`, run `r-20261220-235132-2`, passed).

## What it costs

Nothing for the player. A reader of GUN-04 alone, a test developer or a backend developer, builds or checks the run-out the user had removed.

## The check that holds it

`acceptance/m17/US-017-2-4-a-shot-at-the-sky-flies-on-past-its-rope-and-the-hook-picked-up-is-used-again` reads ROPE-11 and US-017 criterion 2 (`tests/acceptance/docs/m17-suite.md`, "A hook that flies on past its rope").
