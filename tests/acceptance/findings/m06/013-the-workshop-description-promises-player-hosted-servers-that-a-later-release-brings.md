---
type: Finding
title: "M06-013 The Workshop description promises player-hosted servers that a later release brings"
description: "The Workshop description and the README of release 0.1.0 say the mod works on player-hosted servers, which the plan gives to M16 and release 1.0.0 and which no test or check has run on, against US-081 criterion 2 and DOC-03."
id: M06-013
milestone: M06
raised_by: tester
for: backend
checks: []
stories: [US-081, US-063]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T10:25:00+01:00, note: "README.md and tools/media/page/description.md name singleplayer and Windows dedicated servers. README.md and the known limits of CHANGELOG.md say the release has not been checked on player-hosted servers or on Linux dedicated servers. The texts of the page, README.md, CHANGELOG.md and the addons were searched for other promises of a later release, and none was found." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T12:55:00+01:00 }
---

# M06-013 The Workshop description promises player-hosted servers that a later release brings

## The promise

US-081 criterion 2: "The description says what the release does and nothing a later release adds". DOC-03: it "leaves out what later releases add".

Which release brings the player-hosted server is ORD-07's (`plan/implementation-plan.md`): "The player-hosted server and the Linux dedicated server come together in M16, the last milestone of phase 3, so release 1.0.0 keeps GEN-01's promise while releases 0.1.0 and 0.2.0 run on a Windows dedicated server." ORD-05 has "no test or check" use a player-hosted setup before then, and `docs/multiplayer.md` says "The player-hosted server and the Linux dedicated server are M16's".

## What the mod does

At `5f45933`:

- `tools/media/page/description.md`, "Made for multiplayer": "Works in singleplayer, on player-hosted servers and on Windows dedicated servers."
- `README.md`, its third paragraph: "Runs on singleplayer, player-hosted and Windows dedicated servers."

The description leaves out the Linux dedicated server, the other half of M16, and names the player-hosted one. Whether the mod works on a player-hosted server is not known: no setup of `shakedown.toml` is one, so nothing has run there, and this finding does not say it fails.

## What it costs the player

A player who hosts a game for friends subscribes on a promise nobody has checked, and meets by themselves whatever M16 is there to find.

## The check

None: a document has no check, and Shakedown has no player-hosted session (SPK-04). The verify reads the two texts.

## The verify of 2026-12-27

At `4e2528e` the description, read as `hemtt publish --dry-run` prints it, says "Works in singleplayer and on Windows dedicated servers." `README.md` says the same, and it and the known limits of the change note name player-hosted servers and Linux dedicated servers as not checked. That is ORD-07's split of the releases. No other promise of a later release was found in the page, the note or the README. Closed.
