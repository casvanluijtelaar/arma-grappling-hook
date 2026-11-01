---
type: User Story
id: US-003
role: player
title: Ride the grapple gun up
kind: feature
requirements: [GUN-01, GUN-02, GUN-06, GUN-07]
description: "As a player, I want to fire the grapple gun at an edge and ride its motorised line, so that I reach a roof fast and alone."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-003 Ride the grapple gun up

As a player, I want to fire the grapple gun at an edge and ride its motorised line, so that I reach a roof fast and alone.

## Acceptance criteria

1. Given the gun is loaded, when I fire it at an edge within its maximum range and it catches, then I am on its line where I fired from, and the key hint shows.
2. Holding climb up moves me up the line at the motor speed, and releasing it holds me still at any point.
3. My stamina does not change on the line, and a full load moves me as fast as an empty one.
4. At the anchor I hang until I climb over, go down or let go.
