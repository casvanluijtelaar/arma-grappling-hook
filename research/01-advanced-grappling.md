---
type: Research
title: The predecessor, Advanced Grappling
description: "What Advanced Grappling (Workshop item 3123207499) offered, what its author said, every player report on it, why and when it was removed, and which Steam rules could have applied."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:35:00+01:00 }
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

## Open questions

1. Why exactly was the item removed? The moderation notice sent to the `supercas240` account should name the rule. The mod's repository belongs to the user's GitHub account and names `supercas240` as author[^repo-meta][^repo], so the user is likely the item's owner (inference) and can read that notice or ask Steam Support.
2. When was it removed? The window 2026-09-10 to 2026-10-30 is inference only.
3. Where do `launch.ogg` and `impact.ogg` come from, and does the published item contain any file not in the repository, such as a DLL? The item's files were not downloaded or inspected.
4. Why does the public Steam API still report the item as public and not banned[^ws-api] while its page says it is removed[^ws-live]?
5. The first 2023 release is not in the repository[^repo-meta]. What did it contain, and what did the change note of 2023-12-26 13:29 change (it has no text)[^ws-notes]?
6. Which "animated grenade throw mod" did the player mean (2025-08-28)[^ws-comments]? Topic 10 must name it.
7. Are there re-uploads on the Workshop? A Workshop search could not run because steamcommunity.com rate-limited the requests (unconfirmed).
8. Did the author ever answer the two repack and license requests outside the comments? Nothing public shows it.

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
