---
type: Finding
title: "M17-018 US-012 says a half load halves the hand climb, where CLB-04 slows it by a quarter"
description: "A spec contradiction for the writer: US-012 criterion 2 has a player carrying half of what a soldier can carry climb by hand at half the hand speed, where CLB-04 and section 1's load slowdown multiplier, 0.5 by default, give that player three quarters of it."
id: M17-018
milestone: M17
raised_by: tester
for: writer
checks: [acceptance/m17/CLB-04-the-load-slowdown-multiplier-sets-how-much-load-slows-a-hand-climb]
stories: [US-012, US-042]
addressed:
  - by: claude-code/writer
    at: 2026-12-21T13:10:46+01:00
    note: "Settled from spec/client-requirements.md, CLB-04: the user asked for the load slowdown multiplier at 'maybe half of what it is now' (human:casvanluijtelaar, 2026-12-21), which CLB-04 and section 1 of spec/04-functional-requirements.md carry as 0.5. Changed spec/stories/player/US-012-climbing-tires-me-like-sprinting.md, criterion 2: a half load climbs by hand at three quarters of the hand speed at the default multiplier of 0.5, slower with more, never below the load factor floor. No other live document disagrees: spec/04-functional-requirements.md (section 1 and CLB-04), spec/stories/server-admin/US-042, docs/climbing.md, docs/testing.md and docs/milestones/m17.md already state the multiplier at 0.5; there is no root README.md."
verified:
  - by: claude-code/tester
    at: 2026-12-21T17:23:30Z
---

# M17-018 US-012 says a half load halves the hand climb, where CLB-04 slows it by a quarter

## The promises that disagree

- `spec/stories/player/US-012-climbing-tires-me-like-sprinting.md`, criterion 2: "Carrying half of what a soldier can carry, I climb by hand at half the hand speed; with more, never slower than the load factor floor allows."
- `spec/04-functional-requirements.md`, CLB-04: "Hand climb speeds and the sideways speed, not the motor speed, are multiplied by (1 − multiplier × load), never below the load factor floor and never above 1 ... the multiplier is the load slowdown multiplier setting, 0.5 by default (section 1)."
- Section 1, "Load slowdown multiplier": 0.5 by default, the user's decision of 2026-12-21 (`human:casvanluijtelaar`, `spec/client-requirements.md`, CLB-04): the full slowdown was "a bit excessive ... default to maybe half of what it is now".

At a load of 0.5 and the default multiplier, CLB-04 gives 1 − 0.5 × 0.5 = 0.75 of the hand speed. US-012 criterion 2 gives 0.5, which CLB-04 gives only with the multiplier at 1. US-012 names no setting, so it reads as the default. The addressed entry of M17-017 says no contract change disagrees with a story; this one does.

## What the mod does

As CLB-04 says: with a load of about 0.6, p1 climbs up and down at its speed times (1 − 0.5 × load) at the default multiplier, times 1 at 0 and times (1 − load) at 1, each within 10 % (`acceptance/m17/CLB-04`, `sp-cba`, run `r-20261221-120228-1`, passed).

## What it costs

Nothing for the player: CLB-04 is what the user asked for. A reader of US-012 alone, a test developer or a backend developer, checks or builds the full slowdown the user found excessive, and a check of US-012 criterion 2 written from it fails a mod that keeps the user's decision.

## The check that holds it

`acceptance/m17/CLB-04-the-load-slowdown-multiplier-sets-how-much-load-slows-a-hand-climb` reads CLB-04 at the multiplier's default, 0 and 1 (`tests/acceptance/docs/m17-suite.md`, "Load and the load slowdown multiplier"). It stays as it is: CLB-04 and section 1 carry the user's decision, and US-012 criterion 2 is the sentence that disagrees.
