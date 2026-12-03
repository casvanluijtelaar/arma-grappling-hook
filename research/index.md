---
okf_version: "0.2"
title: Research
description: "What is known about the domain: competing mods, player complaints, Arma 3 engine constraints and the rules that apply, one concept per topic."
---

# Research

* [Research plan](00-plan.md) - The topics the research covers, the questions each must answer, the source a claim must trace back to, and the file each topic is written to.
* [The predecessor, Advanced Grappling](01-advanced-grappling.md) - What Advanced Grappling (Workshop item 3123207499) offered, what its author said, every player report on it, why and when it was removed, which Steam rules could have applied, and how its climber swings on the rope, as a reference for ideas and never for code.
* [Competing and overlapping mods](02-competing-mods.md) - What each Arma 3 grappling, rappelling, fast-rope, zipline, ladder and climbing mod does, how it puts a player on a rope or an edge, how it behaves in multiplayer, its dependencies and license, and what our requirements should copy or avoid.
* [Player complaints about rope, rappelling and movement mods](03-player-complaints.md) - The failure modes players report for Arma 3 rope, rappelling, fast-roping, climbing and grappling mods, grouped by kind, with setup, frequency, named cause, confirmation and the requirement or story that covers each.
* [Engine: ropes and physics](04-engine-ropes.md) - What Arma 3's rope commands do, what a rope can hang from, how long it can be, what breaks it, how it reaches other machines and what it costs, and whether a physics rope suits a rope players climb.
* [Engine: the player on a rope](05-engine-player-on-rope.md) - How Arma 3 can hold and move a player on a rope, which vanilla animations fit, how weapons are put away and a sidearm used, how stamina, damage, unconsciousness and death are read, and how a fall after letting go deals damage.
* [Engine: multiplayer, locality and authority](06-engine-multiplayer.md) - How Arma 3 decides which machine runs what, how a client asks the server and is identified, how rope state reaches join-in-progress players, how disconnects and Zeus are detected, and how a server-authoritative design settles two players grabbing one rope.
* [Engine: edge detection](07-engine-edge-detection.md) - Which Arma 3 commands find surfaces and with which LODs and limits, how two public mods find ledges, a proposed definition of an edge and of room to climb over, how terrain and rocks differ from buildings, and how an editor or Zeus rope can snap to an edge or warn.
* [Engine: throwing, projectiles, sound and the hook in flight](08-engine-projectiles-and-sound.md) - How Arma 3 throws and fires a projectile, reports where it lands, lets a gun fire without ammunition, puts a missed hook on the ground, gives items weight and Arsenal presence, and plays sounds that players and AI hear.
* [Mod ecosystem: CBA and ACE3](09-cba-and-ace.md) - How the mod uses CBA settings, keybinds, events and magazine wells, and how it uses ACE3 interaction, unconsciousness, advanced throwing and advanced fatigue without failing on a server that has no ACE.
* [Mod ecosystem: throw mods, launchers and buildings](10-throw-mods-launchers-buildings.md) - Which grenade-throw mods the hook must work with and how they throw, which magazine wells the 40mm launchers of vanilla, RHS, CUP and 3CB accept, and what is publicly known about their buildings.
* [Real equipment](11-real-equipment.md) - What real grappling hooks, ropes, launched grapnels, pneumatic launchers and powered ascenders weigh, reach and sound like, and how fast a soldier climbs a rope, as the basis for milsim defaults.
* [Rules and licenses](12-rules-and-licenses.md) - What the GPL, Bohemia's EULAs and content rules and Steam's Workshop terms require of a new-built Arma 3 mod released under GPL-2.0 that requires CBA, uses ACE3 when present and compiles in their macros.
* [Proposed defaults and gaps in the spec](13-defaults-and-spec-gaps.md) - The defaults the research proposes for every tunable value, every hole it found in the client requirements and user stories with a recommendation, and the decisions the spec needs from the user.
* [Running Arma 3 tests without a person](14-test-automation.md) - What the machine that runs Arma 3 tests needs installed, how the game starts unattended in singleplayer and on a local dedicated server with clients and headless clients, how the research's engine tests were run and read, and what that means for the mod's checks, which run on Shakedown.
* [Engine tests](tests/) - one folder per engine or mod test that settles a claim marked unconfirmed, each with a README that gives the command it was run with and its result; kept as the research's record.
