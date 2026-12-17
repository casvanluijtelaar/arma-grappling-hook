---
type: User Story
id: US-035
role: server-admin
title: A switched-off item stays off
kind: malicious intent
requirements: [CFG-02, AUTH-08]
description: "As a server admin, I want an item I switched off to do nothing, however a player got it, so that my server's rules hold."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-035 A switched-off item stays off

As a server admin, I want an item I switched off to do nothing, however a player got it, so that my server's rules hold.

## Acceptance criteria

1. Given I switched an item off, when a player uses it from a saved loadout, a crate or a modified client, then it leaves no rope, a switched-off grapple gun moves nobody by its motor, and they see "This item is switched off on this server."
2. The player keeps the item; a hook they threw or fired lies where it fell and can be picked up.
3. Items I left on keep working, and a rope already up when I switch its item off stays until retrieved, and retrieving it gives nothing.
