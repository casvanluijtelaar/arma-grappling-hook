---
type: Research
title: Competing and overlapping mods
description: "What each Arma 3 grappling, rappelling, fast-rope, zipline, ladder and climbing mod does, how it puts a player on a rope or an edge, how it behaves in multiplayer, its dependencies and license, and what our requirements should copy or avoid."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: ws-search, resource: "https://steamcommunity.com/workshop/browse/?appid=107410 (text searches: grappling, grapple, grappling hook, rappel, rappelling, fast rope, fastrope, climb, climbing, ledge, parkour, vault, rope, zipline)", read: 2026-10-30 }
  - { id: ace-repo, resource: "https://github.com/acemod/ACE3 at tag v3.21.2 (commit 2ba82d43019deaaabdb86901498c1c3d7467536f)", read: 2026-10-30 }
  - { id: ace-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=463939057", read: 2026-10-30 }
  - { id: ace-rel, resource: "https://api.github.com/repos/acemod/ACE3/releases/latest", read: 2026-10-30 }
  - { id: ar-repo, resource: "https://github.com/sethduda/AdvancedRappelling at commit 414c0b23460b0e701e5e721748c50e555ebd5f50 (master)", read: 2026-10-30 }
  - { id: ar-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=713709341", read: 2026-10-30 }
  - { id: ar-issues, resource: "https://github.com/sethduda/AdvancedRappelling/issues (issues #4, #7, #11, #12, #14, pull request #16)", read: 2026-10-30 }
  - { id: arrw-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2073987581", read: 2026-10-30 }
  - { id: aur-repo, resource: "https://github.com/sethduda/AdvancedUrbanRappelling at commit b58e701ed90bacf9289a71bd8be4e769faf3c2f1 (master)", read: 2026-10-30 }
  - { id: aur-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=730310357", read: 2026-10-30 }
  - { id: aur-issues, resource: "https://github.com/sethduda/AdvancedUrbanRappelling/issues (issues #9, #11, #15, #16, #18, #21)", read: 2026-10-30 }
  - { id: aurace-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=1962620806", read: 2026-10-30 }
  - { id: aur420-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=3755886563", read: 2026-10-30 }
  - { id: aurg-repo, resource: "https://github.com/sethduda/AdvancedUrbanRappelling branch Grappling at commit 744819acc133512948d49996c6289efcea602594", read: 2026-10-30 }
  - { id: aurg-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2439516586", read: 2026-10-30 }
  - { id: tirp-repo, resource: "https://github.com/Tirpitz93/AdvancedUrbanRappelling at commit e496ca535dd7d2357cf78f030147b517a87bb831 (master)", read: 2026-10-30 }
  - { id: tirp-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2378849207", read: 2026-10-30 }
  - { id: texan-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=3524253784", read: 2026-10-30 }
  - { id: em-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=333310405", read: 2026-10-30 }
  - { id: emr-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2034363662", read: 2026-10-30 }
  - { id: emr-repo, resource: "https://github.com/SceptreOfficial/Enhanced-Movement-Rework at commit 37322a5ba7174af30d5c5b45c6d56840c146ce3e (master; latest release tag v1.0.1)", read: 2026-10-30 }
  - { id: avs-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2794721649", read: 2026-10-30 }
  - { id: az-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=1569116504", read: 2026-10-30 }
  - { id: fox-forum, resource: "https://forums.bohemia.net/forums/topic/220521-fox-advanced-zipline/", read: 2026-10-30 }
  - { id: fox-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=1576381952", read: 2026-10-30 }
  - { id: zgun-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2109344540", read: 2026-10-30 }
  - { id: ghm-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=1974775062", read: 2026-10-30 }
  - { id: scion-cl, resource: "https://steamcommunity.com/sharedfiles/filedetails/changelog/2478080991?p=4", read: 2026-10-30 }
  - { id: scion-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2478080991", read: 2026-10-30 }
  - { id: ag-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499", read: 2026-10-30 }
  - { id: whr-ws, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2525031343", read: 2026-10-30 }
  - { id: sog-wiki, resource: "https://community.bistudio.com/wiki/S.O.G._Prairie_Fire (read through Firecrawl; Cloudflare blocks curl and WebFetch)", read: 2026-10-30 }
---

# Competing and overlapping mods

No public Arma 3 mod does what the requirements ask as a whole: a hook that catches on an edge and leaves a shared, persistent, climbable rope that the server arbitrates[^req]. The nearest ones split into four families: rappelling down from an edge (Advanced Urban Rappelling and its forks), fast-roping and rappelling from helicopters (ACE3 fast-roping, Advanced Rappelling), 40mm zipline rounds (Advanced Zipline), and ledge climbing and vaulting (Enhanced Movement, Enhanced Movement Rework, ACE3 climb, Advanced Vault System). The only grappling hooks found are an unreleased branch of Advanced Urban Rappelling, re-uploads, and scripts bundled in other mods (inference, from the sections below).

## Summary

| Mod | Overlaps | Player on rope or edge | Edge or anchor detection | MP model | Required dependencies | License | Last update | Maintained |
|---|---|---|---|---|---|---|---|---|
| ACE3 fast-roping | ROPE-01, CLB-01, ITM-02 | `attachTo` a helper object hung on a physics rope | none: fixed rope origins in vehicle config | server creates ropes and runs the descent, client attaches | CBA, ACE3 | GPLv2 | v3.21.2, 2026-08-18 | yes |
| ACE3 tactical ladder | CLB-01, PLC-01 | engine ladder on a placed object | none: placed in front of the player | engine ladder actions | CBA, ACE3 | GPLv2 | v3.21.2, 2026-08-18 | yes |
| ACE3 climb | CLB-06, CLB-08 | scripted climb animation | six ray casts in front of the player | local | CBA, ACE3 | GPLv2 | v3.21.2, 2026-08-18 | yes |
| Advanced Rappelling | ROPE-01, CLB-01, ROPE-04 | per-frame `setPosWorld` along two physics ropes | none: helicopter rappel points | server assigns the anchor, owning client simulates | none | MIT | 2016-08-24 | no |
| Advanced Urban Rappelling | PLC-01, PLC-02, CLB-01, CLB-03, CLB-06 | per-frame `setPosWorld` along two physics ropes | ring of 40 downward rays around the player | client simulates, rope is private and deleted after use | none | MIT | 2016-07-24 | no |
| AUR Grappling branch | ITM-01, THR-01, ROPE-03 | as Advanced Urban Rappelling, climbing up | camera ray, then down-ray, then edge ring | client | none | MIT | 2016-07-25 (unreleased) | no |
| Tirpitz' AUR fork | ITM-02, GUN-02, PLC-02, ROPE-04 | as Advanced Urban Rappelling, with a rope left in place | as Advanced Urban Rappelling | client, public variables | CBA; ACE per Workshop | MIT (inherited) | 2021-09-01 | no |
| Texan's Advanced Climbing and Rappelling | PLC-01, CLB-06 | branch of Advanced Urban Rappelling | "reworked climb up detection" | (unconfirmed) | none listed | not stated | 2026-10-03 | yes |
| Enhanced Movement | CLB-06 | animations | (no public source) | (unconfirmed) | none | custom: no modification without permission | 2018-05-10 | no |
| Enhanced Movement Rework | CLB-04, CLB-06, CLB-08, CTL-01 | animations plus `setPosASL` | vertical ray scan, ceiling and room checks | local, CBA events for assist and animation speed | CBA, Enhanced Movement | GPLv2 | 2024-01-31 (Workshop), 2025-01-03 (repo) | slow |
| Advanced Vault System: Remastered | CLB-06 | animations | (no public source) | (unconfirmed) | CBA | not stated | 2025-01-23 | yes |
| Advanced Zipline | GL-01, GL-02, RET-01 | slide on a tightened rope | where the 40mm harpoon hits | (unconfirmed) | CBA | CC BY-NC-ND 3.0 | 2018-11-29 | no |
| FOX Advanced Zipline | GL-01, CMP-03 | zipline | (unconfirmed) | "should be MP compatible" | CBA | none stated | 2019-03-05 | no; Workshop item gone |
| Grappling Hook/Zipline Gun | GUN-01 | Advanced Zipline on a pistol model | as Advanced Zipline | (unconfirmed) | Advanced Zipline, IFA3 assets | not stated | 2020-06-20 | no |
| Grappling Hook Mod (Levrik, re-upload) | ITM-01 | (unconfirmed) | (unconfirmed) | (unconfirmed) | none listed | not stated | 2020-01-20 | no |
| Diwako's grappling hook script (in Scion Conflict) | ITM-01 | (unconfirmed) | (unconfirmed) | (unconfirmed) | Scion Conflict | not stated | 2022 | Workshop item gone |
| Advanced Grappling (predecessor) | all | uses Advanced Urban Rappelling | see topic 1 | see topic 1 | CBA, Advanced Urban Rappelling | see topic 1 | 2026-02-22 | see topic 1 |
| Vanilla and S.O.G. Prairie Fire | ROPE-01 | (unconfirmed) | — | — | — | Bohemia / CDLC terms | — | — |

Sources for each row are footnoted in its section.

## ACE3 fast-roping

**What it does.** ACE3 fast-roping lets players in the back of a helicopter deploy ropes and slide down them[^ace-repo]. A helicopter is made capable by config: `ace_fastroping_enabled`, a list of rope origins, and optionally a FRIES model attached to the helicopter[^ace-repo]. Rope items of fixed lengths (`ACE_rope3` to `ACE_rope36`, 3.2 m to 36.6 m) live in `ace_logistics_rope`, and a CBA setting `requireRopeItems` makes deploying consume one[^ace-repo]. Each rope item's inventory mass grows with its length: 6 for 3.2 m, 36 for 12.2 m, 108 for 36.6 m[^ace-repo]. It overlaps ROPE-01 (a rope that hangs and is used), CLB-01 (going down a rope) and ITM-02 (rope items by length)[^req].

**Player on the rope.** Each deployed rope is two physics ropes joined at an invisible helper object: `ropeCreate` from the helper to a hook attached to the helicopter, and a second free-hanging rope below the helper (`addons/fastroping/functions/fnc_deployRopes.sqf`)[^ace-repo]. The client moves the unit out of the vehicle, attaches it to the helper with `attachTo [_dummy, [0, 0, -1.45]]`, and plays the `ACE_FastRoping` animation (`fnc_fastRopeLocalPFH.sqf`)[^ace-repo]. The server lowers the helper by unwinding the top rope with `ropeUnwind` and setting the helper's velocity to −6 m/s each frame "to reduce twitching" (`fnc_fastRopeServerPFH.sqf`)[^ace-repo]. The descent ends when the unit is below 0.2 m, the rope is fully unwound, the helicopter moves faster than 5 m/s, or the unit is not awake; the server then detaches the unit and rebuilds the ropes[^ace-repo]. After landing, the client puts the weapon away and selects it again after two seconds unless the player chose another weapon[^ace-repo].

**Edge or anchor detection.** None. Rope origins come from the vehicle's config, as coordinates or memory points[^ace-repo].

**Multiplayer.** The deploy action is an ACE interaction whose statement raises a CBA server event, so the server creates the ropes (`CfgVehicles.hpp`, `XEH_postInit.sqf`)[^ace-repo]. The client picks a free rope, marks it occupied in a vehicle variable broadcast with `setVariable [..., true]`, and raises a server event to start the server-side descent handler[^ace-repo]. Rope state (occupied, broken) is kept in that public vehicle variable, which reaches clients that join in progress (inference, from the public `setVariable`). The occupied flag is set by the client, not checked by the server, so two clients can pick the same rope in the same frame (inference, from `fnc_fastRope.sqf`).

**Rope break.** Both rope parts carry a `RopeBreak` event handler; a broken top rope detaches the unit and marks the rope broken, and a break at the bottom is left as an open `TODO` in the code (`fnc_onRopeBreak.sqf`)[^ace-repo]. A separate action cuts the ropes on purpose (`fnc_cutRopes.sqf`)[^ace-repo].

**Dependencies.** `requiredAddons` is `ace_interaction` and `ace_logistics_rope`; ACE3 itself requires CBA_A3[^ace-repo][^ace-ws].

**License, author, status.** GPLv2 or later, read in `LICENSE` at the tag[^ace-repo]. Fast-roping functions are authored by BaerMitUmlaut[^ace-repo]. The latest release is v3.21.2 of 2026-08-18, and the Workshop item was updated on 18 Aug (2026)[^ace-rel][^ace-ws]. Maintained.

**Copy.** A server event for every action that creates or changes a rope. Rope lengths as fixed item classes with mass growing with length (ITM-02). A `RopeBreak` handler on every rope. Put the weapon away on leaving the rope and re-select it unless the player chose another (CLB-09 asks for the reverse order too: away on the rope, back on leaving). **Avoid.** Letting the client claim a rope; ROPE-04 and MP-04 need the server to decide who is on it. Leaving a rope break with no defined outcome.

## ACE3 tactical ladder

**What it does.** A backpack item deploys a ladder in front of the player, who extends it step by step with the mouse and confirms; any player can then climb it and pick it up again (`addons/tacticalladder/`)[^ace-repo]. It overlaps CLB-01 (climbing up a wall) and PLC-01 (placing a climbing aid at an edge)[^req].

**Player on the edge.** The ladder object is a `House` with `ladders[] = {{"start","end"}}`, so climbing uses the engine's own ladder actions and animations (`CfgVehicles.hpp`)[^ace-repo].

**Detection.** The ladder is spawned at a fixed offset in front of the player at `CBA_fnc_realHeight`, held attached to the player while extending, and refused on confirm if a `lineIntersects` from the ladder's base to its `check2` memory point hits something (`fnc_deployTL.sqf`, `fnc_positionTL.sqf`, `fnc_confirmTLdeploy.sqf`)[^ace-repo]. It does not look for an edge.

**Multiplayer.** The ladder is a global object made with `createVehicle`[^ace-repo]. The pick-up action is only offered when no unit within 4 m is in an animation state flagged `ACE_isLadder` (`fnc_isLadderEmpty.sqf`), a check made on the client that shows the action[^ace-repo].

**License, author, status.** As ACE3: GPLv2, v3.21.2, maintained[^ace-repo][^ace-rel].

**Copy.** Retrieving is refused while someone is on it (RET-02). An object the engine can climb needs no climbing script. **Avoid.** A client-side "is anyone on it" test as the only guard; RET-02 and US-026 need it on the server.

## ACE3 climb

**What it does.** ACE3 lets a player climb over low walls (`addons/movement/functions/fnc_canClimb.sqf`, `fnc_climb.sqf`)[^ace-repo]. It overlaps CLB-06 and CLB-08, the climb over the top[^req].

**Detection.** One ray at 0.9 m above the feet must hit within 1.3 m ahead, and five rays at 1.5 m to 2.0 m, spread sideways, must hit nothing; all use `lineIntersects`[^ace-repo].

**Copy.** Room above the edge measured as several short rays spread across the body's width (CLB-08).

## Advanced Rappelling

**What it does.** Up to six players or AI rappel from any helicopter, descending with the move-backward key; the author lists wind and rotor wash in the rope physics, and rappelling onto roofs and through trees[^ar-ws]. Mission makers set the supported vehicle classes, whether shooting is allowed, and the number of rappel points through global variables[^ar-ws]. It overlaps ROPE-01, CLB-01 and ROPE-04[^req].

**Player on the rope.** The client creates a hidden anchor (`Land_Can_V2_F`) attached to the helicopter and a hidden "rappel device" (`B_static_AA_F`), joins them with a top rope and hangs a bottom rope from the device (`fn_advancedRappellingInit.sqf`, `AR_Client_Rappel_From_Heli`)[^ar-repo]. Each frame the script integrates gravity and wind itself, moves the device and sets the player's position with `setPosWorld`; descending unwinds the top rope and winds in the bottom rope[^ar-repo]. The ropes are only drawn; the player's motion is scripted (inference).

**Multiplayer.** The server picks a free rappel point and records the rappelling player in a server-only helicopter variable, then remote-executes the rappel on the player's machine; a waiting loop frees the point when the player stops rappelling or dies (`AR_Rappel_From_Heli`)[^ar-repo]. The mod is installed on the server only: the server defines the code, `publicVariable`s it and sends it to every client and to join-in-progress with `remoteExecCall [..., -2, true]`[^ar-repo][^ar-ws]. Other clients see the custom animation through a remote call that also runs `enableSimulation false` on the remote copy of the player[^ar-repo]. The author's FAQ tells admins to add BattlEye exceptions for `AR_` variables and `CfgRemoteExec` entries when actions appear but do nothing[^ar-ws].

**Reported problems.** On Linux dedicated servers, AI stops moving and gets stuck in a rappelling pose with this mod loaded; several independent players report it from 2017 to 2025, and two trace it to the mod's animation config (issues #4, #7)[^ar-issues]. A 2025 pull request removes the `enableSimulation false` on non-player units as a fix[^ar-issues]. Ropes break seconds after starting when Enhanced Movement is loaded (issue #12), and a re-upload, Advanced Rappelling - Reworked, exists to fix that break with Enhanced Movement[^ar-issues][^arrw-ws].

**Dependencies.** `requiredAddons[] = {"A3_Modules_F"}`; nothing else[^ar-repo].

**License, author, status.** MIT, read in the README and the script header; author Seth Duda ("duda")[^ar-repo]. Workshop item posted 2016-06-29, updated 2016-08-24; repository last pushed 2018-04-16 with 13 open issues[^ar-ws][^ar-issues]. Not maintained (inference). Advanced Rappelling - Reworked is "no longer supported" by its uploader[^arrw-ws].

**Copy.** The server allots the anchor and refuses a second player, which is ROPE-04 and US-036 done right. **Avoid.** Shipping code to clients with `publicVariable` (BattlEye and `CfgRemoteExec` trouble the author had to document). Disabling simulation on remote units. Hidden vanilla vehicles as helpers (see the next section for what that caused).

## Advanced Urban Rappelling

**What it does.** A player at any edge 4–5 m or higher rappels down it from the action menu; on the rope they move up and down with W and S, walk the wall with A and D, push off with Shift, switch between rifle and pistol and fire, climb back to the top, or detach[^aur-ws]. AI in the player's group can be sent down too[^aur-ws]. It overlaps PLC-01, PLC-02, CLB-01, CLB-02, CLB-03 and CLB-06[^req].

**Player on the rope.** As Advanced Rappelling: a hidden anchor at the edge, a hidden `B_static_AA_F` device at the player, a top rope between them and a bottom rope below, with the player moved by a scripted integration of gravity, wind, wall push and wall contact each loop (`fn_advancedUrbanRappellingInit.sqf`, `AUR_Rappel`)[^aur-repo]. Rope length is 1.3 × the player's height above ground[^aur-repo]. Wall contact is a sphere of short `lineIntersectsSurfaces` rays around the player that ignores ropes and objects whose names contain ` t_` or ` b_` (trees and bushes)[^aur-repo]. "Climb To Top" teleports the player back to where they started; at the bottom the player is set onto the first surface below that is not a tree or bush[^aur-repo]. Both ropes and helpers are deleted when the player leaves the rope[^aur-repo]. Custom animations with a pistol and a rifle pose come from Mcruppert[^aur-ws].

**Edge detection.** `AUR_Find_Nearby_Rappel_Point` casts 40 rays in a 1.5 m ring around the player, each from 1.5 m above the feet to 3.5 m below them; runs of rays that hit nothing are edges, and the longest run wins[^aur-repo]. Its end points and middle are then snapped to the nearest surface, and a horizontal ray 4 m outward over the edge must hit nothing, "to stop people from rappelling through a wall"[^aur-repo]. A cheaper 8-ray version decides whether to show the action[^aur-repo]. The action is offered only above 4 m[^aur-repo].

**Multiplayer.** The author's page says the mod can be server-side only, that "most of the time, the rappelling code actually runs client-side", and that clients without it cannot shoot while rappelling or see the custom animations[^aur-ws]. The code is distributed as in Advanced Rappelling, and actions are added by a client loop every 5 s that re-adds them after respawn[^aur-repo]. The rope is created on the rappelling player's machine and only that player uses it (inference, from `AUR_Rappel` called from the local action). The author documents the same BattlEye and `CfgRemoteExec` steps[^aur-ws].

**Reported problems.** With ACE's crew-served weapons "save extra ammo" setting, the hidden `B_static_AA_F` drops Titan missiles in the air at the anchor; several players confirm it and two compatibility re-uploads exist only to swap that class (issue #18)[^aur-issues][^aurace-ws]. AI placed with `disableAI "MOVE"` freezes on dedicated servers, mostly Linux (issue #11, several players 2017–2025)[^aur-issues], and a 2026 re-upload exists to fix AI spawning stuck in the rappelling animation[^aur420-ws]. Players ask for the rope to stay on the building for others (issue #9)[^aur-issues].

**Dependencies.** `requiredAddons[] = {"A3_Modules_F"}`[^aur-repo].

**License, author, status.** MIT, read in the README and the script header; author Seth Duda, animations by Mcruppert[^aur-repo][^aur-ws]. Workshop item posted 2016-07-23 and last updated 2016-07-24; repository last pushed 2017-07-21 with 14 open issues[^aur-ws][^ws-search][^aur-issues]. Not maintained (inference). More than a million lifetime subscriptions, the most of any mod here[^ws-search].

**Copy.** Wall contact while on the rope, firing a pistol on the rope (CLB-03), and the check that the space beyond the edge is open before a rope goes down. Edge search as a ring of downward rays is a usable starting point for PLC-01. **Avoid.** A private rope that disappears after use (PLC-02 and US-011 need it to stay). Teleporting to the top instead of a climb over the top (CLB-06, CLB-08). Real weapon or vehicle classes as invisible helpers. Excluding trees by matching object names, which breaks on other naming.

## Advanced Urban Rappelling, Grappling branch

**What it does.** An unreleased branch of Advanced Urban Rappelling adds a "Climb Up" action when the player looks at an edge (`fn_advancedUrbanRappellingInit.sqf`, `AUR_Climb_Up_Action`)[^aurg-repo]. A third party compiled and uploaded it in 2021 as "Advanced Urban Rappelling Grappling Edition", calling it "janky" and unsure whether it has a range limit[^aurg-ws]. It overlaps ITM-01, THR-01 and ROPE-03[^req].

**How it finds the anchor.** A ray from the camera up to 100 m finds the surface looked at; a point 0.8 m behind that surface is probed by a ray from 2.5 m above it straight down to find the top, and the ring edge search then runs at that point (`AUR_Get_Anchor_Point_Player_Looking_At`)[^aurg-repo]. A ballistic launch angle is solved for a 20 m/s throw and the action is refused when there is no solution (`AUR_Get_Trajectory_Angle`)[^aurg-repo].

**Player on the rope.** A visible can is launched along that angle on a temporary rope, then frozen and moved onto the anchor after one second; the rope is destroyed and the player starts an Advanced Urban Rappelling rappel from the bottom, climbing up[^aurg-repo].

**License, status.** MIT (README and script header on the branch)[^aurg-repo]. One commit, 2016-07-25; never released by the author[^aurg-repo].

**Copy.** Look-at targeting that steps back from the face and probes down to find the top of the edge (ROPE-03, US-025). Refusing a throw that cannot reach the edge (ROPE-02, US-018). **Avoid.** A hook that teleports onto its anchor instead of landing there (THR-02, FB-01).

## Tirpitz' Advanced Urban Rappelling

**What it does.** A fork that adds items: ropes of 30, 40, 50, 60, 80 and 100 m, a single-use anchor kit, a belay device, and a powered ascender ("TCX Force")[^tirp-ws]. Anchors stay as tie-in points that any player with a belay device can use, and can be picked up again (`fn_AUR_Tie_In_Action.sqf`, `fn_AUR_Pickup_Rappel_Point_Action.sqf`)[^tirp-repo]. With the ascender the player winds up at `ropeUnwind` speed 1 instead of 0.3 (`fn_AUR_Rappel.sqf`)[^tirp-repo]. It overlaps ITM-02, GUN-02, PLC-02, ROPE-04 and RET-01[^req].

**Multiplayer.** The in-use and tie-in state is kept in public object variables set by the client that acts (`TIRP_AUR_MACROS.h`), so there is no server check[^tirp-repo]. The author says AI rappelling is broken[^tirp-ws].

**Dependencies.** The Workshop page requires ACE and CBA_A3, while the repository's `requiredAddons` names only `A3_Modules_F` and `cba_main`[^tirp-ws][^tirp-repo].

**License, author, status.** MIT, inherited from Seth Duda's README[^tirp-repo]. Author "Thor" (Tirpitz93)[^tirp-ws]. Workshop updated 2021-09-01; repository last pushed 2021-01-31[^tirp-ws][^tirp-repo]. Not maintained (inference).

**Copy.** A rope that stays for the squad (PLC-02, US-011) and a faster powered ascent (GUN-02). **Avoid.** Client-set public flags as the lock on a rope (MP-04, US-034, US-036).

## Texan's Advanced Climbing and Rappelling

A 2025 branch of Advanced Urban Rappelling with "reworked climb up detection, distances, and more" and the rappel action shown in red[^texan-ws]. Posted 2025-07-12, updated 3 Oct (2026); no source link and no license statement on the page[^texan-ws]. It is the one actively updated mod in the rappelling family (inference). Overlaps PLC-01 and CLB-06[^req]. How it works is (unconfirmed): nothing beyond the page was found.

## Enhanced Movement

**What it does.** One context key to jump and to climb on or over obstacles, and one to open doors, climb ladders and open gear[^em-ws]. The author lists as known issues that some objects make the player float and some windows are not climbable, both blamed on the models[^em-ws]. Overlaps CLB-06[^req].

**How it works.** No public source was found; the Rework's author says the original's scripts are disabled by the Rework and only its animations and walkable surface are used[^emr-ws]. Multiplayer: the credits name two "in-depth MP testing" testers; nothing else is stated (unconfirmed)[^em-ws].

**License, author, status.** The page's license: modification requires the author's permission, permitted derivatives are APL-SA, no commercial use, no monetised servers, no use outside Arma games[^em-ws]. Uploaded by "AppleCalypsoNow"; the Rework names the author BadBenson and says he has been missing since 2018[^em-ws][^emr-ws]. Posted 2014-10-28, updated 2018-05-10[^em-ws]. Not maintained.

**Conflict.** Loaded with Advanced Rappelling, ropes break seconds after a rappel starts; a player says it "breaks even ACE ropes" (unconfirmed, one report)[^ar-issues].

## Enhanced Movement Rework

**What it does.** A rewrite of Enhanced Movement's scripts that keeps its animations; Shift+V climbs when looking at an obstacle, drops when looking down from an edge, or jumps; Alt+V lets a player help another climb[^emr-ws]. Stamina and weight limits restrict climbing, set through CBA settings[^emr-ws]. Overlaps CLB-04, CLB-06 and CLB-08[^req].

**Player on the edge.** The climb plays an animation with `playMove`, holds velocity at zero during it, and sets the final position with `setPosASL` when the animation ends (`addons/main/functions/fnc_startClimbing.sqf`)[^emr-repo].

**Edge detection.** `fnc_canClimb.sqf` scans upward from 0.3 m to the maximum climb height (default 2.6 m) in 0.1 m steps with 1.2 m forward rays on the GEOM LOD; the obstacle height is the last hit before eight misses in a row[^emr-repo]. Then: a ceiling ray from the obstacle top up 0.5 m must be clear; "climb on" needs three downward rays to find a floor 1.2–1.7 m beyond; "room" needs two rays 0.25 m to each side of the body's centre, from 0.3 m to 1.7 m above the top (climb on) or 0.3 m to 0.7 m (climb over), to hit nothing[^emr-repo]. `fnc_canDrop.sqf` refuses a drop when two clearance rays hit, and measures depth with a ray down to the maximum drop height (default 6 m)[^emr-repo]. Objects are black- or whitelisted by model path, and admins add class names or models in a CBA setting[^emr-repo].

**Stamina and load.** Climbing is refused when stamina is below the climb's cost times a coefficient, and when weight exceeds a limit interpolated by climb height (`fnc_climb.sqf`, `fnc_canClimb.sqf`)[^emr-repo].

**Multiplayer.** The climb runs on the climbing player's machine; animation speed is broadcast with a CBA global event and assist uses CBA target events to the helper[^emr-repo]. Each client keeps a local "walkable surface" helper object (`babe_helper`, made with `createVehicleLocal`) and moves it every frame (`XEH_postInit.sqf`)[^emr-repo]. Whether that helper is what breaks other mods' ropes is (unconfirmed).

**Dependencies.** Requires CBA_A3 and Enhanced Movement on the Workshop page, and lists Enhanced Movement's `BaBe_*` addons in `requiredAddons`[^emr-ws][^emr-repo].

**License, author, status.** GPLv2, read in `LICENSE` and on the Workshop page; author Sceptre (Cory Armstrong)[^emr-repo][^emr-ws]. Workshop version 1.0.4 updated 2024-01-31; repository master last committed 2025-01-03, latest release tag v1.0.1, two open issues; about 647 000 lifetime subscriptions[^emr-ws][^emr-repo][^ws-search]. Slowly maintained (inference).

**Copy.** The ceiling check and the side-by-side room rays define "room to climb over" in numbers (CLB-08). Stamina and load gates on a climb (CLB-04). Admin-editable model blacklist (ROPE-03, CMP-03). **Avoid.** Default keys Shift+V and Alt+V, and V in Advanced Vault System; our rope keys must not take V combinations (CTL-01, inference). Our edge rays must ignore a local helper under the player's feet (inference).

## Advanced Vault System: Remastered

A vault, climb and jump mod with its own animations; V vaults or climbs, V while looking down jumps down, Shift+X slides[^avs-ws]. Requires CBA; the author recommends WMO (Walkable Moving Objects) if the player gets stuck in objects after a vault[^avs-ws]. Author WebKnight; version 1.5, updated 2025-01-23; no license statement on the page; about 257 000 lifetime subscriptions[^avs-ws][^ws-search]. How it detects edges is (unconfirmed); no source was found. Overlaps CLB-06[^req]. Our keys must not clash with V or Shift+X (CTL-01, inference).

## Advanced Zipline

**What it does.** A 40mm grenade launcher round fires a harpoon with a rope; once it hits, a roll of rope appears at the shooter's feet; interacting with the roll tightens the rope so several players can slide down it, or picks the rope up and gives the round back[^az-ws]. It overlaps GL-01, GL-02 and RET-01[^req].

**How it works.** No source was found. The author's to-do list names a "direction & position bug when sliding on the rope"[^az-ws]. Multiplayer behaviour is (unconfirmed).

**Dependencies, license, status.** Requires CBA_A3[^az-ws]. Licensed CC BY-NC-ND 3.0, no re-upload to the Workshop by anyone but the author, no monetised servers, no VBS use[^az-ws]. Author Dash; posted 2018-11-19, updated 2018-11-29[^az-ws]. Not maintained; the author writes he has been busy[^az-ws].

**Copy.** The fired round's rope ends at the shooter's feet, and picking it up returns the round (ROPE-01, GL-02, RET-01). **Avoid.** Its license forbids derivatives; nothing of it can be reused, only learned from by playing (GEN-03).

## FOX Advanced Zipline

A zipline round for the vanilla underbarrel launcher, by DeathF0X, first posted 2018-11-27; requires CBA_A3; the author says it "should be MP compatible" and later that ammo "currently only supports Vanilla + RHS"[^fox-forum]. A player could not load the round into a `arifle_TRG21_GL_F`[^fox-forum]. Build 2.1 (2019-03-05) disables shooting on the line and adds keys; the author also promised a rope cut at any time[^fox-forum]. No license statement or source link[^fox-forum]. Its Workshop item, 1576381952, returns no item on 2026-10-30[^fox-ws]. Overlaps GL-01 and CMP-03[^req]. **Avoid.** A round that only some launchers accept; GL-01 and CMP-03 need the magazine wells of vanilla, RHS, CUP and 3CB (inference).

## Grappling Hook/Zipline Gun

An "early beta" that puts Advanced Zipline's round on the IFA3 Liberation flare pistol model; requires Advanced Zipline; author SimpkinSlice; posted 2020-05-25, updated 2020-06-20[^zgun-ws]. No license statement[^zgun-ws]. Overlaps GUN-01[^req]. **Avoid.** Depending on another mod's model.

## Grappling Hook Mod (Levrik)

A 32.8 MB re-upload "only for use of the 160th SOAR Milsim Unit", "all credit to Levrik"; uploader J. Holliday, posted 2020-01-20; no description of what it does, no license[^ghm-ws]. The original was not found; everything about it is (unconfirmed).

## Diwako's grappling hook script (Scion Conflict)

The Scion Conflict changelog of 30 Mar 2022 credits "Diwako's Grappling Hook Script (Absolutely kickass)" and adds a "Grappling Hook (Facewear)" item; on 31 Mar 2022 the hook is limited to players carrying the item unless an addon setting gives everyone one[^scion-cl]. The Scion Conflict Workshop page returns HTTP 404 on 2026-10-30[^scion-ws]. No source for the script was found. How it works is (unconfirmed).

## Advanced Grappling (the predecessor)

Topic 1 covers it. One fact matters here: its Workshop page requires Advanced Urban Rappelling and says CBA is required too, with optional ACE throwing; it adds a thrown grappling hook and a 40mm grappling round whose rope "can be climbed"[^ag-ws]. The page loads on 2026-10-30, author supercas240, updated 22 Feb (2026)[^ag-ws]. The predecessor therefore inherited Advanced Urban Rappelling's private, deleted-after-use rope and scripted motion (inference).

## Helicopter-only mods left out

Walkable Helicopter Rappelling and Paradropping lets players walk inside a hovering helicopter and use ACE fast-ropes; it requires ACE and WMO[^whr-ws]. Advanced Pickup Rope, Advanced Sling Loading and Sling Load Rigging deal with helicopters and cargo, which are out of scope[^ws-search][^req]. They are not covered further.

## Vanilla and S.O.G. Prairie Fire

The vanilla game has engine ropes; their commands are topic 4. No vanilla fast-rope or rappel system was found (unconfirmed). The Bohemia wiki page for S.O.G. Prairie Fire returned no sentence about ropes, rappelling, ladders, STABO or winches when read through Firecrawl (unconfirmed)[^sog-wiki]. The CDLC changelogs on the Bohemia forums sit behind Cloudflare and were not read.

## What this means for the spec

- **GEN-01**: every mod that runs on the player's machine and ships code with `publicVariable` needed BattlEye and `CfgRemoteExec` instructions; the mod should run as an ordinary client-and-server addon with its functions compiled from config[^ar-ws][^aur-ws] (inference).
- **GEN-03**: Advanced Zipline (CC BY-NC-ND) and Enhanced Movement (no modification without permission) forbid derivatives; ACE3 and Enhanced Movement Rework are GPLv2; the Duda mods are MIT. None of it is copied; all are read only[^az-ws][^em-ws][^ace-repo][^emr-repo][^aur-repo].
- **ITM-02**: ACE3 sells ropes as fixed-length items whose mass scales with length (mass 6 per 3.2 m, about 3 per metre); a usable reference for short and long versions[^ace-repo].
- **ROPE-01**: Advanced Zipline already leaves the spare rope at the shooter's feet; no mod leaves a hanging, shared, persistent rope from a hook (inference).
- **ROPE-03**: Advanced Urban Rappelling's ring of downward rays and its Grappling branch's look-at, step-back and probe-down give two tested ways to find an edge; Enhanced Movement Rework adds a model blacklist an admin can extend[^aur-repo][^aurg-repo][^emr-repo].
- **ROPE-04, US-036**: only Advanced Rappelling lets the server assign the anchor; ACE3 and Tirpitz' fork let the client claim it. The spec's server decision is the right line[^ar-repo][^ace-repo][^tirp-repo].
- **ROPE-06**: engine ropes do break (ACE3 handles `RopeBreak`; Advanced Rappelling ropes break with Enhanced Movement loaded); the spec should say what happens to a player on a rope that breaks anyway[^ace-repo][^ar-issues].
- **CLB-01**: every rappelling mod moves the player by script with `setPosWorld` and only draws the rope; ACE3 attaches the player to a weight on the rope. Neither has the player climbing up by hand[^aur-repo][^ace-repo].
- **CLB-03, CLB-09**: Advanced Urban Rappelling switches rifle and pistol on the rope; ACE3 holsters and re-selects the weapon on leaving the rope[^aur-ws][^ace-repo].
- **CLB-04**: Enhanced Movement Rework gates a climb on stamina cost and on load by height; a model for "heavier load climbs slower" and "out of stamina cannot climb"[^emr-repo].
- **CLB-06, CLB-08**: Advanced Urban Rappelling teleports to the top; Enhanced Movement Rework's ceiling ray (0.5 m) and side room rays (±0.25 m, 0.3–1.7 m above the edge) are a concrete definition of "room to climb over"[^aur-repo][^emr-repo].
- **PLC-01, PLC-02, US-011**: Advanced Urban Rappelling places at any edge above 4 m but deletes the rope after use; players asked for it to stay, and Tirpitz' fork keeps it[^aur-repo][^aur-issues][^tirp-repo].
- **GL-01, CMP-03**: FOX Advanced Zipline's round fitted only vanilla and RHS launchers and failed in a vanilla GL rifle; magazine wells must be named[^fox-forum].
- **GL-02, RET-01**: Advanced Zipline's "pick up the rope and recover the round" is the behaviour GL-02 describes[^az-ws].
- **GUN-02, GUN-07**: Tirpitz' powered ascender only triples the wind-in speed; nothing found implements a motor that ignores stamina and load[^tirp-repo].
- **MP-01, US-030**: ACE3 keeps rope state in a public vehicle variable that join-in-progress clients receive; Advanced Urban Rappelling has no shared rope to sync[^ace-repo][^aur-repo].
- **MP-04, US-034**: no rappelling mod validates a client's claim on the server except Advanced Rappelling's anchor choice[^ar-repo].
- **CTL-01**: Enhanced Movement Rework (Shift+V, Alt+V) and Advanced Vault System (V, Shift+X) are widely used; default rope keys should avoid them (inference)[^emr-repo][^avs-ws].
- **CTL-03, US-046**: Advanced Urban Rappelling re-adds its actions on a 5 s client loop after respawn, and still needed admin `CfgRemoteExec` changes for actions to work on locked servers[^aur-repo][^aur-ws].
- **CMP-01, CMP-04**: ACE3's crew-served weapons setting turned Advanced Urban Rappelling's hidden AA launcher into falling missiles; every helper object must be the mod's own class (inference)[^aur-issues][^aurace-ws].
- **CMP-02, CMP-05**: Enhanced Movement and Enhanced Movement Rework, Advanced Vault System and Advanced Urban Rappelling should be on the compatibility list, because they move the player, play animations and own ropes the same players use (inference).

## Open questions

- Does Enhanced Movement (or the Rework's local walkable-surface helper) break ropes made by `ropeCreate`, as one Advanced Rappelling issue says? Needs an engine test with Enhanced Movement Rework loaded (topic 4).
- Does `enableSimulation false` on a remote player, or a custom `CfgMovesMaleSdr` config, freeze server-side AI on Linux dedicated servers? Reports exist; no engine test has run (topics 5 and 6).
- How Texan's Advanced Climbing and Rappelling, Advanced Vault System and Advanced Zipline detect edges and handle multiplayer: no source is public.
- Where Diwako's grappling hook script and Levrik's grappling hook mod came from, and how they work.
- Whether S.O.G. Prairie Fire or any other CDLC has a rope, rappel or ladder feature: the CDLC changelogs behind Cloudflare were not read, and the wiki read found nothing.
- Why the Advanced Grappling Workshop page (3123207499) loads on 2026-10-30 when the plan says it was removed; for topic 1.
- What the FOX Advanced Zipline Workshop item (1576381952) said; a Wayback snapshot was rate-limited.
- Tirpitz' fork lists ACE as required on the Workshop but not in its `requiredAddons`; which is true was not tested.

[^req]: spec/client-requirements.md
[^ws-search]: https://steamcommunity.com/workshop/browse/?appid=107410 (text searches: grappling, grapple, grappling hook, rappel, rappelling, fast rope, fastrope, climb, climbing, ledge, parkour, vault, rope, zipline)
[^ace-repo]: https://github.com/acemod/ACE3 at tag v3.21.2 (commit 2ba82d43019deaaabdb86901498c1c3d7467536f)
[^ace-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=463939057
[^ace-rel]: https://api.github.com/repos/acemod/ACE3/releases/latest
[^ar-repo]: https://github.com/sethduda/AdvancedRappelling at commit 414c0b23460b0e701e5e721748c50e555ebd5f50 (master)
[^ar-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=713709341
[^ar-issues]: https://github.com/sethduda/AdvancedRappelling/issues (issues #4, #7, #11, #12, #14, pull request #16)
[^arrw-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2073987581
[^aur-repo]: https://github.com/sethduda/AdvancedUrbanRappelling at commit b58e701ed90bacf9289a71bd8be4e769faf3c2f1 (master)
[^aur-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=730310357
[^aur-issues]: https://github.com/sethduda/AdvancedUrbanRappelling/issues (issues #9, #11, #15, #16, #18, #21)
[^aurace-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=1962620806
[^aur420-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=3755886563
[^aurg-repo]: https://github.com/sethduda/AdvancedUrbanRappelling branch Grappling at commit 744819acc133512948d49996c6289efcea602594
[^aurg-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2439516586
[^tirp-repo]: https://github.com/Tirpitz93/AdvancedUrbanRappelling at commit e496ca535dd7d2357cf78f030147b517a87bb831 (master)
[^tirp-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2378849207
[^texan-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=3524253784
[^em-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=333310405
[^emr-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2034363662
[^emr-repo]: https://github.com/SceptreOfficial/Enhanced-Movement-Rework at commit 37322a5ba7174af30d5c5b45c6d56840c146ce3e (master; latest release tag v1.0.1)
[^avs-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2794721649
[^az-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=1569116504
[^fox-forum]: https://forums.bohemia.net/forums/topic/220521-fox-advanced-zipline/
[^fox-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=1576381952
[^zgun-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2109344540
[^ghm-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=1974775062
[^scion-cl]: https://steamcommunity.com/sharedfiles/filedetails/changelog/2478080991?p=4
[^scion-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2478080991
[^ag-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499
[^whr-ws]: https://steamcommunity.com/sharedfiles/filedetails/?id=2525031343
[^sog-wiki]: https://community.bistudio.com/wiki/S.O.G._Prairie_Fire (read through Firecrawl; Cloudflare blocks curl and WebFetch)
