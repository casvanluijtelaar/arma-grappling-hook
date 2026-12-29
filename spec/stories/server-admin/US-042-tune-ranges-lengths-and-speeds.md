---
type: User Story
id: US-042
role: server-admin
title: Tune ranges, lengths and speeds
kind: feature
requirements: [CFG-01, CFG-03, GL-01, GUN-06, CLB-04, THR-01]
description: "As a server admin, I want to tune the ranges, rope lengths, the climbing and motor speeds, the edge and room numbers and the rope limit, so that the mod fits my community and my server."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-042 Tune ranges, lengths and speeds

As a server admin, I want to tune the ranges, rope lengths, the climbing and motor speeds, the edge and room numbers and the rope limit, so that the mod fits my community and my server.

## Acceptance criteria

1. Every setting of the spec is on the server tab of the CBA settings, with its default and its range.
2. A value I set on the server is the value every player's machine uses, whatever their own setting.
3. A changed value applies from the next action on.
4. The grapple gun's launch speed is a setting: at its default a hook fired at 45° carries about 100 m over flat ground. The 40mm round's is one of its own: at its default a round fired at 45° carries about 50 m, from every launcher. The ropes of both are as long as the one rope length setting of the rounds, 100 m by default, and the grappling hooks of 15 m and 30 m have a rope length setting each.
5. How much load slows hand climbing and walking the wall is a setting, the load slowdown multiplier.
6. The thrown hook's launch speed is a setting, the same at every elevation: at its default a hook thrown at 45° carries about 20 m over flat ground.
