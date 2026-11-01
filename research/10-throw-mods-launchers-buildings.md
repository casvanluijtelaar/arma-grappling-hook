---
type: Research
title: "Mod ecosystem: throw mods, launchers and buildings"
description: "Which grenade-throw mods the hook must work with and how they throw, which magazine wells the 40mm launchers of vanilla, RHS, CUP and 3CB accept, and what is publicly known about their buildings."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:50:00+01:00 }
sources:
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: ws-search, resource: "https://steamcommunity.com/workshop/browse/?appid=107410&searchtext=grenade (and searchtext=throw), browsesort=totaluniquesubscribers, pages 1-5", read: 2026-10-30 }
  - { id: ws-agt, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2935338016", read: 2026-10-30 }
  - { id: ws-agt-notes, resource: "https://steamcommunity.com/sharedfiles/filedetails/changelog/2935338016", read: 2026-10-30 }
  - { id: ws-agt-comments, resource: "https://steamcommunity.com/comment/PublishedFile_Public/render/76561198031305031/2935338016/ (786 comments)", read: 2026-10-30 }
  - { id: ws-agt-compat, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=3277108203", read: 2026-10-30 }
  - { id: ws-ct, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=2976180672", read: 2026-10-30 }
  - { id: ws-others, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=413463022, ?id=3348519483, ?id=2270240649, ?id=3435581126", read: 2026-10-30 }
  - { id: ace-rel, resource: "gh release list -R acemod/ACE3 (latest: v3.21.2, 2026-08-18)", read: 2026-10-30 }
  - { id: ace-src, resource: "https://github.com/acemod/ACE3 at tag v3.21.2 (commit 2ba82d43019deaaabdb86901498c1c3d7467536f)", read: 2026-10-30 }
  - { id: ws-ace, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=463939057", read: 2026-10-30 }
  - { id: cba-src, resource: "https://github.com/CBATeam/CBA_A3 at tag v3.19.0 (commit 1fb8cbcb1c81d6af09435f3cfa6d5989d1a2f5ac)", read: 2026-10-30 }
  - { id: ws-rhs, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=843425103, ?id=843577117, ?id=843593391, ?id=843632231 and changelog/843577117", read: 2026-10-30 }
  - { id: rhs-docs, resource: "https://docs.rhsmods.org/llms.txt and https://docs.rhsmods.org/rhs-status-quo-user-documentation/arma-3/rhs-escalation.md; doc.rhsmod.org does not resolve", read: 2026-10-30 }
  - { id: rhs-dump, resource: "https://github.com/PlayerBotPro/arma3-rhs-unpacked at commit 2639fc4f46d94c3f2450ad3d2d5bf71bd085c0bf (unofficial de-rapified RHS configs)", read: 2026-10-30 }
  - { id: ws-cupw, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=497660133 and changelog/497660133 pages 1-6", read: 2026-10-30 }
  - { id: ws-cupt, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=583496184 and changelog/583496184", read: 2026-10-30 }
  - { id: cup-site, resource: "https://www.cup-arma3.org/download", read: 2026-10-30 }
  - { id: ws-3cbf, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=1673456286 and changelog/1673456286", read: 2026-10-30 }
  - { id: ws-3cbw, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=893339590 and changelog/893339590", read: 2026-10-30 }
  - { id: gh-wells, resource: "gh search code CBA_40mm_M203 (e.g. SynixeContractors/Armoury addons/gl_rounds/CfgMagazineWells.hpp, HBTurpinArma/gl_additions CfgMagazineWells.hpp)", read: 2026-10-30 }
  - { id: ag-repo, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling at commit 54fcf86819f7220c3f55dd362ff3f648a6295767 (what it offered only)", read: 2026-10-30 }
  - { id: t-throw, resource: "research/tests/throw-mod-hook/README.md (runs 2026-10-31, singleplayer, vanilla throw; manual runs 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-gl, resource: "research/tests/gl-40mm-magwells/README.md (run 2026-10-31, vanilla and CBA only)", read: 2026-10-31 }
---

# Mod ecosystem: throw mods, launchers and buildings

The hook must throw with mods that change the grenade throw (CMP-02), the 40mm round must fire from the launchers of RHS, CUP and 3CB, and hooks must catch on their buildings (CMP-03)[^req]. This file names the throw mods to test against, the release of each target mod, the magazine wells their launchers take, and what public sources say about their buildings. RHS, CUP and 3CB publish no config source; what only the game can show is written as tests under `research/tests/`.

## Versions of the target mods

| Mod | Latest release | Date | Source |
|---|---|---|---|
| ACE3 | v3.21.2 | 2026-08-18 | [^ace-rel] |
| Animated Grenade Throwing | no version number; last update | 2026-02-19 | [^ws-agt-notes] |
| RHS: AFRF, USAF, GREF, SAF | 0.5.6 | 2021-05-10 | [^ws-rhs] |
| CUP Weapons | 1.19.1 | 2026-02-08 | [^ws-cupw] |
| CUP Terrains - Core | 1.19.3 | 2026-05-30 | [^ws-cupt] |
| 3CB Factions | 9.0.1 | 2025-12-01 | [^ws-3cbf] |
| 3CB BAF Weapons | no version number; last update | 2022-01-05 | [^ws-3cbw] |

- RHS's Workshop change notes list 0.5.6 as the last Arma 3 release, each note linking to rhsmods.org[^ws-rhs]. rhsmods.org now hosts the Arma Reforger mod; its Arma 3 page ("RHS: Escalation") is empty, and doc.rhsmod.org does not resolve[^rhs-docs]. RHS's Arma 3 configs have no official public documentation on 2026-10-30.
- CUP Weapons and the 3CB mods require CBA[^ws-cupw][^ws-3cbf][^ws-3cbw]. 3CB Factions also requires all four RHS mods; 3CB BAF Weapons also requires RKSL Attachments[^ws-3cbf][^ws-3cbw].

## 1. Mods that change the grenade throw (CMP-02, US-044)

**How they were chosen.** The Workshop was searched for "grenade" and "throw", sorted by subscribers, five pages each[^ws-search]. Of the results, the ones that change how a grenade is thrown, rather than its damage or AI use, are:

| Mod | Current subscribers | Changes the throw animation |
|---|---|---|
| ACE3 (Advanced Throwing component) | about 1.47 million[^ws-ace] | plays a throw gesture and launches by script[^ace-src] |
| Animated Grenade Throwing (AGT) | 59,515[^ws-agt] | yes: draw, prime, wind-up and throw animations[^ws-agt] |
| Controlled Throwing | 974[^ws-ct] | no: aims and powers the vanilla throw on its own hotkeys[^ws-ct] |

Improved Grenades, Drongos Grenade Tweaks, Throw back grenade mod and Advanced Use Of Hand Grenades change damage, AI use, picking up or traps, not the throw[^ws-others].

**Chosen to test against:** ACE3 Advanced Throwing (v3.21.2) and Animated Grenade Throwing (update of 2026-02-19). AGT is the only widely used mod that replaces the throw animation; ACE's throw is the one CMP-01 already names. A player asked AGT's author on 2025-08-28 to make AGT work with Advanced Grappling; the author answered "No plan for this"[^ws-agt-comments].

### ACE3 Advanced Throwing

Read in source; details in [09-cba-and-ace.md](09-cba-and-ace.md), section 8. In short[^ace-src]:

- It picks throwables from the `Throw` weapon's muzzles.
- It blocks the vanilla throw by setting the muzzle's ammo to 0, removes the magazine, and spawns the ammo class with `createVehicle`.
- It plays the `ThrowGrenade` gesture and sets the velocity 0.3 s later.
- It calls CBA XEH `fired` handlers, the `Throw` muzzle's config `fired` handlers and the ammo's `CfgAmmo >> EventHandlers >> fired`, then raises `ace_throwableThrown`. The engine `Fired` and `FiredMan` events do not fire.

In the game, ACE's throw (Shift+G) of a test hook raised exactly that: `ace_firedPlayer`, CBA XEH `fired` and `ace_throwableThrown`, no engine event. ACE interaction offered a pick-up on the landed hook, and by the user's count it did not give the hook back[^t-throw]. Details in [09-cba-and-ace.md](09-cba-and-ace.md), section 8.

### Animated Grenade Throwing

AGT has no public source. Its Workshop page describes the features: high, middle and low throws, priming in advance, pulling the pin, throw strength, tripwires, throwing into vehicles, and knocking a primed grenade away. Its own keys can be changed in the CBA settings, and it requires CBA_A3[^ws-agt]. How it throws is known only from the author's replies in the comments, so all of the following is (unconfirmed):

- Grenades that attach scripts "when fired" do not work under AGT: "So they have some scripts that they cling to their grenades when fired. Unfortunately, such grenades will not work" (2023-02-24)[^ws-agt-comments].
- AGT has a CBA setting, "External scripts for grenades", that lists magazine classes with a script path to run after the throw. The author points every modded grenade with scripts to it (2023-06-09, 2025-05-11)[^ws-agt-comments]. A separate add-on, "AGT - Additional Grenade Compatibility" (5,765 subscribers), exists only to fill that list for ACE flashbangs, TSP flashbangs and PTV airburst grenades; its default list holds RHS's RGN/RGO and RKG-3 impact scripts[^ws-agt-compat].
- If AGT fails, "there shouldn't be a normal throw either. The projectile should be removed automatically" (2025-06-07)[^ws-agt-comments].
- AGT is "not designed to work with ACE"; the author tells players to switch off ACE's advanced throwing and ACE's extended grenades (2024-05-19, 2025-07-09)[^ws-agt-comments]. Players report that ACE's M84, CTS and incendiary grenades do nothing when thrown with AGT (2024-02-01, 2024-05-07, 2026-03-22)[^ws-agt-comments].
- A July 2025 update "reworked launch in multiplayer" to fix problems for players who join after the start[^ws-agt-notes].

**In the game.** AGT's keys, under Configure Addons, are left mouse to throw, right mouse to initiate (prime), the mouse wheel for the throw type, Shift and the mouse wheel for the force, and Caps Lock to lay a trap[^t-throw]. AGT's own throw of the test hook, the one throw type tried:

- The log shows the vanilla `gesturethrowgrenade` once at the start, then AGT's gestures (`agt_grenade_in`, `_wait_2`, `_initiate_2`, `_swing_2`, `_throw_2`), and no engine `Fired` or `FiredMan`, no CBA XEH `fired`, and no other event when the hook left the hand[^t-throw].
- At the initiate a scan found the hook, standing still and attached to the player, 1.5 s before the throw gesture[^t-throw].
- The user saw it leave the hand and be thrown, heard "some weird explosion noise" at the initiate, was offered no pick-up of the landed hook, and saw it "explode after a while"; it was deleted 79 s after the initiate[^t-throw].
- An earlier sequence ended in `agt_grenade_out` without a throw[^t-throw].

**Reading (inference).** AGT does not let the engine fire the `Throw` weapon: no fired event reached the test hook. AGT creates the projectile at the initiate, attached to the hand, and releases it at the throw, so a handler on the engine `Fired` and `FiredMan` events, or on CBA XEH `fired`, does not run for an AGT throw. AGT then runs only the script listed for the magazine in its setting. This would explain Advanced Grappling's failure under a throw mod (CMP-02), whose hook code has a function named `fnc_onBisFired`[^ag-repo] (inference from the file name only).

### What a custom throwable needs to work with both (inference)

1. Be a magazine in a `Throw` muzzle, with a `GrenadeHand`-family ammo, so all three throws (vanilla, ACE, AGT) can select it.
2. Not depend on the engine `Fired` event. Detect the hook from the projectile itself: a per-frame or `Deleted`/`HitPart`-style handler set up by whichever path saw it first. CBA XEH `fired` and `ace_throwableThrown` cover vanilla and ACE, as the test showed. For AGT no event fired at all; the only documented entry is its "External scripts for grenades" list, which a server admin edits, so the mod cannot add itself there from config.
3. Find its own projectile without any fired event, by scanning for the hook's ammo class near the player. Under AGT the scan found the hook from the initiate on, and under ACE from the moment Shift+G readied it, both times held at the hand. So the scan must wait until the hook leaves the hand (detached and moving) before it treats it as thrown.
4. Replace the landed projectile with the mod's own object, so neither ACE's nor AGT's grenade pick-up sees it ([09-cba-and-ace.md](09-cba-and-ace.md), section 8). In the game ACE offered and took a landed test hook, AGT offered no pick-up for it, and every landed test hook was deleted by its fuse within 20 to 79 s[^t-throw].

Test: [tests/throw-mod-hook/](tests/throw-mod-hook/README.md). Thrown the vanilla way, a test hook raised the engine `Fired` and `FiredMan` events and CBA XEH `fired` with CBA alone, with ACE, with AGT and with both; with ACE also `ace_firedPlayer`. With AGT loaded the hook left the hand 1.2 s after the throw gesture instead of 0.54 s, and the 0.1 s scan for it within 15 m found nothing[^t-throw]. In the manual runs, ACE's own throw raised CBA XEH `fired`, `ace_firedPlayer` and `ace_throwableThrown` and no engine event, and AGT's own throw raised no fired event of any kind; the scan found the hook in the hand under both[^t-throw]. Not run: AGT's other throw types and forces, ACE and AGT loaded together with their own throws, and the dedicated server.

## 2. 40mm magazine wells (GL-01, CMP-03, US-002)

**CBA wells.** `CBA_40mm_M203` (single round), `CBA_40mm_EGLM` (long rounds, side-opening breech), `CBA_40mm_3GL`, `CBA_40mm_GP`, `CBA_40mm_GP_6rnds`, `CBA_40mm_M203_6rnds` (M32 MGL) and `CBA_40mm_M203_12rnds`[^cba-src]. See [09-cba-and-ace.md](09-cba-and-ace.md), section 5.

**Vanilla.** The vanilla well for single 40mm rounds is `UGL_40x36` (ACE's HuntIR config notes it as "Vanilla and RHS")[^ace-src]. CBA adds `CBA_40mm_M203` and `CBA_40mm_EGLM` to `UGL_F`, and `CBA_40mm_3GL`, `CBA_40mm_M203` and `CBA_40mm_EGLM` to the MX `GL_3GL_F`[^cba-src]. Vanilla has no standalone 40mm launcher in this reading (unconfirmed; the base game and DLC weapon list is not read here and is in the test).

**RHS 0.5.6** (unconfirmed: read in an unofficial config dump[^rhs-dump], since RHS publishes no config source[^rhs-docs]):

| Launcher (class) | Kind | `magazineWell[]` |
|---|---|---|
| M203 (`M203_GL`, muzzle on USAF rifles) | underbarrel | `UGL_40x36`, `CBA_40mm_M203` |
| M320 (`M320_GL`, muzzle) | underbarrel | `UGL_40x36`, `CBA_40mm_M203`, `CBA_40mm_EGLM` |
| M320 (`rhs_weap_M320`) | standalone | `UGL_40x36`, `CBA_40mm_M203`, `CBA_40mm_EGLM` |
| M79 (`rhs_weap_m79`, GREF) | standalone | `UGL_40x36`, `CBA_40mm_M203`, `CBA_40mm_EGLM` |
| VHS-BG (`VHS_BG`, GREF) | underbarrel | `UGL_40x36`, `CBA_40mm_M203`, `CBA_40mm_EGLM` |
| AG36 (`rhs_weap_ag36_base`, SAF) | underbarrel | `UGL_40x36`, `CBA_40mm_M203`, `CBA_40mm_EGLM` |
| M32 (`rhs_weap_m32`) | standalone, 6 rounds | `CBA_40mm_M203_6rnds` only |
| GP-25/GP-30 (`GP25_Base`, AFRF; also SAF's `PBG40_Base`) | underbarrel | `VOG_40mm`, `CBA_40mm_GP` |

RHS puts its own 40x46mm rounds in both `UGL_40x36` and `CBA_40mm_M203`, and its VOG-25 rounds in `VOG_40mm`; it leaves `CBA_40mm_EGLM`, `3UGL_40x36` and `CBA_40mm_3GL` empty[^rhs-dump].

**CUP Weapons 1.19.1.** CUP publishes no config source; its site links only to the Workshop and a Discord tracker[^cup-site]. Its change notes show it uses CBA wells: "Misnamed CBA Magwells [CUP_Weapons_Ammunition]" fixed in 1.18.0, magazine wells added to many weapons, and a vanilla well added to the RPG-7[^ws-cupw]. Which wells its M203, M320, GP-25, M79, M32, Mk13 EGLM and L85 UGL take is a test.

**3CB 9.0.1 and 3CB BAF Weapons.** No public config source was found[^gh-wells]. 3CB BAF Weapons' last update "Added RHS compat ammo for M320 GLM"[^ws-3cbw], so its UGL works with RHS rounds in some way (inference); which wells is a test. 3CB Factions fixed an "AK-12 GL variant class name error" in 9.0.1[^ws-3cbf].

**Answer for GL-01 (inference; vanilla confirmed in the game, RHS, CUP and 3CB still open).** With CBA, the vanilla part holds: every vanilla 40mm launcher takes `UGL_40x36` and `CBA_40mm_M203`, and a round in `UGL_40x36` alone loads in all of them[^t-gl].

- No single CBA well covers every 40mm launcher.
- A single round in **`CBA_40mm_M203` and `UGL_40x36`** loads in every vanilla and RHS 40x46mm single-shot launcher, underbarrel and standalone (M203, M320, M79, AG36, VHS-BG, the vanilla UGLs and the MX 3GL). That is what ACE does for its own rounds[^ace-src], what Advanced Grappling did[^ag-repo], and what other mods that add rounds do[^gh-wells].
- Adding `CBA_40mm_EGLM` gains nothing for a short round: every launcher read here that takes `CBA_40mm_EGLM` also takes `CBA_40mm_M203`, and the M203 takes only the latter[^rhs-dump][^cba-src].
- The **M32** takes only six-round magazines (`CBA_40mm_M203_6rnds`)[^rhs-dump]. A single grapple round does not fit; firing from it needs a separate 6-round grapple magazine, or the spec excludes multi-shot launchers.
- The **GP-25/GP-30/GP-34** fire caseless VOG-25 rounds (`VOG_40mm`, `CBA_40mm_GP`)[^rhs-dump][^cba-src]. A grapple round for them is a different round. Whether GL-01's "standard 40mm rounds" includes them is a spec decision.
- CUP and 3CB are expected to fit if they use `CBA_40mm_M203` or `UGL_40x36`; the test settles it.

Test: [tests/gl-40mm-magwells/](tests/gl-40mm-magwells/README.md). With CBA, every vanilla 40mm launcher is an underbarrel muzzle taking `UGL_40x36`, `CBA_40mm_M203` and `CBA_40mm_EGLM` (the MX 3GL also `3UGL_40x36` and `CBA_40mm_3GL`), and a test hook round in `UGL_40x36` loads in all of them; vanilla has no standalone 40mm launcher[^t-gl]. RHS, CUP and 3CB were not installed.

## 3. Buildings and terrain objects (CMP-03, ROPE-03)

Public sources say little about the LODs of these mods' models; binarized models cannot be read without the game or tools that unpack them, and none of the three publishes model sources.

- **RHS** adds almost no buildings. The config dump has only a handful of `House`/`House_F` classes: pontoon sections, radars and their wrecks, the Mk V boat's ladder and roadway helpers, and collision helpers[^rhs-dump] (unconfirmed, unofficial dump). "Hooks catch on RHS buildings" is in practice about vanilla and terrain buildings on maps players run with RHS (inference).
- **CUP Terrains - Core** holds "all terrains core data like models and configs from previous arma titles" plus donated content[^ws-cupt]. Its buildings are Arma 1 and 2 models brought to Arma 3, under `CUP_*` and `Land_*` classes; ACE's CUP terrain compat patches CUP furniture and props by class[^ace-src]. CUP keeps adding and changing structures: 1.19.3 added stair versions of a terrace model and five mud-hut buildings[^ws-cupt]. Whether their roofs have geometry and roadway faces where vanilla edge detection expects them is not in any public source (unconfirmed).
- **3CB Factions** is a units, vehicles and weapons pack built on RHS[^ws-3cbf]; whether it adds buildings was not found in its description (unconfirmed).

What differs from vanilla is measured by topic 7's test [tests/edge-probe/](tests/edge-probe/README.md), which runs the edge probe per LOD against vanilla, RHS, CUP and 3CB objects. From this file's reading, its RHS list has little to fill beyond RHS's pontoon and radar objects, and its CUP list should come from CUP Terrains - Core, including the mud huts and terrace added in 1.19.3 (inference). Edge detection itself is in [07-engine-edge-detection.md](07-engine-edge-detection.md).

## What this means for the spec

- **CMP-02, US-044**: the throw mods to test against are ACE3 Advanced Throwing v3.21.2 and Animated Grenade Throwing (2026-02-19 update); the spec should name them.
- **CMP-02**: the hook must not rely on any fired event: an AGT throw raises none, not even CBA XEH `fired`. The mod finds an AGT-thrown hook by scanning for it and waiting for it to leave the hand, or through AGT's "External scripts for grenades" setting, which a server admin fills.
- **THR-03**: a missed hook must not stay a grenade-class projectile on the ground: ACE offers to pick it up as a grenade, and the landed test hooks were deleted within 20 to 79 s, by their fuse (inference). AGT offered no pick-up for the test hook.
- **GL-01, US-002**: the grapple round goes in `CBA_40mm_M203` and `UGL_40x36`. The spec must say whether the M32 (six-round well) and the GP-25 family (VOG-25 wells) are in or out of "any 40mm launcher".
- **CMP-03**: launchers to support are listed per mod above; CUP and 3CB wells wait on the test.
- **CMP-03, ROPE-03**: "buildings of those mods" means CUP Terrains buildings in practice; RHS adds almost none.

## Open questions

- Answered: under AGT's own throw a custom throwable is found from the initiate on, attached to the hand, and no engine or CBA fired event is raised for it; with AGT loaded, the vanilla throw still raises the engine and CBA events[^t-throw].
- Do AGT's other throw types and forces, and AGT with ACE loaded, behave the same for the hook? Only one AGT throw type was tried ([tests/throw-mod-hook/](tests/throw-mod-hook/README.md)).
- What made the "weird explosion noise" the user heard when AGT initiated the test hook? Nothing in the log marks it.
- Which wells CUP Weapons 1.19.1, 3CB Factions 9.0.1 and 3CB BAF Weapons launchers accept, and RHS's wells read in game rather than from an unofficial dump: [tests/gl-40mm-magwells/](tests/gl-40mm-magwells/README.md).
- Answered: vanilla Arma 3 with its DLC has no standalone 40mm launcher[^t-gl].
- Do CUP Terrains buildings have roof geometry and roadway where vanilla buildings do: topic 7's [tests/edge-probe/](tests/edge-probe/README.md).
- Does 3CB Factions ship buildings or terrain objects?
- Spec decisions: M32 and GP-25 support (GL-01); whether to ask AGT's author, or document for admins, an "External scripts for grenades" entry for the hook.

[^req]: spec/client-requirements.md
[^ws-search]: https://steamcommunity.com/workshop/browse/?appid=107410&searchtext=grenade&browsesort=totaluniquesubscribers (and searchtext=throw), pages 1-5
[^ws-agt]: https://steamcommunity.com/sharedfiles/filedetails/?id=2935338016
[^ws-agt-notes]: https://steamcommunity.com/sharedfiles/filedetails/changelog/2935338016
[^ws-agt-comments]: https://steamcommunity.com/sharedfiles/filedetails/comments/2935338016 (read through the comment render endpoint, 786 comments)
[^ws-agt-compat]: https://steamcommunity.com/sharedfiles/filedetails/?id=3277108203
[^ws-ct]: https://steamcommunity.com/sharedfiles/filedetails/?id=2976180672
[^ws-others]: https://steamcommunity.com/sharedfiles/filedetails/?id=413463022, ?id=3348519483, ?id=2270240649, ?id=3435581126
[^ace-rel]: gh release list -R acemod/ACE3
[^ace-src]: https://github.com/acemod/ACE3 at v3.21.2 (2ba82d4): addons/advanced_throwing, addons/huntir/CfgMagazineWells.hpp, addons/grenades/CfgMagazineWells.hpp, addons/compat_cup_terrains
[^ws-ace]: https://steamcommunity.com/sharedfiles/filedetails/?id=463939057
[^cba-src]: https://github.com/CBATeam/CBA_A3 at v3.19.0 (1fb8cbc): addons/jam/magwells_40mm.hpp, CfgWeapons.hpp, jam_finish/CfgWeapons.hpp
[^ws-rhs]: https://steamcommunity.com/sharedfiles/filedetails/?id=843425103, ?id=843577117, ?id=843593391, ?id=843632231; https://steamcommunity.com/sharedfiles/filedetails/changelog/843577117
[^rhs-docs]: https://docs.rhsmods.org/llms.txt; https://docs.rhsmods.org/rhs-status-quo-user-documentation/arma-3/rhs-escalation.md
[^rhs-dump]: https://github.com/PlayerBotPro/arma3-rhs-unpacked at 2639fc4: rhsusaf/rhsusf_c_weapons/config.cpp and cfgMagazineWells.hpp, rhsafrf/rhs_c_weapons/config.cpp, rhsgref/rhsgref_c_weapons/config.cpp, rhssaf/rhssaf_c_weapons/config.cpp
[^ws-cupw]: https://steamcommunity.com/sharedfiles/filedetails/?id=497660133; https://steamcommunity.com/sharedfiles/filedetails/changelog/497660133
[^ws-cupt]: https://steamcommunity.com/sharedfiles/filedetails/?id=583496184; https://steamcommunity.com/sharedfiles/filedetails/changelog/583496184
[^cup-site]: https://www.cup-arma3.org/download
[^ws-3cbf]: https://steamcommunity.com/sharedfiles/filedetails/?id=1673456286; https://steamcommunity.com/sharedfiles/filedetails/changelog/1673456286
[^ws-3cbw]: https://steamcommunity.com/sharedfiles/filedetails/?id=893339590; https://steamcommunity.com/sharedfiles/filedetails/changelog/893339590
[^gh-wells]: gh search code "CBA_40mm_M203" and "UK3CB_BAF_L123"; e.g. https://github.com/SynixeContractors/Armoury/blob/HEAD/addons/gl_rounds/CfgMagazineWells.hpp, https://github.com/HBTurpinArma/gl_additions/blob/HEAD/CfgMagazineWells.hpp
[^ag-repo]: https://github.com/casvanluijtelaar/Advanced-Grappling at 54fcf86: addons/grappling/CfgMagazineWells.hpp, addons/grappling/functions/fnc_onBisFired.sqf (file name only)
[^t-throw]: research/tests/throw-mod-hook/README.md (runs 2026-10-31, singleplayer, vanilla throw; manual runs 2026-11-01 observed by human:casvanluijtelaar)
[^t-gl]: research/tests/gl-40mm-magwells/README.md (run 2026-10-31, vanilla and CBA only)
