---
type: Research
title: "Engine test: what many ropes cost a server and its clients"
description: "Measures server and client frame rates on a dedicated server with 0, 10, 25, 50 and 100 ropes up, to set the default rope limit."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
---

# Engine test: what many ropes cost a server and its clients

The wiki gives no cost or limit for ropes. CFG-03 needs a default rope limit. This test measures server and client frame rate with 0, 10, 25, 50 and 100 hanging ropes, so `research/04-engine-ropes.md`[^eng04] can replace its provisional default with a measured one.

## Record

- Game version (logged), date, server and client hardware (CPU, RAM), server `-limitFPS` if set.
- Mods: none.
- Setup: **dedicated** server, one client standing near the ropes (about 20 m), optionally a second client 2 km away.

## Setup

1. In Eden, VR map, one or two playable riflemen, debug console enabled. Export to multiplayer with `rope-count.sqf` inside the mission folder.
2. Start the dedicated server, join with the client(s). Log in as admin.

## Steps

1. Run `[10] execVM "rope-count.sqf";` with **Server Exec**. Wait for `AGHT_PERF done` in the server RPT (about 80 s).
2. Repeat with 25, 50 and 100. Stop early if the server frame rate falls below 20.
3. During each run, type `#monitor 5` in chat to watch server FPS and bandwidth; note the bandwidth with and without ropes.
4. Collect the `AGHT_PERF` lines from the server and client RPTs next to this README as `result-<version>.txt`.

## Expected

- Unknown, the reason for the test. Each rope has up to 63 segment objects (wiki), so cost likely grows with rope count times segments.

## Result

(blank until run)

| Ropes | Segments | Server avg FPS | Server min FPS | Near client avg FPS | Far client avg FPS | Bandwidth (#monitor) |
|---|---|---|---|---|---|---|
| 0 | | | | | | |
| 10 | | | | | | |
| 25 | | | | | | |
| 50 | | | | | | |
| 100 | | | | | | |

Game version: · Mods: · Hardware: · Date:

[^eng04]: research/04-engine-ropes.md
