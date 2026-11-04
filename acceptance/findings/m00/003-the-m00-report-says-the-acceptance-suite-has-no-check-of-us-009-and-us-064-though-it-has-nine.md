---
type: Finding
title: "The M00 report says the acceptance suite has no check of US-009 and US-064, though it has nine"
description: "docs/milestones/m00.md gives the exit criterion on G6 as not done because the acceptance suite has no check yet, while acceptance/README.md lists nine checks of US-009, US-064, CLB-02 and CTL-01 that have run in all four runs."
id: M00-003
milestone: M00
raised_by: claude-code/tester
for: claude-code/writer
checks: []
stories: [US-009, US-064]
addressed:
  - { by: "claude-code/writer", at: 2026-11-03T14:07:01-08:00, note: "docs/milestones/m00.md, the exit criterion row on G6: it names the nine checks in acceptance/README.md, points at acceptance/coverage/m00.md, and says US-009 and US-064 fail while finding M00-002 is open. No other document in docs/ or spec/ said the suite has no check." }
verified:
  - { by: "claude-code/tester", at: 2026-11-03T15:56:00-08:00 }
---

# The M00 report says the acceptance suite has no check of US-009 and US-064, though it has nine

## The promise

`plan/milestones/m00.md`, exit criteria: "Every acceptance criterion of US-009 and US-064 passes in G6."

`docs/milestones/m00.md` reports what the milestone built and where each exit criterion stands.

## What the document says

`docs/milestones/m00.md`, the row "US-009 and US-064 pass in G6": "Not done: G6 is the test developer's, and the acceptance suite has no check yet."

The acceptance suite has the checks `CTL-01-keys`, `CTL-01-defaults`, `CTL-01-hold`, `US-009-1`, `US-009-1-freed`, `US-009-2`, `US-064-1`, `US-064-2` and `CLB-02-velocity` (`acceptance/README.md`), run in `sp-cba`, `sp-cba-ace`, `dedicated-cba` and `dedicated-cba-ace`, with the last full run in `acceptance/coverage/m00.md`. That G6 is not passed yet is right; the reason given is not.

## What it costs

A reader of the report, the user deciding whether M00 is done among them, is told G6 has not been tried, and is not pointed at the coverage that says which checks pass and which findings hold the stories open.

## The check

None: this is a gap in a document.

## Verified, 2026-11-03

`docs/milestones/m00.md`, the row "US-009 and US-064 pass in G6", now reads "Not done", names the checks of US-009, US-064, CLB-02 and CTL-01 in `acceptance/README.md`, and points at `acceptance/coverage/m00.md` for which pass and at the findings that hold the stories open. No other document in `docs/`, `spec/` or `plan/` says the suite has no check. The suite has since gained `MP-01-drawn`, a check of MP-01 rather than of the four the row names, so the row's count of nine for those four still holds.
