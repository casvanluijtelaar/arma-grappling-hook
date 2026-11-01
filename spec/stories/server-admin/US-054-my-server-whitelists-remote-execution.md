---
type: User Story
id: US-054
role: server-admin
title: My server whitelists remote execution
kind: system fail
requirements: [MP-05, AUTH-07, DOC-01]
description: "As a server admin, I want the mod to work on my server that whitelists remote execution and filters it with BattlEye, so that I do not have to open my server to everything."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-054 My server whitelists remote execution

As a server admin, I want the mod to work on my server that whitelists remote execution and filters it with BattlEye, so that I do not have to open my server to everything.

## Acceptance criteria

1. Given a mission whitelists remote execution and imports the mod's entries as the documentation says, then every action works for every player.
2. The documentation names the BattlEye remote-execution exclusion the mod needs, and with it no player is kicked for a rope action.
3. Given a call is blocked anyway, then no player is dropped from a rope.
