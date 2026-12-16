---
type: Research
title: The predecessor, Advanced Grappling
description: "What Advanced Grappling (Workshop item 3123207499) offered, what its author said, every player report on it, why and when it was removed, which Steam rules could have applied, how its climber swings on the rope, as a reference for ideas, and how its climber aims, fires, switches weapons, looks around and uses the scroll menu, which the mod follows."
status: stable
generated: { by: "claude-code/research", at: 2026-11-04T05:24:56-08:00 }
sources:
  - { id: ws-live, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499", read: 2026-10-30 }
  - { id: ws-wb, resource: "https://web.archive.org/web/20251229000600/https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499&searchtext=", read: 2026-10-30 }
  - { id: ws-notes, resource: "https://steamcommunity.com/sharedfiles/filedetails/changelog/3123207499", read: 2026-10-30 }
  - { id: ws-comments, resource: "https://steamcommunity.com/comment/PublishedFile_Public/render/76561198065716698/3123207499/?start=0&count=50", read: 2026-10-30 }
  - { id: ws-api, resource: "https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/ (publishedfileids[0]=3123207499)", read: 2026-10-30 }
  - { id: yt, resource: "https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=-fTsuxwXqMA and ?v=5Q7g0oV9luc", read: 2026-10-30 }
  - { id: repo, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling at commit 54fcf86819f7220c3f55dd362ff3f648a6295767 (README.md, LICENSE, mod.cpp, meta.cpp, .hemtt/project.toml, addons/*/config.cpp, CfgMagazines.hpp, CfgMagazineWells.hpp, CfgAmmo.hpp, CfgWeapons.hpp, XEH_postInitClient.sqf, initSettings.inc.sqf)", read: 2026-10-30 }
  - { id: repo-meta, resource: "https://api.github.com/repos/casvanluijtelaar/Advanced-Grappling (metadata, commits, issues, forks)", read: 2026-10-30 }
  - { id: aur, resource: "https://github.com/sethduda/AdvancedUrbanRappelling README.md (license section)", read: 2026-10-30 }
  - { id: steam-rules, resource: "https://help.steampowered.com/en/faqs/view/6862-8119-C23E-EA7B (Rules and Guidelines For Steam: Discussions, Reviews, and User Generated Content, version 12)", read: 2026-10-30 }
  - { id: steam-conduct, resource: "https://store.steampowered.com/online_conduct/", read: 2026-10-30 }
  - { id: ssa, resource: "https://store.steampowered.com/subscriber_agreement/ (revision date September 10, 2026)", read: 2026-10-30 }
  - { id: search, resource: "Web search (WebSearch), GitHub code and repository search for the mod's class names, Wayback CDX for steamcommunity.com URLs containing 3123207499", read: 2026-10-30 }
  - { id: ag-code, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling at commit 54fcf86819f7220c3f55dd362ff3f648a6295767, the latest on master (addons/grappling/functions/*.sqf, all ten; addons/grappling/XEH_postInitClient.sqf; addons/compat_ace/functions/*.sqf; the git log)", read: 2026-11-04 }
  - { id: aur-code, resource: "https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/functions/fn_advancedUrbanRappellingInit.sqf (commit b58e701 of 2017-07-21, the latest on master, MIT)", read: 2026-11-04 }
  - { id: aur-readme, resource: "https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/README.md (Features and Directions)", read: 2026-11-04 }
  - { id: wiki-hog, resource: "https://web.archive.org/web/20250417154627/https://community.bistudio.com/wiki/hideObjectGlobal (oldid 369350)", read: 2026-11-04 }
  - { id: wiki-spw, resource: "https://web.archive.org/web/20250420073247/https://community.bistudio.com/wiki/setPosWorld (oldid 319694)", read: 2026-11-04 }
  - { id: wiki-es, resource: "https://web.archive.org/web/20250420193709/https://community.bistudio.com/wiki/enableSimulation (oldid 353139)", read: 2026-11-04 }
  - { id: user-1104, resource: "human:casvanluijtelaar, the user's words of 2026-11-04, relayed by the coordinator", read: 2026-11-04 }
  - { id: user-1216, resource: "human:casvanluijtelaar, the user's words at M05's in-game check of 2026-12-16 (plan/milestones/m05.md, G7 results), relayed by the coordinator", read: 2026-12-16 }
  - { id: aur-anims, resource: "https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/cfgAnimations.hpp and config.cpp (commit b58e701, MIT)", read: 2026-12-16 }
  - { id: ag-rappel, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling/blob/54fcf86819f7220c3f55dd362ff3f648a6295767/addons/grappling/functions/fnc_rappel.sqf (commit 54fcf86)", read: 2026-12-16 }
  - { id: r03, resource: "research/03-player-complaints.md", read: 2026-11-04 }
  - { id: r04, resource: "research/04-engine-ropes.md", read: 2026-11-04 }
  - { id: r05, resource: "research/05-engine-player-on-rope.md", read: 2026-11-04 }
  - { id: r06, resource: "research/06-engine-multiplayer.md", read: 2026-11-04 }
  - { id: r07, resource: "research/07-engine-edge-detection.md", read: 2026-11-04 }
  - { id: r12, resource: "research/12-rules-and-licenses.md", read: 2026-11-04 }
  - { id: m00, resource: "docs/milestones/m00.md (SPK-01, its follow-up, and SPK-02)", read: 2026-11-04 }
  - { id: frs, resource: "spec/04-functional-requirements.md (ROPE-01, ROPE-09, ROPE-10, CLB-02, CLB-11, CLB-12, CLB-13 and the values of section 1)", read: 2026-11-04 }
---

# The predecessor, Advanced Grappling

Advanced Grappling is a Steam Workshop mod for Arma 3 by the account `supercas240`, item 3123207499[^ws-live]. It is posted on 26 Dec 2023 and last updated on 22 Feb 2026[^ws-api]. On 30 Oct 2026 its page says it is removed for violating the Steam Community & Content Guidelines[^ws-live].

All dates below are UTC, taken from the timestamps the Steam API and the comment feed return[^ws-api][^ws-comments]. The Workshop page shows the same moments in US Pacific time[^ws-notes].

## 1. What the mod did

### Items

The Workshop description names two items[^ws-live]:

- **A grappling hook grenade that is thrown.** "Grappling hooks that are thrown, when correctly hooked to an edge leave a rope behind that can be climbed."[^ws-live]
- **A 40mm grappling hook grenade** "that can be launched using any base game compatible grenade launcher"[^ws-live].

The repository adds the details of the last release[^repo]:

| | Thrown hook | 40mm round |
|---|---|---|
| Magazine class | `Grenade_Grappling_Hook` | `1Rnd_Grappling_Hook_shell` |
| Display name | Throwable Grappling Hook | 40 mm Grappling Hook Round |
| Description | "Throwable grappling hook with 100m rope" | "40mm grenade launcher shell that launches a grappling hook" |
| Mass | 16 | 14 |
| How it is used | a new muzzle on the standard Throw weapon | magazine wells `CBA_40mm_M203` and `UGL_40x36` |
| Model | the vanilla white flare model | the vanilla UGL slug model |

Both deal no damage and live 10 seconds in flight; the 40mm round leaves the barrel at 45 m/s[^repo]. Each carries its own `launch.ogg` and `impact.ogg` sound[^repo]. There is one rope length for both, 100 m, and no short or long version[^repo].

The README describes the behaviour the author intended: on landing, the mod searches around the impact point for an edge within 1.5 m; if it finds one, a rope hangs from it down to the player's position; if not, the rope falls to the ground at the landing point[^repo]. The README is the author's description, not a test; players report it failing (section 3).

### Actions and keys

Two scroll-menu actions, near a deployed rope[^repo]:

- **Climb rope**, on a rope attached to an edge. It hands the player to Advanced Urban Rappelling (AUR), which does the climbing.
- **Pick up rope**, on any rope. It removes the rope and gives the magazine back.

The mod adds no keybinds of its own[^repo]. Climbing up, down and over the top are AUR's controls (inference: the mod hands climbing to AUR[^repo]). The author tells a player to "double tap control" (2024-03-23)[^ws-comments], in answer to a request to put the weapon away while climbing (section 4).

### Settings

The last release has no settings: its CBA settings file is empty[^repo].

### Dependencies, optional addons and supported mods

- **Required:** Advanced Urban Rappelling (Workshop 730310357), listed as a Required item on the page[^ws-wb], and CBA_A3[^ws-live][^repo]. The description says "CBA and Advanced urban rappelling are required to run this mod"[^ws-live].
- **Optional:** ACE3. "has optional support for ACE throwing (recommended so you can aim where you throw your grappling hooks)"[^ws-live]. The repository puts this in a separate addon, `compat_ace`, that lists `ace_main` in `requiredAddons`[^repo].
- **Minimum game version:** Arma 3 2.14[^repo].
- No other mod is named as supported[^ws-live][^repo].

### Versions released

| Date (UTC) | Change note, verbatim[^ws-notes] |
|---|---|
| 2023-12-26 13:04 | "initial release" |
| 2023-12-26 13:29 | (no text) |
| 2025-11-03 19:38 | "fixed warning for missing paa file on startup" |
| 2026-02-22 17:44 | "- add support for throwing multiple grappling hooks - add support for picking up thrown grappling hooks - add support for climbing other peoples ropes in multiplayer - known issue: duplictae rope visible when climbing" |

The packed size grows from 423,647 bytes before the last update[^ws-wb] to 484,834 bytes after it[^ws-api]. The repository's version file says 0.1.0 and `mod.cpp` says "0.0.0"[^repo]. The repository's history starts on 2024-12-13 from a mod template, so it does not hold the 2023 release[^repo-meta].

Two demonstration videos are linked from the page, "Arma 3 - Advanced Grappling Demo" and "ag demo", both by the YouTube channel Art of War[^yt][^ws-wb][^ws-live]. Its three preview images are in-game screenshots of a soldier on a rope against a building, aiming a rifle[^ws-live].

Reach: 3,784 current subscribers and 369 collections in Dec 2025[^ws-wb]; 9,265 lifetime subscribers, 290 lifetime favourites and 5,836 views by Oct 2026[^ws-api]; 49 ratings shown as four stars[^ws-live].

## 2. What the author said about multiplayer, dedicated servers, ACE and licensing

- **Multiplayer:** the only statement is the last change note: "add support for climbing other peoples ropes in multiplayer", with the known issue "duplictae rope visible when climbing"[^ws-notes]. Before 22 Feb 2026, nothing the author wrote says other players can climb a rope (inference: until then only the thrower could).
- **Dedicated servers:** the author says nothing on the page, in the change notes or in the comments[^ws-live][^ws-notes][^ws-comments]. The repository README states the ACE addon "is skipped entirely by the engine" when ACE is absent[^repo]. A player reports the opposite on a dedicated server (section 3).
- **ACE:** ACE throwing is optional and recommended for aiming[^ws-live].
- **Licensing:** the Workshop page states no license[^ws-live]. Two players ask, and no answer from the author is in the comments: one asks to put the PBOs in a community modpack with credit (2024-01-03), another asks "what's the license on this? can i modify and repack while giving credits?" (2026-03-25)[^ws-comments]. The repository holds the text of the GNU GPL v2 in `LICENSE`, without a notice in the README or the mod naming it; GitHub reports the license as "Other"[^repo][^repo-meta]. AUR, which the mod builds on, is MIT licensed[^aur].

## 3. Complaints and bug reports

The comment feed holds 25 comments, the change notes 4 entries, and the Discussions tab 0 threads[^ws-comments][^ws-live]. The GitHub repository has no issues and no forks[^repo-meta]. Every complaint, quoted with its date[^ws-comments]:

### Multiplayer

- 2025-04-06: "not sure why but i cant get off the rope, cant climb over the edge either, no options come up on the interaction menu. any ideas?" No answer from the author.
- 2026-08-01: "Can't get the scroll action to appear in MP through any hosting/config means, not sure if this is something new, an AUR thing in general. or my own incompetence." No answer from the author.

Two independent players report missing actions; one says it is multiplayer (CTL-03). The author does not confirm or fix it.

### Dedicated server

- 2026-03-01: "The last update declared a dependency on ACE which was preventing our dedicated server from starting up. Would it be possible for you to add "skipWhenMissingDependencies = 1;" to the ag_compat_ace addon to explicitly make that addon optional?" No answer from the author; the repository's last commit is 2026-02-22, so no fix follows[^repo-meta].

### Compatibility

- 2024-01-10: "nvm I believe it is not compatible with advanced zip line" (the same player first wrote "I cant find the grappling hook item", 2024-01-09).
- 2024-02-24: a request for compatibility with "AUR Rework (link) and Advanced Zipline" (Workshop 1916062371 is linked); seconded by another player on 2024-03-05 ("I second the guy below").
- 2024-06-25: "is it possible to add support for ACE throwing? Im trying to do that myself but havent got lucky". ACE throwing is named in the description from the 2026 update[^ws-live]; it is not in the Dec 2025 description[^ws-wb].
- 2025-08-28: "can you make this mod compatible whit the animated grenade throw mod?" No answer.

### Controls

- 2024-08-15: "thrown grenade doesn't seem to work". Another player answers on 2024-08-28: "The thrown grenade works when you just hit G or double-tap G if you have that mapped." The hook sits on the Throw weapon, so the player has to cycle to it as to a grenade type (inference from[^repo]).
- 2024-01-05: "maybe an option to put the weapon away when you climb.....looks silly otherwise." The author answers "double tap control" (2024-03-23).

### Physics and function

- 2026-02-27: "handheld grapples don't work anymore, they just attach to the wall and hang there - no actual grappling occurs". This follows the 2026-02-22 update. No answer.
- The author's own known issue, 2026-02-22: "duplictae rope visible when climbing"[^ws-notes].

### Errors on start

- 2025-05-19: "I keep getting a warning about picture_logo_advanced_grappling_ca.paa not found when loading". The same player follows up on 2025-05-20 with a guess about packing.
- 2025-06-01: "an error message appears: picture logo_advanced_grappling_ca.paa not found."
- **Confirmed and fixed** by the author: change note 2025-11-03, "fixed warning for missing paa file on startup"[^ws-notes], and comment 2025-11-03, "the issue with the missing PAA should now be resolved."

### What the author confirmed or fixed

| Report | Author's response |
|---|---|
| Missing logo PAA on start | fixed, 2025-11-03[^ws-notes] |
| Weapon not put away while climbing | workaround, "double tap control"[^ws-comments] |
| ACE throwing support | added by 2026-02-22[^ws-live] |
| Others cannot climb a rope in multiplayer | the 2026-02-22 note adds it[^ws-notes] |
| Duplicate rope while climbing | named as a known issue, not fixed[^ws-notes] |
| Missing actions in multiplayer, hooks that hang without grappling, ACE addon blocking a server, animated throw mod, Advanced Zipline and AUR Rework | no response[^ws-comments] |

## 4. Praise and requests the requirements do not cover yet

Praise, quoted[^ws-comments]: "this. is. ♥♥♥♥♥♥♥. cool." (2023-12-28); "Awesome, thanks!" (2024-01-01); "Very cool mods, thanks!" (2024-08-28); "I do like this." (2026-08-01); "Batman AF." (2026-09-10). One player says throwing grappling hooks is "A feature I often wish was in Ghost Recon" (2024-01-03).

Requests the requirements do not cover[^ws-comments]:

- Compatibility with Advanced Zipline and AUR Rework, and one mod for "Rappelling, Grappling and Zipline" (2024-02-24). No requirement names other rope mods.
- Attaching medical stretchers to a rope (2024-02-24).
- Permission to repack the PBOs in a community modpack (2024-01-03) and to modify and repack with credit (2026-03-25). GEN-03 gives the license; no requirement says that repacking is allowed or how credit is given.
- A player could not find the item (2024-01-09). ITM-03 covers the Arsenal and crates; nothing says how a new player learns the item exists or how to select it for throwing.

## 5. Removal

**What Steam says**, on the item page and its change notes page on 30 Oct 2026[^ws-live][^ws-notes]:

> This item has been removed from the community because it violates Steam Community & Content Guidelines. It is only visible to you. If you believe your item has been removed by mistake, please contact Steam Support.

The message names no rule. The page, the change notes and the comments stay readable[^ws-live][^ws-notes][^ws-comments]. On the same day the public Steam API still reports the item with `visibility: 0` (public), `banned: 0` and an empty `ban_reason`[^ws-api], so the API does not show the removal.

**When:** not stated anywhere read. The Wayback Machine holds one capture, on 2025-12-29, and it shows the item live with no removal message[^ws-wb]. The Wayback Machine holds no capture of the change notes, comments or discussions pages[^search]. Players keep commenting until 2026-09-10[^ws-comments]. The removal notice says the item is "only visible to you", so other players could not have found it to comment (inference). The removal then falls between 2026-09-10 and 2026-10-30 (inference, unconfirmed).

**Why:** neither the author nor any player says why on the page, in the change notes or in the comments[^ws-live][^ws-notes][^ws-comments]. No forum, Reddit or other post about the removal turned up[^search]. Steam's guidelines say a removal "Generally" comes with "a notification ... with further information and an option to contact support"[^steam-rules]; that notification goes to the author's account and is not public.

## 6. The Steam rules that can remove an item

The rules read, in their own words:

- **Rules and Guidelines for user-uploaded content**, which apply to "workshop items"[^steam-rules]:
  - "Don't upload inappropriate content", with the examples "Real or disturbing depictions of violence", "Content that exploits children in any way" and "Sexually explicit content. This does not forbid game content posted in its own game hub."
  - "Don't bypass Steam's Mature Content Preferences"
  - "Don't upload content that you don't have the rights to"
  - "Don't upload images of other people without their permission"
  - "Don't use content to harass, abuse, or otherwise disparage others"
  - "Don't advertise commercial content"
  - "Make sure the content you post matches the space where it is posted."
  - Enforcement: "Steam moderators review reported content in conjunction with these guidelines", and the examples "are not comprehensive". "Content in violation of these guidelines will be removed from Steam."
- **Steam Online Conduct**[^steam-conduct], among others: "Upload or post illegal or inappropriate content"; "Disrupt or damage other users' computers", for example "uploading or linking to malicious software such as a virus or Trojan horse"; "Violate others' intellectual property rights", for example "uploading materials that you do not own the rights to; using another's trademark or copyrighted material"; "Engage in commercial activity", for example "posting advertisements" and "begging".
- **Steam Subscriber Agreement**[^ssa]: section 4.A binds every user to the Online Conduct rules. Section 6.B: Valve "reserves the right, but not the obligation, to restrict or remove Workshop Contributions for any reason." Section 6.D: the uploader warrants "sufficient rights in all User Generated Content" and that "the Workshop Contribution was originally created by you (or ... by you and the other contributors ...)".

Which could apply to this mod. Each is `(inference)`; no source names the cause.

| Candidate | Rule | What points to it | What points against it |
|---|---|---|---|
| Sounds or other assets the author did not make | "content that you don't have the rights to"[^steam-rules]; IP rule[^steam-conduct]; SSA 6.D[^ssa] | The 2026 release adds `launch.ogg` and `impact.ogg` with no stated origin[^repo]. | Nothing shows where they come from. (inference) |
| Code of another mod shipped as the author's | SSA 6.D "originally created by you"[^ssa] | The mod overrides AUR's rappel function and builds on a template from another group (`author = "ArmaForces"`, a foreign `publishedid` in `meta.cpp`)[^repo]. | AUR is MIT[^aur], which permits reuse with its notice. (inference) |
| A file flagged as malicious | Online Conduct, malicious software[^steam-conduct] | The build config lists `armaforces_NEW_MOD_SNAKE_x64.dll`, a native extension, among files to pack[^repo]. | The DLL is not in the repository, so it was probably never packed (inference); the item's files were not inspected. |
| Preview images | inappropriate or misleading images[^steam-rules] | none | The three previews are plain in-game screenshots[^ws-live]. (inference) |
| Links, donations, adverts | commercial content[^steam-rules][^steam-conduct] | none | The description has no links or donation requests[^ws-live]. (inference) |
| A report by another party, such as a rights claim | reports reviewed by moderators[^steam-rules] | Removal comes after reports are reviewed[^steam-rules]. | Nothing shows a report. (inference) |
| Any reason | SSA 6.B[^ssa] | Valve may remove without naming a rule. | — |

What the new mod must avoid to stay listed (inference): ship only assets it made or holds a written license for, with their origin recorded; ship no native DLL; keep previews to its own in-game screenshots; put no links or donation requests in the description; and state its license on the page.

## 7. Copies, re-uploads and forks

- The GitHub repository has no forks[^repo-meta]. A GitHub code search for the mod's magazine classes finds only that repository[^search].
- Web searches find no re-upload, mirror or fork of Advanced Grappling, and no Reddit or Bohemia forums thread about it[^search]. A Steam Workshop search could not run: steamcommunity.com rate-limited every request but two (unconfirmed).
- Two players ask to repack it, one for a modpack and one to modify it; neither reports doing so[^ws-comments].
- A different mod, "Grappling Hook/Zipline Gun" (Workshop 2109344540), turns up in searches. It is not a copy and belongs in topic 2[^search].
- No copy claims a license, because no copy was found. The only license text is the GPL v2 file in the repository[^repo].

## 8. How the climber moves on the rope

The user wants the climber on the rope to behave as in this mod: "imagine hanging off a rope, with its point fixed at the top, we need to have tension between the top and the player hanging on it, and then slack from the player to the bottom, the player can move around, but gravity is going to want to keep it centered under the top." The user also decides that "the old repo's code is trash, we should not reuse it, but it can serve as reference for ideation", and names what the model allows: "swinging through a window, reaching a balcony to the side mid climb, ..."[^user-1104] (2026-11-04).

So this section reads the code as a description of a behaviour and its ideas. **Nothing of its motion is reused, by the user's decision**[^user-1104]: no line, no structure, no value taken as a default. How the climber aims, fires, switches weapons, looks around and uses the scroll menu is the exception, by the user's decision of 2026-12-16[^user-1216]: section 8.10. Where it fails or is poorly built, that is written down where it teaches something. Every script that puts a player on the rope, moves them, or draws the rope was read at the latest commit, `54fcf86`, which is the commit section 1 read[^ag-code]. The motion is not the mod's own: `fnc_rappel.sqf` is Advanced Urban Rappelling's `AUR_Rappel`, changed in a few places, and its animation, actions and helpers are AUR's functions, so AUR was read beside it[^ag-code][^aur-code]. Line numbers below are of `addons/grappling/functions/fnc_rappel.sqf` unless another file is named.

### 8.1 What runs where

- **Getting on.** "Climb rope" is a player action, added once on the client (`XEH_postInitClient.sqf` 6–17). It finds any of the mod's anchors within 20 m that is not in use, and the nearest rope segment within 2 m of the player (`fnc_getClosestRope.sqf` 14–38), and calls `fnc_rappel` with the anchor's position, its stored facing and its rope length, starting at that segment (`fnc_rappelAction.sqf` 11–20)[^ag-code]. A player can take the rope anywhere along it.
- **Which machine.** Everything runs on the climber's own client, in one scheduled loop: `while {true}` with `sleep 0.01` (124–227). The physics, the keys, the ropes and the helpers are all made and moved there[^ag-code]. The server runs nothing of the climb (inference from the code: no server call but hiding objects and sounds).
- **How often.** At most once a frame and often less. The step is measured with `diag_tickTime`, and a step longer than 1 s counts as no time (126–131)[^ag-code]. Scheduled scripts share 3 ms a frame and can be paused at any point[^r06], so the step rate depends on the load on that client (inference).
- **Who may climb.** The client sets `AG_is_Being_Used` on the anchor as a public variable and hides the rope (18–19)[^ag-code]. No server check stands behind it, so two players who press at the same moment can both get on (inference). Research found that the claim has to be one unscheduled function on the server[^r06].

### 8.2 How the player is held

- Each step puts the player at a computed point with `setPosWorld`, 0.6 m below it, and sets their velocity to zero (219–221)[^ag-code]. `setPosWorld` places an object by its model centre and has a global effect[^wiki-spw].
- The ropes hang from a hidden helper, not from the player: a `B_UAV_01_F`, the Darter drone, put at the computed point plus 0.1 s of its velocity and turned the way the player faces (36–41, 216–217). AUR uses a hidden static AA launcher for the same job (`AUR_Rappel`)[^ag-code][^aur-code].
- The player faces the wall once, at the start (62). After that the loop reads the player's own facing and does not set it[^ag-code].
- AUR's `AUR_Enable_Rappelling_Animation` plays AUR's own hanging states (`AUR_01_Idle`, `AUR_01_Aim` and their pistol versions), keeps them with an `AnimChanged` handler, and writes the state to a public variable. **On every other machine it switches the climber's simulation off** and plays that state again every 0.1 s, under the comment "Temp work around to avoid seeing other player as standing"[^aur-code]. `enableSimulation` acts only on the machine it runs on[^wiki-es].

What it teaches: a velocity of zero gives other machines nothing to predict with. Research found a hold by a position each frame "jittery and glitchy" to a watcher on a dedicated server, and `setVelocityTransformation`, which carries the velocity, smooth[^r05][^m00]. Hiding a remote unit's simulation and forcing its animation is the sign that the state did not reach other machines by itself (inference).

### 8.3 The model: a weight on a rope that can go slack

In plain words: the climber is a single point with a velocity. Each step adds gravity, the drag of the air and any push from the keys, and moves the point. A rope from the anchor cannot be longer than its length, so the point may fall toward the anchor or sit closer to it, but never get further away. A ball of 0.85 m around the point keeps it out of walls. Nothing else holds the climber. Swinging, and coming back to hang under the anchor, are what such a point does under gravity on a rope; the code writes no swing.

- **Gravity and drag.** Acceleration = gravity `[0, 0, -9.8]` + (wind − velocity) × 9.8/53 + the wall-walk push (64, 133–139)[^ag-code]. The middle term is a drag in proportion to the speed through the air, 0.185 per second. It gives a fall that tops out at 53 m/s, and it lets the wind push the climber (inference from the numbers). It is the only damping. A swing loses half its speed in about 3.7 s (ln 2 / 0.185, inference).
- **The rope.** When the new point is further from the anchor than the top rope's length plus 1 m, it is put back on that sphere, and the part of the velocity along the rope is removed (142–146)[^ag-code]. That is a rope that goes slack when the climber moves toward the anchor and pulls tight when they move away, with 1 m of give. With the rope tight, the climber is a pendulum. On a 10 m rope one swing out and back takes about 6.3 s, and on 20 m about 9 s (2π√(L/g), inference).
- **Keeping out of walls.** Thirty-three rays 0.85 m long go out from the point, eleven round each of three circles at right angles, in the `FIRE` LOD. Ropes, rope segments, and objects whose name has ` t_` or ` b_` in it (trees and bushes) are skipped. A hit moves the point back to 0.85 m from it along the ray, and the part of the velocity along the surface's normal is removed (148–170)[^ag-code]. A climber who swings into the wall stops dead against it and does not bounce (inference).
- **Is there a wall?** Walking and pushing off act only when a ray 1.15 m long, in the direction the player faces, hits something in the `GEOM` LOD that is not a rope, tree or bush (180–191)[^ag-code].
- **Walking the wall.** While A or D is held against a wall, a push of 1 m/s² acts sideways to the way the player faces (199–207)[^ag-code][^aur-readme]. Gravity pulls back toward the point under the anchor against it. With the rope tight, 1 m/s² against 9.8 m/s² holds the climber only about 6° off straight down, about 0.1 m sideways for each metre of rope (atan(1/9.8), inference). They get further only by swinging.
- **Pushing off.** Pressing and letting go of Sprint (Left Shift) against a wall adds a speed straight back from the way the player faces. A tap gives 2.5 m/s and holding it for 1.5 s gives up to 4.5 m/s (194–198)[^ag-code][^aur-readme]. With no drag, 2.5 m/s lifts the swing 0.32 m and 4.5 m/s lifts it 1.03 m (v²/2g). On a 10 m rope that takes the climber about 2.5 m and 4.5 m out from under the anchor (inference). They swing back and stop against the wall.
- **Climbing up and down.** The climber's point is joined to the anchor by the top rope, and a bottom rope hangs from them. W shortens the top rope by 0.3 m with `ropeUnwind` at 1 m/s and lengthens the bottom by as much. S lengthens the top by 0.1 m at 1.5 m/s and shortens the bottom (72–95)[^ag-code]. The rope sphere then pulls the climber up as the top rope shortens, and lets them fall as it grows (inference). Each step is a `KeyDown` event, so the climb speed depends on how often the key repeats on that machine (inference). AUR's own steps are 0.1 m at 0.3 m/s for W[^aur-code]. Climbing up is not slowed by load, and has no stamina.
- **Getting off.** AUR's "Climb To Top" shows when the top rope is 1 m long or less, and teleports the player to the point the climb began from. In this mod that is the anchor's position at the lip, not a point over it (260–263)[^ag-code][^aur-code]. AUR's "Detach Rappel Device" stops the loop. If there is a surface within 5 m below, the player is teleported onto it with damage off for 2 s, so they take no fall damage. If not, they fall (229–258, 285–287)[^ag-code]. This mod removed AUR's end on reaching the ground and when the bottom rope runs out (225, against AUR's 589)[^ag-code][^aur-code], so a climber at the bottom stays held until they use the action (inference).

### 8.4 How the rope is drawn

- **The rope nobody is on** is an engine rope, made on the thrower's client. It runs from a hidden drone at the lip to a hidden can at the thrower, and the can is then deleted, so the bottom hangs free. It is the distance to the thrower plus 5 m long (`fnc_spawnRope.sqf` 52–94)[^ag-code]. A hook that does not catch makes its drone fall by damaging it and taking its fuel (`fnc_spawnRope.sqf` 79–84)[^ag-code].
- **While someone climbs**, that rope is hidden (19) and two new engine ropes are made on the climber's client: the **taut part**, from the climber's helper to a hidden can at the lip with simulation off, as long as the distance from the lip to where they got on; and the **slack part**, from the helper down, with a free end, for the rest of the length (45–51). Climbing moves length from one to the other with `ropeUnwind`. At the end both are destroyed and the first rope is shown again (265–271)[^ag-code]. The taut part is straight only while the climber is at the full length plus the 1 m give. Closer in, it sags (inference).
- **What other machines see.** `ropeCreate` has a global effect, so both ropes reach every machine[^r04]. Every machine, however, simulates a free end itself: in this repository's tests two clients and the server put it up to about 25 m apart[^r04]. No engine rope was drawn alike on every machine, and `ropeUnwind` put rope points at the map origin, on the server and on clients[^m00]. The first rope is hidden by sending `hideObjectGlobal` for each segment to every machine (`fnc_setRopeVisibility.sqf` 13–22)[^ag-code]. That command is listed as running on the server[^wiki-hog], so only the server's call counts (inference). The author's own known issue after this release is "duplictae rope visible when climbing"[^ws-notes]. The code does not show which of these causes it.
- **Helpers.** Each rope and each climber has a hidden drone, and each anchor a hidden can[^ag-code]. AUR's hidden launcher helper tripped BattlEye and was picked up by ACE as a real static weapon[^r03]. A drone is a vehicle of a side as well (inference).

### 8.5 Values

| What | Value | Where[^ag-code] |
|---|---|---|
| Gravity | 9.8 m/s² | 64 |
| Drag, in proportion to speed through the air | 9.8/53 = 0.185 per s (top speed 53 m/s) | 136 |
| Give in the rope beyond the top rope's length | 1 m | 142 |
| Keep-out ball round the climber's point | 0.85 m radius, 33 rays, `FIRE` LOD | 148–170 |
| Wall needed for walking and pushing off | a `GEOM` surface within 1.15 m ahead | 182–183 |
| Wall-walk push | 1 m/s² sideways | 200, 203 |
| Push off | 2.5 m/s for a tap, up to 4.5 m/s for a 1.5 s hold | 195 |
| Climb up | 0.3 m a key event, `ropeUnwind` at 1 m/s | 89–94 |
| Climb down | 0.1 m a key event, `ropeUnwind` at 1.5 m/s | 78–83 |
| Climber below the computed point | 0.6 m | 219 |
| Helper's lead | 0.1 s of velocity | 216 |
| Loop | `sleep 0.01`, a step over 1 s counts as none | 129–131, 226 |
| Reach to grab a rope | 2 m from a segment, anchors within 20 m | `fnc_getClosestRope.sqf` 14, 22 |
| Rope length | distance to the thrower + 5 m; the engine caps a rope at 100 m[^r04] | `fnc_spawnRope.sqf` 52 |
| Teleport down on detach | a surface within 5 m below; damage off 2 s | 232–247, 285–287 |

### 8.6 Where it fails or is poorly built

From the reports in section 3, and from reading the code:

- **A second rope while climbing** (the author's known issue)[^ws-notes]: the rope nobody is on is hidden and a pair of new ropes is made. One rope, drawn the same from the same state on every machine, has no second rope to hide (inference).
- **No way off, no climb over** (2025-04-06)[^ws-comments]. The actions are AUR's player actions, which AUR's client loop adds again every 5 s[^aur-code]. Reaching the ground does not end the climb in this mod (225)[^ag-code]. "Climb To Top" teleports to the lip, not over it[^ag-code]. Research found that actions added only to the player are lost on respawn[^r06].
- **Climb speed from the key repeat.** One step per key event (72–95)[^ag-code], where the spec sets speeds[^frs].
- **The wall push is not cleared when the wall is lost.** With A or D still held after swinging off the wall, the last push stays on, because the push is cleared only when no key is down (199–214)[^ag-code]. The climber keeps speeding sideways through the air.
- **Only one handler is removed.** The `KeyDown` handler is removed at the end, the `KeyUp` handler never is, so each climb leaves one more behind (281–283)[^ag-code]. AUR has the same fault[^aur-code].
- **Damage is switched off to land.** Detaching within 5 m teleports the player to the ground with damage off for 2 s (245–247, 285–287)[^ag-code], where CLB-02 keeps the game's own fall[^frs].
- **Names decide what is a wall.** Trees, bushes and ropes are told apart by their names as text (162, 188)[^ag-code]; a building whose name holds ` t_` or ` b_` is walked through (inference).
- **The keep-out ball is 1.7 m across.** No opening narrower than that lets the climber's point through, so the climber cannot swing in through a window (inference from 148–170). It uses `FIRE` geometry, and `lineIntersectsSurfaces` checks one LOD only[^r07], so what is a wall to it depends on each model's fire geometry (inference).
- **Everything on the client.** The claim, the hold and the ropes are the climber's machine's, with no check on the server[^ag-code], against what research found the mod needs[^r06].
- **A position with no velocity** each step, and other machines that turn the climber's simulation off[^ag-code][^aur-code]: what a watcher sees is the step, not the motion (inference)[^r05].

### 8.7 What fits this repository's constraints

| Idea | Fits? |
|---|---|
| The climber as a point under gravity and drag, on a rope that can go slack but not longer, kept out of walls | **Fits, as a model.** It is what the user describes[^user-1104]. Its output is a position and a velocity each frame, which is what `setVelocityTransformation` takes; SPK-02 held a climber with it on their own machine, smooth to watchers and a late joiner[^m00][^r05]. The step would run each frame, unscheduled, with the frame's time, not in a scheduled loop with `sleep` (inference). |
| Moving the climber with `setPosWorld` and zero velocity | **Does not fit.** A position each frame looked "jittery and glitchy" to a watcher[^r05]. |
| Running it on the climber's own client | **Fits.** The unit is local there; research recommends the climber's machine move its own unit within a range the server grants[^r05][^r06]. The claim and the range stay with the server[^r06]. |
| A wall kept out by script | **Needed.** A body held by `setVelocityTransformation` passes through a ledge; the hold does not keep it out of a surface[^m00]. The 0.85 m ball and the name filters are the predecessor's way, not a need (inference). |
| Two engine ropes, taut and slack, made by the climber's client | **Does not fit.** No engine rope is drawn alike on every machine, and `ropeUnwind` puts points at the map origin[^m00][^r04]. |
| Taut from the anchor to the hands, slack below them | **Fits the drawn rope.** The posed rope of ROPE-01 already runs taut from the lip to the hands and hangs from the hands down[^frs][^m00]. Posed from the hands each machine sees, a swinging climber holds a slanted rope on every machine (inference). The slack part swinging is ROPE-09, M14's work[^frs]. |
| Gravity keeping the climber under the anchor | **Not in the spec as written.** CLB-11 moves the climber sideways at a set speed and keeps them where they stop, within 30° of straight down; CLB-12 swings them out to 1.5 m and back in 2 s[^frs]. Both are movements the script sets, not the result of a swing. A climber who lets go of the keys does not drift back under the anchor (inference). |
| Hidden vehicles as helpers | **Not needed.** The drawn rope needs no helper vehicle[^m00], and a hidden vehicle helper drew BattlEye and ACE faults in AUR[^r03]. |

### 8.8 What the model allows, and what the engine makes easy or hard

The user's two cases come first[^user-1104]. Each says what the research already holds.

| Use | What the swing gives | What the engine and the research say |
|---|---|---|
| **Swinging in through a window** | Push off, swing back, and let go at the window, or swing until the climber's body is in the opening and step off. | Letting go ends the hold and the engine's own physics carries the body on with the velocity it has, with the game's own fall damage[^r05][^frs] (CLB-02), so a let-go in mid-swing is the engine's jump. The keep-out test must see the window as an opening: glass and wire are found by `GEOM`, not by every LOD[^r07], and a keep-out wider than the opening blocks it (8.6). The rope from the lip to the hands runs through the wall above the window once the climber is inside. The posed rope does not collide with buildings (ROPE-01), and engine ropes do not collide with buildings either[^r04][^frs]. |
| **Reaching a balcony or ledge to the side mid-climb** | Walking the wall and pushing off build up a swing that reaches further sideways than the walk alone. | CLB-11 caps the sideways reach at 30° from straight down, 0.58 m for each metre below the lip, and the server grants that range[^frs]. A ledge further out is out of reach as the spec stands. Stepping off onto it needs the room check that the climb over at the top uses: a clear space above the lip for a crouching player, which research proposes as 1.0 m high, 0.8 m deep and 0.6 m wide[^r07][^frs] (CLB-08). CLB-13 already stops a climber on a lower top the rope lies over[^frs]. A top to the side is not one. Railings, and whether roofs and balconies are thick enough to find, are open in research[^r07]. |
| **Bounding down the face** | Push off and climb down at once. | CLB-12 already says this[^frs]. The swing needs no extra part for it. |
| **Swinging round a corner or along a face** | A swing that starts against one face carries on past its end. | The keep-out test has to cover more than the one face, as the predecessor's rays all round do[^ag-code]. The server's range would then include the corner (inference). |
| **Swinging under an overhang onto the lower roof below it** | Drop below the lip of a lower roof, swing in under or over it. | ROPE-10 lays the rope over lower lips[^frs], and the rope then pivots at that lip, not at the anchor (inference). |
| **Hanging still, then the wind or a hit** | A weight on a rope sways with the wind and settles. | The predecessor's drag carries the wind[^ag-code]. A hit is taken while held[^m00]. Neither is in the spec (inference). |

For locality, every case is the same: the swing runs on the climber's own machine and reaches the others as the unit's motion, which `setVelocityTransformation` keeps smooth[^m00][^r05]. The rope is posed on each machine from the hands that machine sees, so it follows[^m00]. Getting off into a building is a let-go or a step off, and the server sees it as the climber leaving the rope (inference).

### 8.9 License and reuse

- The repository holds the GNU GPL v2 text in `LICENSE` and names no license in its files[^repo]. Its author is the user, as the coordinator's brief of 2026-11-04 states; open question 1 below reached the same from the repository's owner[^repo-meta]. `fnc_rappel.sqf` is Advanced Urban Rappelling's `AUR_Rappel`, which is MIT, "Copyright (c) 2016 Seth Duda"; the copy carries no MIT notice[^ag-code][^aur-code]. The hanging states are AUR's, made by Mcruppert[^aur-readme], and live in AUR, which the predecessor required[^repo].
- The law would allow it: MIT code may go into the mod's GPL code with its notice kept[^r12], and the user may reuse their own code (inference). The rules say no: the mod is built new apart from the CBA and ACE3 macros, and other mods' code is read, not copied[^r12]. The user's decision of 2026-11-04 says the same of this code[^user-1104]. So none of its motion is copied, and the mod's code says in its own words what this section describes (inference from[^r12]).
- For how a player aims, fires, switches weapons, looks around and uses the scroll menu on a rope, the user lifts that rule on 2026-12-16: the mod bases its own on Advanced Urban Rappelling's, and may take its code (section 8.10)[^user-1216]. Code taken from it keeps its MIT notice, "Copyright (c) 2016 Seth Duda", in the file that holds it, as `research/12-rules-and-licenses.md`, section 1, allows MIT code in the mod's GPL code[^r12]. AUR's animations are Mcruppert's and are not part of that: the mod keeps its own states, which the user found good enough[^user-1216].

### 8.10 How the climber uses their weapons, looks around and uses the scroll menu

At M05's in-game check of 2026-12-16 the user, on a rope, could not use the scroll menu, switch weapons or look up and down, and turning round put their body into the containers. Their decision: "I think the existing grappling hook mode does a perfect job with the gun interactions, so we can base our solution in that"[^user-1216]. The predecessor's climber is Advanced Urban Rappelling's (section 8), so this reads both at the commits section 8 names.

- **The player is attached to nothing.** Each step puts the player with `setPosWorld` and sets their velocity to zero; the rappel device the ropes hang from is a separate hidden object, which the player is not attached to, turned each step the way the player faces (`fnc_rappel.sqf` 216–221)[^ag-rappel][^aur-code]. AUR's own loop does the same[^aur-code].
- **The player turns themselves.** The loop never sets the player's facing after the start; the wall walk and the push off act along the player's own `vectorDir`, which the game turns with the mouse (`fnc_rappel.sqf` 62; AUR's loop)[^ag-rappel][^aur-code].
- **The states are the game's standing weapon states.** AUR's hanging states inherit, through states of its own, the game's standing rifle state `AmovPercMstpSrasWrflDnon` and standing pistol state `AmovPercMstpSrasWpstDnon`, keeping their aiming, sights, fire and reload; its weapon-switch states inherit the game's prone switch states between rifle and pistol, with its own animation files[^aur-anims].
- **The actions keep the weapon keys and nothing else.** Its actions class inherits the game's `RifleStandActions` and empties every movement, stance, turn, ladder, adjust, gear, get over and weapon-on-or-off action, so the movement keys do nothing to the state; `PrimaryWeapon` and `HandGunOn` lead to its rifle and pistol states, which the game's own weapon keys take through its switch states, and the reload gesture is the game's[^aur-anims].
- **A state the game leaves for is taken back.** An `AnimChanged` handler puts the player back in AUR's aiming state of the weapon in hand whenever the game moves them to any state that is not AUR's[^aur-code].
- **The scroll menu is the player's own.** "Climb To Top" and "Detach Rappel Device" are `addAction` actions on the player, which the player chooses from the scroll menu while rappelling[^aur-code].

What it teaches, with section 8.2 and `research/05-engine-player-on-rope.md`: a player attached to an object does not turn, aim the weapon, use the sights or reload by their own mouse and keys, and their scroll menu does not open[^r05]; AUR's player, attached to nothing and in states of the game's standing weapon states, does all of them, which is what the user calls "a perfect job"[^user-1216] (inference). A position with no velocity is still what a watcher sees jump (section 8.2)[^r05]; the mod moves its climber itself with `setVelocityTransformation` and the swing's velocity instead (`spec/07-tech-stack.md`, C3).

## What this means for the spec

- **ITM-01:** The predecessor had two of the four ways, the thrown hook and the 40mm round; the grapple gun and the placed hook are new[^ws-live][^repo].
- **ITM-02:** The predecessor had one 100 m rope for every item, no short or long version[^repo].
- **ITM-03:** A player could not find the hook (2024-01-09)[^ws-comments]; the Arsenal and crate listing needs a recognisable name and picture.
- **THR-01:** Players thought the thrown hook did not work until told to cycle the throw with G[^ws-comments]; the spec should say how the hook is selected for a throw.
- **THR-02:** "they just attach to the wall and hang there - no actual grappling occurs" (2026-02-27)[^ws-comments] is the failure THR-02 and GUN-02 must exclude.
- **THR-03, GL-02, RET-01:** Pick-up of a missed or deployed hook arrives only in the last update[^ws-notes]; players had no way to get a hook back before it.
- **GL-01:** The predecessor used the `CBA_40mm_M203` and `UGL_40x36` magazine wells[^repo]; whether they cover RHS, CUP and 3CB is topic 10.
- **GUN-02:** Grounded in the 2026-02-27 report quoted under THR-02[^ws-comments].
- **CLB-01, CLB-06:** The predecessor gave climbing to AUR[^repo]; a player could not get off the rope or climb over the edge (2025-04-06)[^ws-comments].
- **CLB-09:** Grounded in the 2024-01-05 request to put the weapon away; the author's answer was a manual workaround[^ws-comments].
- **CTL-01, CTL-02:** The predecessor had only two scroll actions and no keybinds[^repo].
- **CTL-03:** Two independent players report missing actions; one says multiplayer, under any hosting[^ws-comments]. Confirmed by more than one player, never answered.
- **MP-01, ROPE-05:** The author's own known issue, a duplicate rope seen while climbing[^ws-notes], is a case for MP-01.
- **ROPE-04:** Other players could climb a rope only from 2026-02-22[^ws-notes].
- **GEN-01, US-046:** The predecessor never stated dedicated server support[^ws-live][^ws-notes].
- **GEN-03:** No license was stated on the page; two players asked and got no answer[^ws-comments][^ws-live]. The new page must state its license and what it permits (topic 12).
- **CMP-01, US-033:** The ACE addon stopped a dedicated server without ACE (2026-03-01)[^ws-comments]; the author's own README said it would not[^repo]. The spec should require that the server without ACE is tested, not assumed.
- **CMP-02, US-044:** Grounded in the 2025-08-28 request for the "animated grenade throw mod"[^ws-comments]; that mod's exact name and Workshop ID are not in the comment (topic 10).
- **CMP-04:** The predecessor required CBA[^ws-live].
- **CMP-05:** The missing logo PAA ran from at least 2025-05-19 to the fix on 2025-11-03[^ws-comments][^ws-notes].
- **CFG-01, CFG-02:** The predecessor had no settings at all[^repo].
- **US-013, SIG-01:** The predecessor had its own launch and impact sounds[^repo]; their origin is unknown, and the new sounds must be made new (see section 6).
- **Not covered:** compatibility with Advanced Zipline and AUR Rework, and permission to repack in modpacks[^ws-comments]. The spec should decide whether to name them, even as out of scope.
- **CLB-11, CLB-12, US-067:** The behaviour the user wants is a swing: a weight on a rope that goes slack toward the anchor, pulls tight away from it, is kept out of walls, and that gravity brings back under the anchor (section 8)[^user-1104]. CLB-11 and CLB-12 set the sideways move and the push off as fixed movements, out to 1.5 m and back in 2 s, staying where the player stops[^frs]. The two do not agree. The spec needs the user's choice between them (inference).
- **CLB-11:** The 30° sideways reach rules out a balcony or ledge further to the side, which the user names as a use (section 8.8)[^frs][^user-1104].
- **CLB-02, CLB-10:** Letting go mid-swing, with the velocity the climber has, is how a swing ends in a window or on a ledge. The predecessor's teleport to the ground with damage off is the case CLB-02 excludes[^ag-code][^frs].
- **CLB-08, CLB-13:** Stepping off the rope onto a ledge or into a window to the side needs the room check of the climb over, at a lip that is not the anchor's. No requirement offers it yet (section 8.8).
- **ROPE-01, ROPE-09, MP-01:** The predecessor's taut part and slack part are two engine ropes made by the climber's client. They do not meet MP-01 (SPK-01); the posed rope through the hands already gives the taut and slack parts on every machine[^m00].
- **CLB-01, MP-06:** The predecessor's hold, a position each step with zero velocity, is the one research found jittery to a watcher. The swing's position and velocity go into `setVelocityTransformation` each frame instead[^r05][^m00].
- **ROPE-04, AUTH-06:** The predecessor's claim is a public variable set by the client, with no server check[^ag-code].

## Open questions

1. Why exactly was the item removed? The moderation notice sent to the `supercas240` account should name the rule. The mod's repository belongs to the user's GitHub account and names `supercas240` as author[^repo-meta][^repo], so the user is likely the item's owner (inference) and can read that notice or ask Steam Support.
2. When was it removed? The window 2026-09-10 to 2026-10-30 is inference only.
3. Where do `launch.ogg` and `impact.ogg` come from, and does the published item contain any file not in the repository, such as a DLL? The item's files were not downloaded or inspected.
4. Why does the public Steam API still report the item as public and not banned[^ws-api] while its page says it is removed[^ws-live]?
5. The first 2023 release is not in the repository[^repo-meta]. What did it contain, and what did the change note of 2023-12-26 13:29 change (it has no text)[^ws-notes]?
6. Which "animated grenade throw mod" did the player mean (2025-08-28)[^ws-comments]? Topic 10 must name it.
7. Are there re-uploads on the Workshop? A Workshop search could not run because steamcommunity.com rate-limited the requests (unconfirmed).
8. Did the author ever answer the two repack and license requests outside the comments? Nothing public shows it.
9. Which drag, give and keep-out size make a swing feel right, and how far out a push off should take the climber? The predecessor's values (section 8.5) are AUR's guesses, not measured. Only an in-game check by the user can settle them.
10. What does a keep-out test of 30 or more rays cost each frame, on the climber's machine, with two climbers? Nothing measured it. PERF-05 bounds it.
11. Which LOD finds a window as an opening and a wall as a wall on vanilla, RHS, CUP and 3CB buildings, for a body swinging in? Research names `GEOM` for glass and wire[^r07]; no test has swung a player through a window.
12. Does a unit let go of mid-swing with `setVelocityTransformation`'s velocity carry on with that velocity under the engine's physics, as a let-go while sliding does? Test `player-leaves-rope` measured a downward velocity only[^r05].
13. Why does AUR switch the climber's simulation off on other machines and force their animation every 0.1 s? Its comment says other players saw the climber standing[^aur-code]. Whether a climber held by `setVelocityTransformation` in a custom state needs anything like it is open.

[^ws-live]: https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499
[^ws-wb]: https://web.archive.org/web/20251229000600/https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499&searchtext=
[^ws-notes]: https://steamcommunity.com/sharedfiles/filedetails/changelog/3123207499
[^ws-comments]: https://steamcommunity.com/comment/PublishedFile_Public/render/76561198065716698/3123207499/?start=0&count=50
[^ws-api]: https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/ (publishedfileids[0]=3123207499)
[^yt]: https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=-fTsuxwXqMA and ?v=5Q7g0oV9luc
[^repo]: https://github.com/casvanluijtelaar/Advanced-Grappling at commit 54fcf86819f7220c3f55dd362ff3f648a6295767
[^repo-meta]: https://api.github.com/repos/casvanluijtelaar/Advanced-Grappling (metadata, commits, issues, forks)
[^aur]: https://github.com/sethduda/AdvancedUrbanRappelling README.md
[^steam-rules]: https://help.steampowered.com/en/faqs/view/6862-8119-C23E-EA7B
[^steam-conduct]: https://store.steampowered.com/online_conduct/
[^ssa]: https://store.steampowered.com/subscriber_agreement/
[^search]: Web search, GitHub code search and Wayback CDX queries, 2026-10-30
[^ag-code]: https://github.com/casvanluijtelaar/Advanced-Grappling at commit 54fcf86819f7220c3f55dd362ff3f648a6295767, addons/grappling/functions/ and XEH_postInitClient.sqf
[^aur-code]: https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/functions/fn_advancedUrbanRappellingInit.sqf (`AUR_Rappel` 365–651, `AUR_Enable_Rappelling_Animation` 666–779, the actions 254–278 and 801–838)
[^aur-readme]: https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/README.md
[^wiki-hog]: https://web.archive.org/web/20250417154627/https://community.bistudio.com/wiki/hideObjectGlobal (oldid 369350)
[^wiki-spw]: https://web.archive.org/web/20250420073247/https://community.bistudio.com/wiki/setPosWorld (oldid 319694)
[^wiki-es]: https://web.archive.org/web/20250420193709/https://community.bistudio.com/wiki/enableSimulation (oldid 353139)
[^user-1104]: human:casvanluijtelaar, 2026-11-04, relayed by the coordinator
[^user-1216]: human:casvanluijtelaar, 2026-12-16, at M05's in-game check (plan/milestones/m05.md, G7 results), relayed by the coordinator
[^aur-anims]: https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/cfgAnimations.hpp (`CfgMovesBasic` actions and `CfgMovesMaleSdr` states)
[^ag-rappel]: https://github.com/casvanluijtelaar/Advanced-Grappling/blob/54fcf86819f7220c3f55dd362ff3f648a6295767/addons/grappling/functions/fnc_rappel.sqf
[^r03]: research/03-player-complaints.md, F6 and F7
[^r04]: research/04-engine-ropes.md, sections 2 and 5
[^r05]: research/05-engine-player-on-rope.md, sections 1, 2 and 8
[^r06]: research/06-engine-multiplayer.md, sections 2 and 5
[^r07]: research/07-engine-edge-detection.md
[^r12]: research/12-rules-and-licenses.md, "Other licenses with GPL-2.0" and "Licenses on the reference material the research reads"
[^m00]: docs/milestones/m00.md, SPK-01, its follow-up, and SPK-02
[^frs]: spec/04-functional-requirements.md
