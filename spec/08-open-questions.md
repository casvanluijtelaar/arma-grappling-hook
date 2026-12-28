---
type: Specification
title: Open questions
description: "The decisions the spec of arma-grappling-hook leaves open, each with what waits on it, the options, a recommendation and the reason for it."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Open questions

- **OQ-01 The prototype's climber.** SPK-09's prototype (`prototypes/rope/`) has a climber of its own, a body moved by forces on its legs, feet and hands against the wall, beside the rope. The question is whether that climber replaces the swing of CLB-14 for a player on a rope, or the rope's physics alone comes into the mod and CLB-14's swing stays.
  - **What waits on it.** Nothing in release 0.1.0, which keeps the posed rope and CLB-14's swing, CLB-16's ground under the feet included. A milestone for the climber is planned only once the question is answered.
  - **When.** With the rope's physics (DEF-03), which the user discusses before it is planned: the user's decision of 2026-12-18 (`human:casvanluijtelaar`) was to answer it after seeing a rope with physics in the game, and SPK-10 found that rope several times over its budget, so release 0.1.0 ships the posed rope.
  - **Options.** (a) CLB-14's swing stays, and the rope's physics hangs from the climber's hip once the rope's physics is in. (b) The prototype's climber replaces CLB-14's swing, in a milestone of its own after the rope's physics, with its own spike in the game, as SPK-10 is for the rope, for its cost and for how it looks on every machine.
  - **Recommendation.** (a) when the rope's physics comes in, and (b) weighed after the user has looked, if the swing feels wrong beside a rope with physics.
  - **Reason.** The climber moves the player's own body, which the server and every machine must see alike (MP-01, AUTH-06), and SPK-09 measured the rope, not the climber, in the game's budget (PERF-02). SPK-10 found the rope alone four times dearer per point in SQF than the prototype's count (`docs/milestones/m17.md`), so a climber stepped as the prototype steps it would need its own measure. What a rope with physics shows beside today's swing is what the decision needs.

- **OQ-02 Crossing the crest of a wall.** A rope over a wall can be climbed on both sides (CLB-13), and a player climbing up either side stops at the crest, where there is no room to stand. The question is how they get to the other side of it.
  - **What waits on it.** Climb over at a crest, in M14's climbing (`plan/milestones/m14.md`). Laying the rope, and climbing each side from its own foot, wait on nothing.
  - **When.** Before M14 builds the climb by parts.
  - **Options.** (a) Climb over, by its key or its menu action, takes the player over the crest and hangs them on the other side at its top, still on the rope. (b) Holding climb up carries them over the crest without stopping, and climb down then takes them down the far side. (c) Climb over takes them off the rope as at any top, and they drop on the far side.
  - **Recommendation.** (a).
  - **Reason.** The user's demo of M14 climbs one side and goes down the other, and the rope is a stop only where there is room to stand (the user's decision of 2026-12-28, `human:casvanluijtelaar`), so the player stays on the rope. Past a crest up becomes down, so (b) gives one held key two meanings and carries a player into view of the far side unasked, where CLB-06 lets them wait at a top and choose. (c) drops a player from the height of the wall.

A decision the requirements and the research cannot settle is added here as a question. It names what waits on it, the options, a recommendation and the reason, so the client can answer yes or change it. Once the client answers, the answer is written into the spec in place and the question is dropped from this file.
