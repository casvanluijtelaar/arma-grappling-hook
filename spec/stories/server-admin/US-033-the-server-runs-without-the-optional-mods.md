---
type: User Story
id: US-033
role: server-admin
title: The server runs without the optional mods
kind: system fail
requirements: [CMP-01, CMP-04, CMP-05, GEN-01]
description: "As a server admin, I want the mod to start on my dedicated server whatever optional mods it runs, so that my players can play."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-033 The server runs without the optional mods

As a server admin, I want the mod to start on my dedicated server whatever optional mods it runs, so that my players can play.

- Given a dedicated server without ACE, when it starts with the mod, then it starts and every item works.
- With or without ACE, RHS, CUP, 3CB, CBA or an animated throw mod, the mod loads without errors or missing files.
- The mod behaves the same in singleplayer, on a hosted server and on a dedicated server.
