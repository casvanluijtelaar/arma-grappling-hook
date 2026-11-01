---
type: User Story
id: US-033
role: server-admin
title: The server runs without the optional mods
kind: system fail
requirements: [CMP-01, CMP-04, CMP-05, GEN-01, PLAT-06, PLAT-07]
description: "As a server admin, I want the mod to start on my dedicated server whatever optional mods it runs, so that my players can play."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-033 The server runs without the optional mods

As a server admin, I want the mod to start on my dedicated server whatever optional mods it runs, so that my players can play.

## Acceptance criteria

1. Given a dedicated server with CBA and without ACE, when it starts with the mod, then it loads the mission and every item works, and a client without ACE starts with no warning box.
2. With CBA alone, with CBA and ACE, with Animated Grenade Throwing, and with Enhanced Movement Rework, no machine logs an error or a missing file from the mod.
3. The mod runs on Arma 3 2.22 with CBA_A3 v3.19.0, and the game names CBA as missing when it is not loaded.
