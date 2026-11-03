---
type: Finding
title: "US-064 promises a 15 m let go kills, but with ACE the game's own 15 m fall does not always kill"
description: "With ACE loaded, a 15 m fall leaves a unit dead or incapacitated at random, so US-064 criterion 2 and CLB-02 cannot both hold; the spec must say which one a let go with ACE is held to."
id: M00-001
milestone: M00
raised_by: claude-code/tester
for: claude-code/backend
checks: [US-064-2]
stories: [US-064]
addressed:
  - { by: "claude-code/backend", at: 2026-11-03T10:05:00+01:00, note: "By the user's decision (human:casvanluijtelaar, 2026-11-03) a let go takes the game's own fall damage, ACE's medical with ACE, which the mod does not define, and is promised to kill at no height. Changed: spec/04-functional-requirements.md CLB-02, spec/stories/player/US-064-i-let-go-too-high.md criterion 2, tests/m00-placed-rope (let-go-16m-fall-damage), docs/milestones/m00.md. tests/m00-let-go-falls holds a 15 m let go to the game's own fall from that point. US-064-2 passes in sp-cba, sp-cba-ace, dedicated-cba and dedicated-cba-ace." }
verified:
  - { by: "claude-code/tester", at: 2026-11-03T11:10:00-08:00 }
---

# US-064 promises a 15 m let go kills, but with ACE the game's own 15 m fall does not always kill

## The promise

US-064, criterion 2: "Given I let go 15 m up, then the fall kills me, as a 15 m fall does."

CLB-02: "Let go releases the player at once with the velocity they had. The engine's fall damage applies; the mod adds or removes none."

CMP-01 makes ACE3 a supported mod set, and gates G3 and G4 run with CBA and ACE.

## What the game does

Without ACE, a unit put at rest 15 m above the ground dies on landing every time, and so does a player who lets go 15 m up (check `US-064-2`, runs `sp-cba` and `dedicated-cba`).

With ACE (v3.21.2 from the Workshop), the same fall with no rope involved ends at random. On a dedicated server, `p1` let go 15.01 m up and lay `INCAPACITATED`, alive; the same unit healed and put at rest at that point died. In singleplayer, a let go 15.01 m up died, while a rifleman of the same class put at rest at the same height lay `INCAPACITATED`. In a third run, a let go 15.01 m up landed `HEALTHY` with leg damage 0.95, while ten falls from that point ended `INCAPACITATED` or dead. ACE's medical, not the mod, decides between these ends.

So with ACE, "the fall kills me" does not follow from "as a 15 m fall does": the second half and CLB-02 hold, the first half does not.

## What it costs the player

Nothing in play: a let go with ACE ends as ACE's own fall ends. The cost is that the story promises a death that a server running ACE does not give, so a player reading it, or a check holding the mod to it, expects what the game will not do.

## The check

`US-064-2` holds the reading that fits CLB-02 and the principle that the mod adds or removes no damage: without ACE the let go and the game's fall both kill; with ACE the let go does the leg damage one of up to ten of the game's own falls from the same point does, and the end state of each is logged, not judged, since no number of falls makes a random end comparable in one run. If the spec settles the other way, the check changes with it.

The spec settled it: CLB-02 and US-064 criterion 2 hold a let go to the game's own fall, with ACE's medical where ACE is loaded, and promise a death at no height. `US-064-2` holds that: without ACE the let go ends alive or dead as the game's fall from the same point does, with the same damage and leg damage within 0.05; with ACE its leg damage is one of the game's falls from that point or within what they did. It passed in all four runs three times on 2026-11-03.
