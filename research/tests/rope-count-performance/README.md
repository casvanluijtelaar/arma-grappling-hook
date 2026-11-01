---
type: Research
title: "Engine test: what many ropes cost a server and its clients"
description: "Measures server and client frame rates on a dedicated server with 0, 10, 25, 50 and 100 ropes up, to set the default rope limit."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: what many ropes cost a server and its clients

The wiki gives no cost or limit for ropes. CFG-03 needs a default rope limit. This test measures server and client frame rate with 0, 10, 25, 50 and 100 hanging ropes, so `research/04-engine-ropes.md`[^eng04] can replace its provisional default with a measured one.

## Record

- Game version (logged), date, server and client hardware (CPU, RAM), server `-limitFPS` if set.
- Mods: none.
- Setup: **dedicated** server, one client standing near the ropes (about 20 m), optionally a second client 2 km away.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] on a dedicated server with one game client. Its `initServer.sqf` waits for the player, runs `rope-count.sqf` with 10, 25, 50 and 100 ropes one after another, and ends the run. The ropes are 30 m long and hang from quad bikes 15 m up with simulation off, 20 m ahead of the player.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test rope-count-performance -Setup dedicated -Clients 1 -Mods @()
```

Each pass samples the server's and the client's frame rate once a second for 30 s before the ropes, with them, and after deleting them. The `AGHT_PERF` lines of both machines are in `result.txt` in the run folder under `%TEMP%`. Bandwidth from `#monitor` and a client 2 km away are not run.

## Expected

- Unknown, the reason for the test. Each rope has up to 63 segment objects (wiki), so cost likely grows with rope count times segments.

## Result

| Ropes | Segments | Server avg FPS | Server min FPS | Near client avg FPS | Far client avg FPS | Bandwidth (#monitor) |
|---|---|---|---|---|---|---|
| 0 | 0 | 47.6 | 46.0 | 119.7 | not run | not run |
| 10 | 600 | 47.7 | 47.5 | 119.9 | not run | not run |
| 25 | 1,500 | 47.7 | 47.5 | 119.9 | not run | not run |
| 50 | 3,000 | 47.6 | 47.3 | 119.9 | not run | not run |
| 100 | 6,000 | 47.7 | 47.5 | 120.0 | not run | not run |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Hardware: one cloud machine for server and client, AMD EPYC 9354 (8 logical processors), 16 GB, NVIDIA RTX 2000 Ada; server without `-limitFPS` · Date: 2026-10-31

Notes:

- Both frame rates sat at their caps the whole time: the server at its default limit of 50 (it reports about 47.6) and the client at about 120. Up to 100 still ropes the cost stays under those caps; a cost below them would not show, so the test does not give a limit by itself.
- The ropes hung still. Swinging ropes, ropes with players on them, and a client far away are not measured.
- The 0-rope row is the "before" sample of the 10-rope pass; each later "before" sample matched it.

[^eng04]: research/04-engine-ropes.md
[^r14]: research/14-test-automation.md
