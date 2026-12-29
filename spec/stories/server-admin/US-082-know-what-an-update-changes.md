---
type: User Story
id: US-082
role: server-admin
title: Know what an update changes
kind: feature
requirements: [DOC-04]
description: "As a server admin, I want each update to say what it adds, what it takes away and what I must do, so that my server and missions keep working when Steam updates the mod."
generated: { by: "claude-code/backend", at: 2026-12-22T13:00:00+01:00 }
---

# US-082 Know what an update changes

As a server admin, I want each update to say what it adds, what it takes away and what I must do, so that my server and missions keep working when Steam updates the mod.

## Acceptance criteria

1. The Workshop update's note is the release's entry in `CHANGELOG.md`.
2. The note of release 0.1.0 says that it replaces Advanced Grappling: the old item classes are gone, the 40mm round returns in a later release, and Advanced Urban Rappelling is not required.
3. The note of the release that brings the four hooks names the classes of release 0.1.0 that others took the place of, and what a mission maker puts in their place.
4. The note says what the admin must do on updating, the release's `.bikey` for a server that checks signatures among it.
