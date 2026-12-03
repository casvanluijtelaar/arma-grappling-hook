---
type: User Story
id: US-075
role: player
title: Rope actions on a player-hosted server
kind: system fail
requirements: [GEN-01, PLAT-01]
description: "As a player, I want every rope action to work on a server another player hosts, the host included, just as on a dedicated server, so that a small group can use ropes without renting a server."
generated: { by: "claude-code/writer", at: 2026-12-03T10:00:00+01:00 }
---

# US-075 Rope actions on a player-hosted server

As a player, I want every rope action to work on a server another player hosts, the host included, just as on a dedicated server, so that a small group can use ropes without renting a server.

## Acceptance criteria

1. Given a player-hosted server with CBA and the mod, when the host and a second player each stand at a rope, then every rope action is offered to both and works as on a dedicated server.
2. When the host and a second player ask for the same free rope at the same moment, exactly one of them gets on, and the other is told why.
3. A player who joins in progress sees every rope with its holder, as on a dedicated server.
