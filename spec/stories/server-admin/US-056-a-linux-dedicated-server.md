---
type: User Story
id: US-056
role: server-admin
title: A Linux dedicated server
kind: system fail
requirements: [GEN-01, PLAT-02, PLAT-03, PLAT-04]
description: "As a server admin, I want the mod to start and run on my Linux dedicated server, so that my players get the same mod as on Windows."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-056 A Linux dedicated server

As a server admin, I want the mod to start and run on my Linux dedicated server, so that my players get the same mod as on Windows.

## Acceptance criteria

1. Given a Linux dedicated server with CBA and the mod, when it starts, then it loads the mission with no missing-file error.
2. Every process works there as on a Windows dedicated server.
3. AI the server spawns move and fight as they do without the mod.
