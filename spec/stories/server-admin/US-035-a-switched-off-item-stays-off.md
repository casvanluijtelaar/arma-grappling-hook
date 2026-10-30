---
type: User Story
id: US-035
role: server-admin
title: A switched-off item stays off
kind: malicious intent
requirements: [CFG-02]
description: "As a server admin, I want an item I switched off to do nothing, however a player got it, so that my server's rules hold."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-035 A switched-off item stays off

As a server admin, I want an item I switched off to do nothing, however a player got it, so that my server's rules hold.

- Given I switched an item off, when a player uses it from a saved loadout, a crate or a modified client, then it does nothing.
- Items I left on keep working.
