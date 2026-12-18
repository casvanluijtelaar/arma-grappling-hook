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
  - **What waits on it.** Nothing in M17, which brings in the rope's physics and keeps CLB-14's swing, CLB-16's ground under the feet included. A milestone for the climber is planned only once the question is answered.
  - **When.** After the user has seen M17's rope in the game, in M17's G7 check. This is the user's decision of 2026-12-18 (`human:casvanluijtelaar`).
  - **Options.** (a) CLB-14's swing stays, and the rope's physics hangs from the climber's hip as M17 builds it. (b) The prototype's climber replaces CLB-14's swing, in a milestone of its own after M17, with its own spike in the game, as SPK-10 is for the rope, for its cost and for how it looks on every machine.
  - **Recommendation.** (a) for 0.1.0, and (b) weighed after the user has looked, if the swing feels wrong beside a rope with physics.
  - **Reason.** The climber moves the player's own body, which the server and every machine must see alike (MP-01, AUTH-06), and SPK-09 measured the rope, not the climber, in the game's budget (PERF-02). What M17 shows of the rope beside today's swing is what the decision needs.

A decision the requirements and the research cannot settle is added here as a question. It names what waits on it, the options, a recommendation and the reason, so the client can answer yes or change it. Once the client answers, the answer is written into the spec in place and the question is dropped from this file.
