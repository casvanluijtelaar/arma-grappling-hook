---
okf_version: "0.2"
title: Documentation
description: "How the built mod realises the spec, and what each finished milestone built."
---

# Documentation

* [Building the mod](building.md) - How the mod is built with HEMTT, what the build holds, and where it lands.
* [Testing with Shakedown](testing.md) - How the one Shakedown project is set up, its mods, pins, setups and reload, how a turn starts, keeps and stops a session, how the tests and the gates run, and the agent tools.
* [The placed rope](placed-rope.md) - How a hook is placed and puts a rope up, how every machine draws it, how a player gets on, climbs, lets go and retrieves it, what the server checks, which state and events show it, and what is not built yet.
* [Climbing a rope](climbing.md) - Which part of a rope a player gets on and how they go from one part to the next, how they hang and swing on it, climbs, slides, walks the wall, pushes off, tires, steps off onto a top beside the rope and climbs over, steps off onto ground under their feet, stops under what the rope runs through, which keys and scroll-menu actions do it, and which state, functions and events show it.
* [The rope in multiplayer](multiplayer.md) - How the server holds authority over a shared rope, how two requests at once give one holder, how a player who joins late, leaves, crashes or respawns finds the ropes, how actions survive a mission's scripts, what goes over the network for a climber, what a watcher sees, and what a broken rope leaves.
* [The thrown hook](thrown-hook.md) - How a thrown or fired hook is found in flight on the thrower's machine, how it is drawn with the game's rope behind it, how its first contact reaches the server, how the server decides whether it leaves a rope and looks for an edge, what each landing leaves, which state, events and sounds show it, and what is not built yet.
* [The grapple gun](grapple-gun.md) - How the grapple gun is loaded with its own round and fires it as a throw from the gun, how its motor climbs any rope in a pose of its own, how loud it is, and which state, functions and events show it.
* [The 40mm grapple round](grapple-round.md) - How the 40mm grapple round is loaded and fired from a grenade launcher, how the mod finds and decides its hook, how far it flies, and how the launchers' sights stand to where it lands.
* [The animation states](animations.md) - Which animation states of the mod's own a climber on a rope is in, what each plays, how the game's moves are kept out of them and the climber's weapon keys let in, how the climber's machine picks one each frame and paces the climb, and how the animations are made from their Blender source and rebuilt.
* [The models and pictures](assets.md) - Which models, textures and inventory pictures the hooks, the grapple gun and the drawn rope have, their parts, surfaces and LODs, how tools/make_models.py makes them in Blender, and how to rebuild them and look at them while working on them.
* [Releasing the mod](releasing.md) - How a release's Workshop page, pictures, video and change note are made, how a release is checked, tagged and published to the Workshop item, and which steps are the user's.
* [Milestone reports](milestones/) - one Milestone Report per milestone that has been built: what it built, what it waits on, and its spike results.
