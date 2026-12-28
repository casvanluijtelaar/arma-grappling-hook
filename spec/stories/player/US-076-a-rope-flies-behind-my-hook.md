---
type: User Story
id: US-076
role: player
title: A rope flies behind my hook
kind: feature
requirements: [ROPE-11, FB-01, PERF-02]
description: "As a player, I want the hook I throw or fire to pull a rope behind it, so that it looks as if I really throw a rope."
generated: { by: "claude-code/backend", at: 2026-12-17T22:00:00+01:00 }
---

# US-076 A rope flies behind my hook

As a player, I want the hook I throw or fire to pull a rope behind it, so that it looks as if I really throw a rope.

## Acceptance criteria

1. When I throw a hook or fire one from the grapple gun, the hook in flight is the empty hook, without the bundle of rope, and the game's own rope trails from it, joined to it in every frame I see, its other end free, swinging and falling behind it by the game's physics.
2. When it catches, the rope that hangs from the edge takes the loose rope's place as soon as it is laid, within one second of the hook touching when no other hook lands with it; I never see both, nor neither, and I see one hook fly in and stay, none that jumps.
3. When it finds no edge, the loose rope stays tied to the hook and falls with it, and once the hook lies still the rope laid from it takes the loose rope's place. When it is a miss, the loose rope lies with it where the game's physics lays it; on a roof the part of it that is not on the hook may hang through the roof, as the game's rope meets the ground and not buildings.
4. Every other player sees the hook fly with a rope behind it and lie in the same place as I do, its rope tied to it, a player who joins later included. How the loose rope flies and lies may differ from player to player; the rope laid from the hook is the same for everyone.
5. Nobody can get on the loose rope or retrieve it; picking a missed hook up takes it away for everyone.
6. My throw goes as far as its launch speed carries it: the rope does not shorten it.
