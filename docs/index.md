---
okf_version: "0.2"
title: Documentation
description: "How the built mod realises the spec, and what each finished milestone built."
---

# Documentation

* [Building the mod](building.md) - How the mod is built with HEMTT, what the build holds, and where it lands.
* [The harness and the gates](harness.md) - How harness/run.ps1 runs test missions in singleplayer or on a local dedicated server with clients, headless clients and late joiners, several missions to one game start, what a mission can call and log, how each mission's result.txt reads, when a run ends early, and how harness/gates.ps1 runs gates G1 to G5. It holds until M15 replaces the harness with Shakedown.
* [The placed rope](placed-rope.md) - How a placed hook puts a rope up, how every machine draws it, how a player gets on, climbs, lets go and retrieves it, what the server checks, which state and events show it, and what is not built yet.
* [The thrown hook](thrown-hook.md) - How a thrown hook is found in flight on the thrower's machine, how its first contact reaches the server, how the server decides catch or miss with the edge finder, what a catch and a miss leave, which state, events and sounds show it, and what is not built yet.
* [Milestone reports](milestones/) - one Milestone Report per finished milestone/
