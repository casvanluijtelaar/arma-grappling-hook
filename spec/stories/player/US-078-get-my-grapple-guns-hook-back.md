---
type: User Story
id: US-078
role: player
title: Get my grapple gun's hook back
kind: feature
requirements: [GUN-03, ITM-04, RET-01]
description: "As a player, I want my grapple gun's rope to stay up for the squad and to take it back when we are done, so that one hook serves us all and I can fire it again."
generated: { by: "claude-code/backend", at: 2026-12-17T22:00:00+01:00 }
---

# US-078 Get my grapple gun's hook back

As a player, I want my grapple gun's rope to stay up for the squad and to take it back when we are done, so that one hook serves us all and I can fire it again.

## Acceptance criteria

1. When I climb over, let go, reach the ground or leave the rope in any other way, the gun's rope stays up, and any player can climb it, one at a time.
2. When somebody retrieves it, they get the thrown hook I fired, the same version; I load the gun with it and fire again, or throw it.
3. With more hooks on me I can load the gun and fire again while its first rope is still up.
4. The server's rope count is one higher with the gun's rope up and one lower once it is retrieved, as with every rope.
