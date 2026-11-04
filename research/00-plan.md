---
type: Research
title: Research plan
description: "The topics the research covers, the questions each must answer, the source a claim must trace back to, and the file each topic is written to."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:45:00+01:00 }
sources:
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: stories, resource: "spec/stories/", read: 2026-10-30 }
  - { id: roles, resource: "spec/roles/", read: 2026-10-30 }
  - { id: user, resource: "human:casvanluijtelaar, answers to the plan's questions", read: 2026-10-30 }
  - { id: user-1104, resource: "human:casvanluijtelaar, 2026-11-04, relayed by the coordinator: the predecessor's code is a reference for ideas and is not reused", read: 2026-11-04 }
---

# Research plan

The research has one job: give the spec what it needs to fill the holes in the client requirements[^req] and the user stories[^stories]. Every question below names the requirement IDs it serves. A question that serves no requirement is out of the research.

## Rules for every research file

- Every file in `research/` is an OKF v0.2 concept of type `Research`, with `title`, a one-sentence `description`, `status` and `sources`. Each source is `{ id, resource, read }`: `resource` is the URL or repository path, `read` the date it was read. Each claim in the body carries a footnote whose label is the `id` of the source that backs it.
- A claim counts only when it traces back to the source its topic names under **Source of record**. A claim backed by anything weaker is marked `(unconfirmed)` with the source it does have, and goes into the file's **Open questions**.
- A claim that is a conclusion drawn from sources, not read in one, is marked `(inference)`.
- A source that may change (a wiki page, a Workshop page, a repository) is cited with the date read, and for a repository with the tag or commit read. A page that is gone is cited by its Wayback Machine snapshot URL, which carries the capture date.
- Players are named by their public handle only where the handle is needed to find the post again; otherwise by role ("a player", "the author").
- Each file ends with two sections: **What this means for the spec**, one line per requirement or story ID the file informs, and **Open questions**.
- `research/index.md` holds one line per file: `* [Title](file.md) - description`. A file and its index line are added together.

## Engine tests

Where the Bohemia wiki is silent, vague or contradicted by players, an engine claim is settled by a test. A test is a mission and a script kept in `research/tests/<topic>/`, with a `README.md` that gives the game version, the mods loaded, the setup (singleplayer, hosted, dedicated), the steps and the observed result. The result is cited as the source. Tests run on the Windows machine with Arma 3 and a dedicated server that the implementation loop drives[^user]. Until a test has run there, the claim it would settle stays `(unconfirmed)` and the test is listed under the file's **Open questions**.

## Topics

### 1. The predecessor: Advanced Grappling

**Output:** `research/01-advanced-grappling.md`

**Source of record:** the Workshop page for item 3123207499, live or as an archived snapshot, and the author's own words on it, its change notes, or its forum thread. Its repository, https://github.com/casvanluijtelaar/Advanced-Grappling, is a source for what the mod offered (items, settings, actions, dependencies, license), and its rope scripts for how its climber moved, as a reference for the behaviour the user wants and its ideas[^user-1104]. Its code is known to be unstructured and full of bugs[^user], so it is never a source for how anything should be built, and none of it is reused[^user-1104]. A comment counts as a player's report, quoted with its date. For the removal, the text of the Steam rule itself.

Questions:

1. What did the mod do? Items, how each one worked, keys and actions, settings, dependencies, optional addons, supported mods, the versions released and their dates. (ITM-01, all of THR, GL, CLB)
2. What did the author say about multiplayer, dedicated servers, ACE and licensing? (GEN-01, GEN-03, CMP-01)
3. Every complaint and bug report in its comments, change notes and discussion threads, each quoted, dated, and sorted by kind: multiplayer, dedicated server, compatibility, controls, physics, errors on start. Which did the author confirm or fix? (CTL-03, CMP-01, CMP-02, CMP-05, GUN-02)
4. What did players praise or ask for that the requirements do not cover yet?
5. When and why was the item removed? What does Steam say on the removed page? Did the author or players say why?
6. Which rules in the Steam Workshop content guidelines and the Steam Subscriber Agreement can get an item removed for a content guidelines violation? This is answered from the rules' text only; the actual cause of the removal is not pursued[^user]. (GEN-03, and what the mod must avoid to stay listed)
7. Are copies, re-uploads or forks around, and under what claimed license?

### 2. Competing and overlapping mods

**Output:** `research/02-competing-mods.md`, one section per mod.

**Source of record:** the mod's own repository, documentation or Workshop page. A license counts only when read in the license file or the license statement on the mod's page, never as recalled. Multiplayer behaviour counts from the author's documentation or confirmed issues; otherwise it is `(unconfirmed)` until an engine test confirms it.

Candidates to confirm and extend: ACE3 fast-roping, ACE3 tactical ladder, Advanced Rappelling, Advanced Urban Rappelling, Enhanced Movement and its reworks, other grappling hook, rope-climbing and climbing mods on the Workshop and Armaholic mirrors, the rope and rappelling features of the official CDLCs (for example S.O.G. Prairie Fire), and any vanilla helicopter rope system.

For each mod:

1. What does it do, and which of our requirements does it overlap?
2. How does it put the player on a rope or an edge: attach, animation, physics rope, or a simulated path? (CLB-01, ROPE-01)
3. How does it behave on a hosted and a dedicated server and for join in progress? Who owns the rope? (GEN-01, MP-01 to MP-04)
4. How does it detect an edge or a valid anchor? (ROPE-03, PLC-01, CLB-08)
5. Dependencies, required and optional, and how an optional dependency is loaded without breaking a server that lacks it. (CMP-01, CMP-05)
6. License, author, last update, and whether it is still maintained.
7. What does it do that our requirements should copy, and what should they avoid?

### 3. Player complaints about those mods

**Output:** `research/03-player-complaints.md`

**Source of record:** the post itself, linked and dated: a Workshop comment or discussion, a Bohemia forums post, a Reddit post or comment, a GitHub issue. A failure mode counts as confirmed when the author acknowledged it, a fix references it, or several independent players report it; one report alone is `(unconfirmed)`.

Questions:

1. Which failure modes do players report, grouped by kind: actions missing in multiplayer, desync between clients, broken join in progress, server crashes or failure to start, server performance with many ropes, players stuck or killed by physics, animations broken by other mods, errors on start, conflicts with ACE, CBA or throw mods? (CTL-03, MP-01 to MP-04, CFG-03, CMP-01 to CMP-05)
2. For each failure mode: which mods show it, how often, on which setup (singleplayer, hosted, dedicated), and the cause where the author named one.
3. Which complaints are about feel rather than faults: speed, realism, noise, controls, the climb over the top? (GEN-02, CLB-04, SIG-01, CTL-01)
4. Which requirements and stories already cover each failure mode, and which failure modes nothing covers yet?

### 4. Engine: ropes and physics

**Output:** `research/04-engine-ropes.md`

**Source of record:** the Bohemia Interactive Community wiki page for each command, event handler or config class, read on the date given. Community notes on a wiki page are `(unconfirmed)`. Otherwise a test in `research/tests/`.

Questions:

1. Which rope commands exist (`ropeCreate`, `ropeDestroy`, `ropeCut`, `ropeUnwind`, `ropeLength`, `ropeSegments`, `ropeEndPosition`, `ropeAttachTo`, `ropes`, and the rest), with their arguments, locality and effect? (ROPE-01, ROPE-02)
2. What can a rope be attached to? Can one end hang free, lie on the ground, or rest on terrain? What are the minimum and maximum length and segment count? (ROPE-01, CLB-07)
3. Does a rope collide with buildings and terrain, sag under gravity, and show taut? (ROPE-01, FB-01)
4. Do ropes break from damage, explosions or load, and how is that stopped? (ROPE-06)
5. Are ropes created on one machine seen on all others, and by players who join in progress? Who simulates a rope, and does it drift between clients? (ROPE-05, MP-01)
6. What does a rope cost the server and the clients, and is there a documented or measured limit on how many ropes a server handles? What should the default rope limit be? (CFG-03)
7. Does a physics rope suit a climbable rope at all, or do the competing mods draw a rope some other way (a static model, a chain of segments)? (ROPE-01, CLB-01)

### 5. Engine: the player on a rope

**Output:** `research/05-engine-player-on-rope.md`

**Source of record:** as topic 4: the wiki page for the command, animation config or event handler, or a test. Animation names count only when read in the game's config (config viewer or a config dump) or on the wiki.

Questions:

1. How is a player held on a rope or an edge: `attachTo`, `setVelocityTransformation`, a per-frame position, or something else? What does each do to collision, damage, fall damage and the camera? (CLB-01, CLB-02, CLB-06, CLB-07)
2. Which vanilla animations fit climbing, hanging and sliding on a rope (ladder states, fast-rope, swimming or other loops)? Which allow a one-handed sidearm? (CLB-01, CLB-03, CLB-09)
3. What does a custom animation need: model, skeleton, config, and what license applies to vanilla animation data? (CLB-03, GEN-03)
4. How is the primary weapon put away and brought back as on a sidearm switch? (CLB-09)
5. How does the climb over the top work: a scripted move, an animation, a check for room above the edge? (CLB-06, CLB-08)
6. Which commands read and set stamina and fatigue (`getFatigue`, `setFatigue`, `getStamina`, `setStamina`, load and mass), and how does ACE's advanced fatigue change them? How is "drains as sprinting" and "recovers as standing still" expressed in numbers? (CLB-04, GUN-07)
7. How does the mod know a player is hit, unconscious or dead, in vanilla and with ACE? (CLB-05)
8. How is a fall from height made to deal normal fall damage after letting go? (CLB-02)

### 6. Engine: multiplayer, locality and authority

**Output:** `research/06-engine-multiplayer.md`

**Source of record:** the wiki pages on locality, multiplayer scripting, `remoteExec` and `CfgRemoteExec`, join in progress, and each command's locality flags; otherwise a test on a dedicated server.

Questions:

1. Which machine should own a rope, the player on it and each action, so that the server decides (MP-04)? How is a client request checked server-side, including who sent it (`remoteExecutedOwner`)? (MP-04, US-034, US-045)
2. How are actions (`addAction`, ACE interactions) made present on every client, including after join in progress and respawn? Why did Advanced Grappling's climb action not appear in multiplayer? (CTL-03, US-046)
3. How do players who join in progress get the ropes and who is on them: the JIP queue, `publicVariable`, `setVariable` with the public flag, or a server sync on connect? (MP-01, US-030)
4. How does the server detect a disconnect and free the rope (`HandleDisconnect`, `PlayerDisconnected`)? What happens to objects a disconnected player owned? (MP-02, MP-03)
5. How does the server settle two players grabbing one rope at the same moment? (ROPE-04, US-036)
6. How does the server tell that a request comes from a Zeus (curator) and not from a player? (MSN-02, US-045)
7. How do the singleplayer, hosted and dedicated cases differ (`isServer`, `hasInterface`, `isDedicated`), and what breaks when a mod forgets one? (GEN-01)

### 7. Engine: edge detection

**Output:** `research/07-engine-edge-detection.md`

**Source of record:** the wiki pages for the intersection commands and LOD names; how other mods do it, read in their source; otherwise a test.

Questions:

1. Which commands find surfaces (`lineIntersectsSurfaces`, `lineIntersectsObjs`, `intersect`, `terrainIntersectASL`, `getTerrainHeightASL`, and the rest), with which LODs, cost and limits? (ROPE-03)
2. How is an edge told apart from a flat wall, a slope, a vehicle, a tree or open ground? Which object types and simulation classes are excluded? (ROPE-03, US-025)
3. How do terrain and rock edges (cliffs, rock objects) differ from building edges? (ROPE-03)
4. How is "room above the edge to climb over" measured? (CLB-08)
5. How do competing mods (Enhanced Movement, rappelling mods) find edges and anchor points? (ROPE-03, PLC-01)
6. Does the detection hold on RHS, CUP and 3CB buildings and terrains, whose geometry LODs may differ from vanilla? (CMP-03)
7. How does an editor or Zeus placement snap to an edge and warn when there is none? (MSN-01, MSN-02, US-039)

### 8. Engine: throwing, projectiles, sound and the hook in flight

**Output:** `research/08-engine-projectiles-and-sound.md`

**Source of record:** the wiki pages for `CfgAmmo`, `CfgMagazines`, `CfgWeapons`, `CfgMagazineWells`, the `Fired`, `FiredMan`, projectile `HitPart`, `Deflected`, `Deleted` and `Explode` event handlers, and the sound commands; otherwise a test.

Questions:

1. How is a thrown item made that throws like a grenade, but catches on an edge instead of exploding? How is its landing point and surface found? (THR-01, THR-02)
2. How is a grapple gun made that fires a hook but uses no ammunition and cannot fire while its hook is out? (ITM-04, GUN-01, GUN-04, US-028)
3. How does a missed hook become an item on the ground that any player picks up as the item it came from? (THR-03, GL-02)
4. How is the range check for a hook against its rope length and the grapple gun's maximum range done? (ROPE-02, GUN-06)
5. Which sound commands are heard by other players and by AI (`say3D`, `playSound3D`, `CfgSounds`, `audibleFire`), and what values make a sound quieter than a suppressed weapon? (SIG-01, FB-02)
6. How does an item get an inventory weight (`mass`) and show in the Arsenal and crates? (ITM-03)

### 9. Mod ecosystem: CBA and ACE3

**Output:** `research/09-cba-and-ace.md`

**Source of record:** the CBA_A3 and ACE3 repositories and documentation at the latest release tag, read on the date given. A function counts when read in its source or its documented API.

Questions:

1. CBA settings: how a server forces values on every client, the setting types, and how they show to the admin. (CFG-01, CFG-02, CFG-03, US-042)
2. CBA keybinds: how a rebindable key is added, its defaults, and how a key held down (climb up, climb down) is handled. (CTL-01, US-014)
3. ACE interaction: how actions are added to objects and to the player, on every client and after join in progress. (CTL-02, CTL-03)
4. ACE unconscious state: which variable or event tells a player is unconscious. (CLB-05, US-021)
5. ACE advanced throwing: can a custom throwable be thrown with it, and what config it needs. (CMP-01, US-044)
6. ACE advanced fatigue: what it changes in stamina. (CLB-04)
7. How a mod uses ACE when present without failing to start when absent: `skipWhenMissingDependencies`, `requiredAddons`, optional addon PBOs, `isClass` checks. Why did Advanced Grappling's ACE addon stop a server without ACE? (CMP-01, CMP-05, US-033)
8. CBA is a hard dependency[^user]. Which CBA version is current, and what does requiring it cost a server and a mission?

### 10. Mod ecosystem: throw mods, launchers and buildings

**Output:** `research/10-throw-mods-launchers-buildings.md`

**Source of record:** each mod's repository or documentation where public. For RHS, CUP and 3CB configs that are not public as source, the config as read in game (config viewer or a config dump) recorded as a test, with the mod version.

**Targets:** the latest release of RHS, CUP and 3CB, each version looked up and recorded. The animated throw mods to test against are chosen by this topic: the most used ones that change the grenade throw, each named with its version[^user].

Questions:

1. Which mods change the grenade throw animation, how do they hook the throw, and what does a custom throwable need to work with them? (CMP-02, US-044)
2. Which magazine wells and magazine classes do the 40mm launchers of vanilla, RHS, CUP and 3CB accept, underbarrel and standalone? Is there one CBA magazine well that covers them? (GL-01, CMP-03, US-002)
3. How are RHS, CUP and 3CB buildings and terrain objects built: geometry LODs, roadway LODs, class hierarchy, anything that changes edge detection? (CMP-03)

### 11. Real equipment

**Output:** `research/11-real-equipment.md`

**Source of record:** manufacturer specification sheets, military field manuals and training circulars (for example on military mountaineering and on fast-rope and rappel), and procurement or test documents. A magazine or forum article is `(unconfirmed)`.

Questions:

1. Hand-thrown grappling hooks: weight, how far and how high a person throws one, rope type and diameter used with them. (THR-01, ITM-02)
2. Rope: weight per metre of the types a unit carries, the lengths issued, and what a short and a long rope would be. (ITM-02, ROPE-02)
3. 40mm and rifle-launched grapple rounds and pneumatic grapple launchers: what exists or existed, range, height, line length, weight. (GL-01, GUN-06)
4. Powered rope ascenders: speed, load, battery life, weight. (GUN-02, GUN-07)
5. Climbing a rope by hand: speed up and down, the effect of load, fatigue. (CLB-01, CLB-04)
6. How loud a grapple launch and a hook landing are. (SIG-01)

### 12. Rules and licenses

**Output:** `research/12-rules-and-licenses.md`

**Source of record:** the text of each license or term itself, at the publisher's URL, read on the date given. A summary, FAQ or forum answer does not count.

Questions:

1. The mod is released under the GPL, the license of CBA and ACE3[^user]. Which GPL version fits CBA's and ACE3's licenses? What does the GPL require of a release on the Steam Workshop: source, license text, notices, attribution of CBA and ACE3 macros compiled into the mod? Which other licenses (MIT, CC, APL) can be combined with it? (GEN-03)
2. Bohemia's terms for Arma 3 mods: the EULA, the Arma 3 Tools EULA, and Bohemia's rules on monetisation and on using game data in mods. Does the Tools EULA's non-commercial term sit with the GPL's freedom to sell, and how do CBA and ACE3 handle it? (GEN-03)
3. Steam Workshop: the content guidelines, the Steam Subscriber Agreement terms that apply to Workshop items, and the reasons Steam names for removal. (ties to topic 1, question 6)
4. Everything in the mod is built new; no code, model, animation, sound or texture is reused from another mod[^user]. The mod uses CBA and ACE3 macros where it needs them[^user]. What obligations come from including their headers and calling their APIs? Which licenses bind the reference material the research reads (wiki examples, other mods' source), so that reading it does not turn into copying it? (GEN-03)

### 13. Proposed defaults and gaps in the spec

**Output:** `research/13-defaults-and-spec-gaps.md`

**Source of record:** the other research files. Every value and every gap cites the file and footnote it comes from. This file draws conclusions, so each line says which are `(inference)`.

Questions:

1. Proposed defaults, with their reasoning: throw range, short and long rope lengths per item, item weights, grapple gun maximum range, climb up and down speed, slide speed, motor speed, rope limit per server. (CFG-01, CFG-03, ITM-02, GEN-02)
2. Every hole in the requirements and stories that the research found, each with the requirement or story ID, the readings the research supports, and a recommendation. Holes already seen while planning, to be confirmed or closed:
   - CMP-04 says the mod "works alongside CBA"; the user has decided CBA is required[^user], and the spec must say so.
   - "arma-grappling-hook" is a working name; the release name is decided later[^user]. The spec must not depend on the name.
   - ITM-02 lists the placed hook among items that leave a rope, but US-015 and the grapple gun's motor give no length for the placed hook's rope or the gun's line.
   - GL-01 says "standard 40mm rounds" without naming the magazine wells.
   - CMP-02 names no animated throw mod to test against.
   - ROPE-03 does not define an edge: minimum depth, angle, or height.
   - CLB-08 does not define "room to climb over".
   - SIG-01 does not say how far "nearby" is, or how AI react.
   - CFG-02 does not say what happens to a rope already up when its item is switched off.
   - CFG-03 does not say whether editor and Zeus ropes count towards the limit.
   - MSN-02 does not say whether Zeus-placed ropes can be retrieved by players, or what item they give.
   - RET-01 does not say what a player gets back when retrieving an editor or Zeus rope.
   - GUN-02 does not say what happens when the grapple gun's player is knocked out on the line, or whether the motor works with ACE fatigue.

### 14. Running tests without a person

**Output:** `research/14-test-automation.md`

**Source of record:** the Bohemia wiki for startup parameters, server config, `description.ext` and the commands a harness relies on; HEMTT's documentation and release page; the test machine itself, inspected. A claim about installing or downloading backed only by a hosting guide is `(unconfirmed)`.

Questions:

1. What must the Windows test machine have installed, from where, and for which tests? (GEN-01, CMP-01, CMP-02, CMP-05)
2. How does a script start Arma 3 in singleplayer and on a local dedicated server with game clients and headless clients, past the lobby, with no person at the keyboard, and stop it again? (GEN-01)
3. How does a script run a test in a running game and read its result? Which parts of a test stay with the user as in-game checks?
4. What must each engine test in `research/tests/` change to run unattended?

## Order of work

Topics 1, 2, 11 and 12 need only reading and start first. Topics 3 and 9 follow from the list of mods in topic 2. Topics 4 to 8 and 10 need the wiki and, where it is silent, engine tests. Topic 13 is written last.

## How the research runs

Topics run as parallel agents where they do not depend on each other[^user]: 1, 2, 3, 4 with 5, 6 with 7, 8, 9 with 10, 11 and 12. Topic 13 is written last, from the others. Agents read the web with web search, web fetch and `curl` first. The Firecrawl scraper is a last resort for a page those cannot read, because its credits are very limited[^user].

## Decisions from the user

- CBA is required[^user].
- Engine tests run on a Windows machine the implementation loop drives; the planning runs on macOS[^user].
- The Advanced Grappling repository shows what the mod offered, never how to build it[^user].
- Everything is built new. CBA and ACE3 macros are used where needed[^user].
- The mod is released under the GPL[^user].
- "arma-grappling-hook" is a working name. The release name, or replacing Advanced Grappling on the Workshop, is decided later[^user].
- Why Steam removed Advanced Grappling is not pursued further[^user].
- The mod's own files are GPL-2.0-or-later[^user].
- The 40mm grapple round fits single-shot 40x46mm launchers only; the M32 and the GP-25 family are out[^user].
- Climbing that drains ACE's fatigue reserve is a later ACE compatibility feature, not part of the first version[^user].
- On a rope, a player can use their primary weapon or their sidearm, as Advanced Grappling allowed; the sidearm-only requirement goes[^user].
- Animated Grenade Throwing support may need a server admin to fill in its setting[^user].
- Dedicated servers are a supported target; Enhanced Movement Rework is a compatibility target where it can be met[^user].
- The edge and room numbers are defaults a server admin can override[^user].
- RHS, CUP and 3CB are researched at their latest releases, and the research chooses the throw mods[^user].

[^req]: spec/client-requirements.md
[^stories]: spec/stories/
[^user-1104]: The user's words of 2026-11-04, relayed by the coordinator: the old repository's code is not reused, and serves as a reference for ideas.
[^user]: The user's answers to this plan's questions, 2026-10-30.
