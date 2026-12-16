---
type: Research
title: Rules and licenses
description: "What the GPL, Bohemia's EULAs and content rules and Steam's Workshop terms require of a new-built Arma 3 mod released under GPL-2.0 that requires CBA, uses ACE3 when present and compiles in their macros."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: cbalic, resource: "https://github.com/CBATeam/CBA_A3/blob/v3.19.0/LICENSE.md (tag v3.19.0, commit 1fb8cbcb1c81d6af09435f3cfa6d5989d1a2f5ac)", read: 2026-10-30 }
  - { id: cbareadme, resource: "https://github.com/CBATeam/CBA_A3/blob/v3.19.0/README.md (tag v3.19.0)", read: 2026-10-30 }
  - { id: cbaaddons, resource: "https://github.com/CBATeam/CBA_A3/tree/v3.19.0/addons (addons/*/license.txt and addons/main/script_macros_common.hpp, tag v3.19.0)", read: 2026-10-30 }
  - { id: cbaproject, resource: "https://github.com/CBATeam/CBA_A3/blob/v3.19.0/.hemtt/project.toml (tag v3.19.0)", read: 2026-10-30 }
  - { id: cbaoldreadme, resource: "https://github.com/CBATeam/CBA_A3/blob/v3.19.0/tools/CBA_README.txt (tag v3.19.0)", read: 2026-10-30 }
  - { id: acelic, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/LICENSE (tag v3.21.2, commit 2ba82d43019deaaabdb86901498c1c3d7467536f)", read: 2026-10-30 }
  - { id: acereadme, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/README.md (tag v3.21.2)", read: 2026-10-30 }
  - { id: aceproject, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/.hemtt/project.toml (tag v3.21.2)", read: 2026-10-30 }
  - { id: acemacros, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/main/script_macros.hpp and https://github.com/acemod/ACE3/tree/v3.21.2/include (tag v3.21.2)", read: 2026-10-30 }
  - { id: aceapl, resource: "https://github.com/acemod/ACE3/tree/v3.21.2/addons/apl (README.md and LICENSE, tag v3.21.2)", read: 2026-10-30 }
  - { id: acepromo, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/docs/wiki/user/promotional-material.md (tag v3.21.2)", read: 2026-10-30 }
  - { id: hemtt, resource: "https://github.com/BrettMayson/HEMTT/blob/v1.23.1/book/installation/arma3tools.md (tag v1.23.1)", read: 2026-10-30 }
  - { id: aplsa, resource: "https://www.bohemia.net/en/licenses/arma-public-license-share-alike (page marked Updated: 21/08/2026)", read: 2026-10-30 }
  - { id: apl, resource: "https://www.bohemia.net/en/licenses/arma-public-license (page marked Updated: 21/08/2026)", read: 2026-10-30 }
  - { id: aplnd, resource: "https://www.bohemia.net/en/licenses/arma-public-license-nd (page marked Updated: 21/08/2026)", read: 2026-10-30 }
  - { id: bilic, resource: "https://www.bohemia.net/en/licenses (page marked Updated: 18/09/2026)", read: 2026-10-30 }
  - { id: bifaq, resource: "https://www.bohemia.net/en/licenses/faq", read: 2026-10-30 }
  - { id: a3eula, resource: "https://www.bohemia.net/en/licenses/arma3-end-user-license (page marked Updated: 20/08/2026)", read: 2026-10-30 }
  - { id: tooleula, resource: "https://www.bohemia.net/en/licenses/bohemia-interactives-tools-end-user-license (page marked Updated: 20/08/2026)", read: 2026-10-30 }
  - { id: gcur, resource: "https://www.bohemia.net/en/community/game-content-usage-rules (page marked Updated: 21/08/2026)", read: 2026-10-30 }
  - { id: monet, resource: "https://www.bohemia.net/en/monetization", read: 2026-10-30 }
  - { id: ldp, resource: "https://www.bohemia.net/en/licenses/licensed-data-packages (page marked Updated: 20/08/2026)", read: 2026-10-30 }
  - { id: wiki, resource: "https://web.archive.org/web/20250210041054/https://community.bistudio.com/wiki/Meta:General_disclaimer (revision oldid=341406, last edited 25 May 2023; the live wiki answered 403 to scripted reads)", read: 2026-10-30 }
  - { id: ssa, resource: "https://store.steampowered.com/subscriber_agreement/ (last updated September 10, 2026)", read: 2026-10-30 }
  - { id: wla, resource: "https://steamcommunity.com/workshop/workshoplegalagreement/", read: 2026-10-30 }
  - { id: conduct, resource: "https://store.steampowered.com/online_conduct/", read: 2026-10-30 }
  - { id: steamrules, resource: "https://help.steampowered.com/en/faqs/view/6862-8119-C23E-EA7B (Rules and Guidelines For Steam: Discussions, Reviews, and User Generated Content; rendered copy cached 2026-10-29)", read: 2026-10-30 }
  - { id: ccby, resource: "https://creativecommons.org/licenses/by/4.0/legalcode.en", read: 2026-10-30 }
  - { id: ccbysa, resource: "https://creativecommons.org/licenses/by-sa/4.0/legalcode.en", read: 2026-10-30 }
  - { id: mit, resource: "https://opensource.org/license/mit", read: 2026-10-30 }
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: user, resource: "human:casvanluijtelaar, decisions recorded in research/00-plan.md", read: 2026-10-30 }
---

# Rules and licenses

This file answers topic 12 of the research plan. Every legal conclusion is marked `(inference)`. This is research for the spec, not legal advice.

The frame: the mod is released under the GPL, the license of CBA and ACE3[^user]. Everything in it is built new, and it uses CBA and ACE3 macros where it needs them[^user]. CBA is required and ACE3 is optional[^user][^req]. So the mod's author is the licensor of all its own content, and the only third-party material inside its PBOs is the CBA and ACE3 macro code its build expands.

## 1. The GPL

### CBA's and ACE3's exact terms

**CBA_A3 v3.19.0** (released 2026-08-11):

- The root `LICENSE.md` is the text of the "GNU General Public License ... Version 2, June 1991" and nothing else; it has no notice that applies the license "or any later version"[^cbalic].
- The README says "Licensed under GNU General Public License (GPLv2)"[^cbareadme].
- Each addon has its own `license.txt`. Most, including `main`, `events` and `xeh`, are the GPL version 2 text. `settings` and `keybinding` are "The MIT License (MIT) ... Copyright (c) 2014 CBA Project, Ryan Schultz"[^cbaaddons].
- The README also says: "Any addon which calls CBA-defined functions need not be licensed under the GPLv2 or released under a free software license. Only if it is directly including CBA code in the addon's binarized PBO or redistributing a modified version of CBA itself would it be considered derivative and therefore be legally required to be released under the terms of the GPL."[^cbareadme]

GPL-2.0 §9 says: "If the Program specifies a version number of this License which applies to it and 'any later version', you have the option of following ... that version or of any later version", and "If the Program does not specify a version number of this License, you may choose any version ever published"[^cbalic]. CBA names version 2 and does not add "any later version"[^cbalic][^cbareadme], so CBA's GPL code is GPL-2.0-only (inference).

**ACE3 v3.21.2** (released 2026-08-18):

- The LICENSE applies "the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version"[^acelic]. ACE3's own code is GPL-2.0-or-later.
- It adds a permission: "you are granted the right to redistribute any combination of the .pbo-files of the finished product without having to share your source code, as long as you do not modify the source code of the individual modules"[^acelic].
- It adds a condition: "When publishing a derivative of this product you may not use a name that might create the impression that your version is an official release"[^acelic].
- Some folders carry other licenses: `\addons\apl` is the Arma Public License, some sounds are CC BY 3.0, CC BY 4.0 and CC0[^acelic]. The `apl` folder's README reads "Assets licensed under Arma Public License (APL)"[^aceapl].
- ACE3's own macro header `addons/main/script_macros.hpp` begins with `#include "\x\cba\addons\main\script_macros_common.hpp"` and `#include "\x\cba\addons\xeh\script_xeh.hpp"`[^acemacros]. Anything that includes ACE3's macros therefore also includes CBA's GPL-2.0 macros (inference).

### Which GPL version fits

**GPL version 2** (inference). The mod's PBOs contain expanded CBA macro code, which is GPL-2.0-only. GPL-2.0 §2(b) requires the whole work to be "licensed as a whole at no charge to all third parties under the terms of this License"[^cbalic]. GPL-3.0 is not an option CBA's terms give, so a release under GPL-3.0 only would not fit (inference). ACE3's GPL-2.0-or-later code fits version 2 as well[^acelic].

The mod's own files can carry either:

- **GPL-2.0-only**, as CBA does[^cbalic][^cbareadme]; or
- **GPL-2.0-or-later**, as ACE3 does[^acelic]. ACE3 itself ships CBA's GPL-2.0-only macros inside its build[^acemacros]. Its distributed PBOs are therefore, in practice, available under version 2 (inference).

GPL-2.0-or-later keeps the mod's own code free to move to a later version if CBA ever relicenses, and costs nothing now (inference). Either choice is "the GPL" in the sense of the user's decision[^user].

Because the mod includes ACE3 macro code, it is a "derivative" of ACE3 in that part, and it must not use "a name that might create the impression that your version is an official release" of ACE3 (inference)[^acelic].

### What the GPL requires of a Steam Workshop release

From the GPL-2.0 text[^cbalic]:

- **License text and notices (§1).** "conspicuously and appropriately publish on each copy an appropriate copyright notice and disclaimer of warranty; keep intact all the notices that refer to this License and to the absence of any warranty; and give any other recipients of the Program a copy of this License along with the Program." CBA and ACE3 meet this by building their license file into the released mod folder: CBA's HEMTT project includes `"LICENSE.md"` and `"README.md"`, and ACE3's includes `"LICENSE"`, `"README*.md"` and `"AUTHORS.txt"`[^cbaproject][^aceproject]. The mod does the same: a `LICENSE` file in the mod folder, a copyright and no-warranty notice, and the same in the repository (inference).
- **Modified files (§2(a)).** "You must cause the modified files to carry prominent notices stating that you changed the files and the date of any change." This applies only if the mod ships a changed copy of a CBA or ACE3 file. Including their headers unchanged triggers no notice of this kind (inference).
- **The whole under the GPL (§2(b)).** Quoted above. The mod cannot add terms on top: §6 says "You may not impose any further restrictions on the recipients' exercise of the rights granted herein."
- **Source (§3).** Distribution "in object code or executable form" requires one of: "(a) Accompany it with the complete corresponding machine-readable source code"; "(b) Accompany it with a written offer, valid for at least three years, to give any third party ... a complete machine-readable copy of the corresponding source code"; or (c) passing on such an offer, "allowed only for noncommercial distribution"[^cbalic]. "The source code for a work means the preferred form of the work for making modifications to it", and for an executable work it includes "the scripts used to control compilation and installation"[^cbalic]. Also: "If distribution of executable or object code is made by offering access to copy from a designated place, then offering equivalent access to copy the source code from the same place counts as distribution of the source code"[^cbalic].

What that means on the Workshop (inference):

- Binarized config (`config.bin`), compiled SQF and binarized models are object code; the Workshop item is the "designated place".
- A link to a public repository at the release's tag is the common practice: CBA and ACE3 publish their source on GitHub, and their release file lists do not include source[^cbaproject][^aceproject]. Whether a link to another site meets "the same place" is not settled by the text.
- The safe options are (a) put the source in the Workshop item, or (b) put a written offer for the source in the mod's README; a repository link at the exact tag alongside either one keeps it usable.
- "Complete" source includes the CBA and ACE3 headers the build includes, and the build configuration. ACE3 does exactly this: it vendors CBA's `script_macros_common.hpp` and `script_xeh.hpp` into its repository under `include/x/cba/addons/`[^acemacros]. The mod's repository vendors the CBA and ACE3 headers it includes, unchanged, with their license files.
- **Attribution of the CBA and ACE3 macro code.** The GPL asks for notices kept intact, not for credit lines[^cbalic]. CBA's header carries "Authors: Sickboy ... and Spooner"[^cbaaddons]. Vendored unchanged, the headers keep those notices. The mod's README names CBA and ACE3 as the source of the included macros, with their licenses and links (inference).

**Steam's own terms and GPL §6.** SSA §6.B makes Workshop contributions "Subscriptions", whose recipients "will have the same rights to use your Workshop Contribution (and will be subject to the same restrictions)" as other Subscriptions[^ssa]. SSA §2.G forbids copying, distributing or modifying Content and Services "except as otherwise permitted under this Agreement (including any Subscription Terms ...)"[^ssa], and Subscription Terms include "an end user license agreement specific to a particular game, or terms of use specific to a particular product"[^ssa]. Read together, the GPL shipped with the item can be read as the item's Subscription Terms that permit copying (inference). If not, Steam's restrictions would be "further restrictions" under GPL §6 on the CBA and ACE3 code inside the item (inference). CBA and ACE3 themselves are distributed on the Workshop under the GPL (the ACE3 README points to Workshop subscriptions)[^acereadme]. Open question.

### Other licenses with GPL-2.0

| License | Into the mod's GPL code? | Shipped alongside as a separate file? |
| --- | --- | --- |
| MIT | Yes (inference). MIT permits "use, copy, modify, merge, publish, distribute, sublicense, and/or sell" with the notice kept[^mit]. CBA itself has MIT addons beside GPL ones[^cbaaddons]. | Yes. |
| CC0 | Yes (inference); no conditions to keep. | Yes; ACE3 ships CC0 sounds[^acelic]. |
| CC BY 4.0 | Not as GPL code (inference): the CC BY part stays CC BY[^ccby], and §2(b) wants the whole under the GPL[^cbalic]. | Yes, as ACE3 does with CC BY 3.0 and 4.0 sounds in their own folders under their own license[^acelic]. GPL §2 says "mere aggregation of another work not based on the Program ... does not bring the other work under the scope of this License"[^cbalic]. |
| CC BY-SA 4.0 | No: its Adapter's License "must be a Creative Commons license with the same License Elements ... or a BY-SA Compatible License"[^ccbysa] (inference). | As a separate, unmodified work (inference). |
| CC BY-NC-SA 4.0, APL, APL-SA, APL-ND | No. NonCommercial and ArmaOnly are "further restrictions" under GPL §6[^cbalic][^aplsa][^apl][^aplnd] (inference). | Only as a separate work under its own license, as ACE3 does with APL models in `\addons\apl`[^aceapl][^acelic]. APL-ND material may not be shared in adapted form at all[^aplnd]. |

The mod is built new[^user], so the table applies only to an exception. One is the user's decision of 2026-12-16: for how a player aims, fires, switches weapons, looks around and uses the scroll menu on a rope, the mod follows Advanced Urban Rappelling, whose code is MIT, and may take it, with its notice kept in the file that holds it (`research/01-advanced-grappling.md`, sections 8.9 and 8.10). ACE3's practice shows the pattern: GPL code, plus separately licensed asset folders, each with its own LICENSE file[^acelic].

## 2. Bohemia's terms for Arma 3 mods

### Arma 3 EULA

The EULA (marked "Updated: 20/08/2026")[^a3eula]:

- "you may not, in whole or in part, copy, duplicate, reproduce, translate, reverse-engineer, modify, disassemble, decompile, derive source code, create derivative works based on the Program ... without the prior written consent of the Licensor"[^a3eula].
- The user is not entitled to "Publish and/or distribute the computer Program or any of its parts"[^a3eula].
- The "Program" covers "computer code, themes, objects, characters, ... artwork, animations, sounds, ... and addons incorporated into the Program"[^a3eula].

The EULA contains no modding grant; the permission to mod comes from Bohemia's rules and licenses below (inference)[^a3eula][^bilic].

### Game data in mods

- "Do not redistribute our games or any files extracted from it, do not reverse engineer it, do not hack it"[^gcur].
- "You may develop your own game content, tools, plug-ins and other utilities or services for both noncommercial and commercial use as long as it is your original creation, without using the content, tool or any other intellectual property of Bohemia Interactive."[^gcur]
- "You may not reverse engineer or hack our games to access the content you want to make items from"[^gcur].
- The page says it is "not replacing" the EULA but helps "to understand it"[^gcur].
- The game data Bohemia licenses to modders is the Licensed Data Packages from older Arma games, DayZ Mod and Take On Helicopters, under APL, APL-SA, ADPL-SA, DPL and TOPL-SA[^ldp]. Bohemia's licenses FAQ says "We did not release any Arma 3 data under BI licenses yet" (unconfirmed: FAQ)[^bifaq].

For the mod (inference):

- Arma 3's own models, animations, sounds and textures are not copied, extracted or repacked into its PBOs or its repository.
- Referencing them by class name or path from config and scripts ships none of Bohemia's files. No Bohemia text read here names or forbids that; the practice is universal (open question).
- CBA and ACE3 both keep copies of some Arma 3 files (UI `.inc` headers, `.rvmat`, `.paa`) in their repositories under `include/a3/`[^acemacros]. Committing such files to the mod's repository would redistribute "files extracted from" the game[^gcur] (inference). The mod's build reads them from the build machine's game or tools install instead (inference).

### The Arma 3 Tools EULA and the GPL's freedom to sell

Bohemia publishes one tools license, "BI's Tools End User License" (marked "Updated: 20/08/2026")[^tooleula]:

- "PROVIDED ... FREE OF CHARGE FOR YOUR PERSONAL USE AND TO CREATE NON-COMMERCIAL GAME CONTENT FOR BOHEMIA INTERACTIVE'S PRODUCTS. ANY COMMERCIAL USE IS PROHIBITED WITHOUT PERMISSION."[^tooleula]
- The licensee may not "Commercially exploit or allow a 3rd party commercially exploit content you created using the Program, including but not limited to use by military organizations for computer aided training or commercially released content"[^tooleula].
- On termination, "you must immediately destroy the Program and any content created under this License"[^tooleula].

Which parts of the build go through Bohemia's tools: HEMTT, the build tool CBA and ACE3 use, "will use your installation of Arma 3 Tools to binarize supported files (p3d, rtm, wrp)"[^hemtt]. Config and scripts HEMTT handles itself (inference from the same page, which names only those three types)[^hemtt]. Models made in Object Builder are made with Bohemia's tools.

Does the non-commercial term sit with the GPL? (inference throughout)

- **Scripts and config** built by HEMTT without Bohemia's tools are not "content you created using the Program". The Tools EULA does not reach them, and the GPL's freedom to sell holds there.
- **Models and animations** made or binarized with Bohemia's tools are such content. The author may not "allow a 3rd party commercially exploit" them[^tooleula], while the GPL gives every recipient the right to sell copies[^cbalic]. The author's own content is the author's to license, so the GPL grant stands, but publishing it under the GPL may breach the author's own Tools EULA. That is a risk to the author, not a defect in the recipients' license.
- **CBA and ACE3 macro code** is compiled by HEMTT, not by Bohemia's tools. No Tools EULA term attaches to it, so GPL §7 ("If you cannot distribute so as to satisfy simultaneously your obligations under this License and any other pertinent obligations, then ... you may not distribute the Program at all")[^cbalic] is not triggered by the macros.

How CBA and ACE3 handle it:

- Neither CBA's nor ACE3's LICENSE or README at the tags read mentions the Tools EULA or Bohemia's non-commercial terms[^cbalic][^cbareadme][^acelic][^acereadme].
- Both ship binarized models under the GPL, ACE3 in many addons. Both are built with HEMTT[^cbaproject][^aceproject], which binarizes models with Bohemia's tools[^hemtt].
- ACE3 keeps Bohemia-derived, non-commercial material apart: models under the Arma Public License sit in `\addons\apl` with their own LICENSE[^aceapl][^acelic].
- ACE3's promotional-material page says of its logos and imagery: "You are NOT allowed to use it commercially."[^acepromo] That is a trademark-style limit on the logos, not on the code.
- CBA's repository still holds an Arma II era `tools/CBA_README.txt` that says "Commercial and military usage prohibited."[^cbaoldreadme] It is not among the files CBA's build ships[^cbaproject], and it contradicts the GPL in `LICENSE.md`. It reads as a leftover, not a current term (inference).

So neither project settles the question; both release GPL mods with tool-binarized models and say nothing (inference). For this mod, the risk sits only in its own models and any custom animations (inference). The spec can note it and leave the release choice to the user.

### Monetisation and donations

- "Voluntary donations are allowed and are not considered to be a commercial use"; making a donation "a condition to receive access to/or getting any part of offered content would be in breach of the License Agreement"; "all access or the content has to be free of any charge"[^gcur].
- Crowd-funding rewards "cannot be linked to any kind of in game content", except crediting donors by name[^gcur].
- On monetised servers: "Unless you give permission no one is allowed to monetize your creation"[^monet]; a server owner monetises with others' mods "ONLY if you have proper permission from all of the authors of such mods"[^monet].

Under the GPL, anyone may already use, copy and sell the mod, so a GPL release counts as that permission for the GPL'd parts (inference)[^cbalic]. The author still offers the mod free of charge, with no donor-only content, to stay within Bohemia's donation rule (inference)[^gcur].

### Trademarks and naming

- "You may use our trademarks and logos only as fair use. Anything you have created should not appear to be an official product of Bohemia Interactive."[^gcur]
- "Can I use Bohemia Interactive game logos as part of my own logos? No."[^gcur]

The release name is decided later[^user]; "arma-grappling-hook" is a working name. The release name, logo and preview image use no Bohemia logo and do not read as an official Bohemia product, nor as an official CBA or ACE3 release (inference)[^gcur][^acelic].

### Content limits

"Please don't use our Game Content to create obscene, hateful, offensive, racist content ... What we decide is unacceptable in this area goes."[^gcur]

## 3. Steam Workshop

### The terms that apply

- The Steam Workshop Legal Agreement page holds no text of its own; it shows "Steam Subscriber Agreement. Click here to view the latest Steam Subscriber Agreement."[^wla] The Workshop terms are the Steam Subscriber Agreement (SSA), last updated September 10, 2026[^ssa].
- SSA §6.A: uploading grants Valve "the worldwide, non-exclusive right to use, reproduce, modify, create derivative works from, distribute, ... your User Generated Content ... for the purpose of the operation, distribution, incorporation as part of and promotion of the Steam service"[^ssa]. The GPL already grants everyone these rights, so the grant to Valve adds nothing the GPL forbids (inference).
- SSA §6.B: Valve "reserves the right, but not the obligation, to restrict or remove Workshop Contributions for any reason"[^ssa]; Workshop-enabled apps may carry "App-Specific Terms"[^ssa]. None were found for Arma 3 (unconfirmed).
- SSA §6.D: the uploader warrants "sufficient rights in all User Generated Content" and that the contribution "was originally created by you (or ... by you and the other contributors ...)"[^ssa]. For included CBA and ACE3 macro code, the right comes from the GPL (inference).
- SSA §4.A: conduct "must comply with the Steam Online Conduct Rules"; §4.B: "You agree that you will not create Cheats or assist third parties in any way to create or use Cheats"; §4.D and §9.C: Valve may restrict or terminate accounts and subscriptions for breaches[^ssa].

### Rules that can get a Workshop item removed

Valve's "Rules and Guidelines For Steam: Discussions, Reviews, and User Generated Content" covers "workshop items" and says "Content in violation of these guidelines will be removed from Steam"[^steamrules]. Its examples "are not comprehensive", and removal notices "include a direct link to appeal the decision with Steam Support"[^steamrules].

Rules for user-uploaded content, quoted[^steamrules]:

1. "Don't upload inappropriate content": "Real or disturbing depictions of violence", "Content that exploits children in any way", "Sexually explicit content. This does not forbid game content posted in its own game hub."
2. "Don't bypass Steam's Mature Content Preferences"
3. "Don't upload content that you don't have the rights to"
4. "Don't upload images of other people without their permission"
5. "Don't use content to harass, abuse, or otherwise disparage others"
6. "Don't advertise commercial content"
7. "Make sure the content you post matches the space where it is posted."

The Online Conduct rules "broadly apply to all behaviors and content on Steam"[^steamrules]. They forbid[^conduct]:

8. "Engage in unlawful activity", including "creating a false identity for the purpose of misleading others".
9. "Upload or post illegal or inappropriate content".
10. "Violate others' personal rights", including "impersonating".
11. "Harass other users or Steam personnel", including "spamming".
12. "Disrupt, damage, or manipulate Steam", including "artificially manipulating Steam reviews or other content".
13. "Disrupt or damage other users' computers": "uploading or linking to malicious software such as a virus or Trojan horse".
14. "Cheat": "running cheat programs".
15. "Violate others' intellectual property rights": "uploading materials that you do not own the rights to; using another's trademark or copyrighted material".
16. "Improperly gather or distribute information", including "harvesting or otherwise collecting information about others".
17. "Engage in commercial activity": "posting advertisements; running contests; gambling; ... selling content, gift cards, or other items; and begging".

Plus SSA §6.B, removal "for any reason"[^ssa].

### What the mod avoids to stay listed (inference)

| Rules | What the mod avoids |
| --- | --- |
| 3, 15 (rights, IP) | Any model, animation, sound, texture, icon or code from another game, another mod or Arma 3 itself, other than the GPL macros it includes under their license; a preview image with Bohemia's or another game's logo; unlicensed music in a trailer. |
| 6, 17 (commercial) | Paid access, shop links, "donate to unlock". Whether Steam counts a plain voluntary donation link as "begging" is not settled. |
| 13 (malicious software) | DLLs or executables, obfuscated scripts, links to downloads off Steam. The mod is scripts, config and models. |
| 14 (cheats) | Features that act on other players' machines without the server's say; MP-04 keeps the server in charge[^req]. |
| 1 (inappropriate content) | A gory or real-violence preview image. |
| 10 (impersonating), Bohemia's trademark rule, ACE3's naming condition | A name, logo or text that reads as an official Bohemia, CBA or ACE3 product. |
| 7, 12 | Uploading outside the Arma 3 Workshop; trading anything for ratings. |

## 4. Including CBA and ACE3 macros and calling their APIs

### Calling their APIs

Requiring CBA (`requiredAddons`, a Workshop dependency) and calling its functions, settings, keybinds and events copies no CBA code into the mod; CBA's README says such an addon "need not be licensed under the GPLv2"[^cbareadme]. GPL-2.0 adds that "mere aggregation ... does not bring the other work under the scope of this License"[^cbalic]. Calling ACE3 functions or raising its events by name at runtime when ACE3 is loaded (CMP-01)[^req] copies nothing either (inference)[^acelic]. The mod does not ship CBA or ACE3; players subscribe to them separately (inference).

### Including their headers

Including is different. `script_macros_common.hpp` is "A general set of useful macro functions for use by CBA itself or by any module that uses CBA", used by `#include`[^cbaaddons]; it sits in CBA's `main` addon, under GPL-2.0[^cbaaddons]. A preprocessor `#include` expands its macro bodies into the mod's compiled scripts and config: "directly including CBA code in the addon's binarized PBO", which CBA's README calls derivative and "legally required to be released under the terms of the GPL"[^cbareadme]. ACE3's macros pull in CBA's[^acemacros].

What including them requires (inference, from sections 1 and the license texts):

1. The mod is released under GPL version 2 (only, or or-later for its own files), as a whole[^cbalic].
2. Each release ships the GPL text and a copyright and no-warranty notice in the mod folder[^cbalic], as CBA and ACE3 do[^cbaproject][^aceproject].
3. Each release makes the complete source available: in the Workshop item, or by a written offer, with a repository link at the release tag[^cbalic].
4. The repository vendors the exact CBA and ACE3 headers the build includes, unchanged and with their license files and author lines, as ACE3 does for CBA's headers[^acemacros][^cbaaddons].
5. A header the mod changes carries a notice that it was changed and when (§2(a))[^cbalic]; the simpler rule is to include them unchanged and put the mod's own macros in its own header.
6. The README credits CBA and ACE3 as the source of the included macros, with license names and links.
7. The release name does not suggest an official ACE3 release[^acelic].
8. The mod adds no term that restricts what the GPL allows (§6)[^cbalic]: no non-commercial clause, no "do not reupload" clause.

### Licenses on the reference material the research reads

- **Bohemia Community wiki.** The General disclaimer (revision 341406, last edited 25 May 2023, read through the Wayback Machine because the live wiki refused scripted reads) says: "Your usage of any content stored, distributed, documented, or referenced through this site may only be for your personal, non-commercial entertainment use only. You may integrate content from this site in whole or in part into works you create or derive, as long as your content and any derived or included works remain licensed non-commercial."[^wiki] A GPL work is not "licensed non-commercial": the GPL lets anyone sell it[^cbalic]. So code examples from the wiki are not pasted into the mod; the mod's code is written from what the wiki explains, in its own words (inference).
- **CBA and ACE3 source.** GPL-2.0 (ACE3: or later), with MIT for CBA's settings and keybinding addons[^cbalic][^cbaaddons][^acelic]. The GPL licenses fit the mod, so copying from them would be lawful with notices kept. The user's decision is still that everything is built new apart from the macros[^user], so their code beyond the included headers is read, not copied (inference).
- **ACE3's non-GPL folders.** APL models and CC sounds[^acelic][^aceapl] are not copied into the mod.
- **Other mods' source (competing mods, Advanced Grappling).** Each is bound by its own license, read in topics 1 and 2. Bohemia's rule: "Usually there is a clear license included with each work. If there is no clear license, you are simply not authorized to use it."[^gcur] The user's decision is that the Advanced Grappling repository shows what the mod offered, never how to build it[^user].

### How reading stays reading (inference)

Copyright protects expression, not ideas or function. Learning from another mod which engine command does a job, which event to use, or what a config class needs, and then writing it fresh, copies no expression. Pasting lines, mirroring a file's structure closely, or copying configs, models, sounds or textures does. For an agent-written codebase: no file or block is pasted from another mod, the wiki or CBA/ACE3 beyond the vendored headers; research files describe behaviour in words and cite the source; and the only third-party files in the repository are the vendored CBA and ACE3 headers with their licenses.

## What this means for the spec

- **GEN-03**: The mod is released under GPL version 2, with its own files GPL-2.0-or-later as ACE3 does[^user]; version 2 is the only version that fits CBA's GPL-2.0-only macros compiled into the mod (inference)[^cbalic][^acelic].
- **GEN-03**: Each release ships `LICENSE` (GPL-2.0 text), a copyright and no-warranty notice, a README that names the license, credits CBA and ACE3 for the included macros, and states where the complete source is: in the Workshop item or by a written offer, plus the repository at the release tag (inference)[^cbalic].
- **GEN-03**: For `spec/07-tech-stack.md`: the repository vendors the CBA and ACE3 headers it includes, unchanged, with their license files; the mod's own macros live in its own header; no Arma 3 game files are committed (inference)[^acemacros][^gcur].
- **GEN-03**: Advanced Grappling's players did not know whether they could modify and repack the mod[^req]. Under the GPL they may, including for money, provided they keep the license and offer the source[^cbalic]. The README says so.
- **CMP-04**: Requiring CBA and calling its API carries no obligation of its own[^cbareadme]; the obligations come from including its macros (above).
- **CMP-01**: Calling ACE3 at runtime when present carries no obligation (inference)[^acelic]. Including ACE3 macros carries the GPL obligations above and ACE3's naming condition.
- **CLB-03, CLB-09, SIG-01, FB-02**: Vanilla animations and sounds are used by name and never extracted or repacked; new ones are made by the author (inference)[^a3eula][^gcur]. Models and animations binarized with Bohemia's tools carry the Tools EULA risk described in section 2.
- **CTL-03, MP-04**: Keeping the server in charge also keeps the mod clear of Steam's "Cheat" rule (inference)[^conduct].
- **Topic 1, question 6**: The rules list in section 3 is the full set of removal grounds in Valve's texts.

## Open questions

- Does linking to a GitHub repository from the Workshop page meet GPL-2.0 §3's "equivalent access to copy the source code from the same place"[^cbalic]? CBA and ACE3 rely on it[^cbaproject][^aceproject]; the text does not settle it. Shipping the source or a written offer avoids the question.
- Do SSA §6.B and §2.G put "further restrictions" on GPL code in a Workshop item, or does the GPL count as the item's "Subscription Terms"[^ssa][^cbalic]? No Valve text read here addresses it.
- Does publishing tool-binarized models under the GPL breach the author's own Tools EULA ("allow a 3rd party commercially exploit content you created")[^tooleula]? Neither CBA nor ACE3 addresses it. Only Bohemia can answer.
- Do the Arma 3 Tools installed through Steam present the same EULA text as bohemia.net's "BI's Tools End User License"[^tooleula]? Needs the text shown at install, read on the machine that installs it.
- Does the Arma 3 Workshop have App-Specific Terms under SSA §6.B[^ssa]? None found on the Workshop about page (unconfirmed: the page is partly script-rendered).
- Does Steam treat a voluntary donation link in a Workshop description as "begging" or advertising commercial content[^conduct][^steamrules]?
- Does any Bohemia text explicitly permit referencing Arma 3 game data (classes, animations, sounds) by path from a mod, or committing Arma 3 UI headers to a repository as CBA and ACE3 do[^acemacros]? The EULA and rules forbid copying and redistributing game files[^a3eula][^gcur].
- The wiki's terms are cited from the 2025-02-10 Wayback snapshot of revision 341406[^wiki]; a newer revision is not checked.
- Bohemia's licenses FAQ claims on source code and on Arma 3 data[^bifaq] are FAQ answers and stay (unconfirmed).
- The Arma 3 Samples (Steam tool) carry their own license, not read here. Irrelevant while nothing is reused.

[^cbalic]: https://github.com/CBATeam/CBA_A3/blob/v3.19.0/LICENSE.md
[^cbareadme]: https://github.com/CBATeam/CBA_A3/blob/v3.19.0/README.md
[^cbaaddons]: https://github.com/CBATeam/CBA_A3/tree/v3.19.0/addons
[^cbaproject]: https://github.com/CBATeam/CBA_A3/blob/v3.19.0/.hemtt/project.toml
[^cbaoldreadme]: https://github.com/CBATeam/CBA_A3/blob/v3.19.0/tools/CBA_README.txt
[^acelic]: https://github.com/acemod/ACE3/blob/v3.21.2/LICENSE
[^acereadme]: https://github.com/acemod/ACE3/blob/v3.21.2/README.md
[^aceproject]: https://github.com/acemod/ACE3/blob/v3.21.2/.hemtt/project.toml
[^acemacros]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/main/script_macros.hpp and https://github.com/acemod/ACE3/tree/v3.21.2/include
[^aceapl]: https://github.com/acemod/ACE3/tree/v3.21.2/addons/apl
[^acepromo]: https://github.com/acemod/ACE3/blob/v3.21.2/docs/wiki/user/promotional-material.md
[^hemtt]: https://github.com/BrettMayson/HEMTT/blob/v1.23.1/book/installation/arma3tools.md
[^aplsa]: https://www.bohemia.net/en/licenses/arma-public-license-share-alike
[^apl]: https://www.bohemia.net/en/licenses/arma-public-license
[^aplnd]: https://www.bohemia.net/en/licenses/arma-public-license-nd
[^bilic]: https://www.bohemia.net/en/licenses
[^bifaq]: https://www.bohemia.net/en/licenses/faq
[^a3eula]: https://www.bohemia.net/en/licenses/arma3-end-user-license
[^tooleula]: https://www.bohemia.net/en/licenses/bohemia-interactives-tools-end-user-license
[^gcur]: https://www.bohemia.net/en/community/game-content-usage-rules
[^monet]: https://www.bohemia.net/en/monetization
[^ldp]: https://www.bohemia.net/en/licenses/licensed-data-packages
[^wiki]: https://web.archive.org/web/20250210041054/https://community.bistudio.com/wiki/Meta:General_disclaimer
[^ssa]: https://store.steampowered.com/subscriber_agreement/
[^wla]: https://steamcommunity.com/workshop/workshoplegalagreement/
[^conduct]: https://store.steampowered.com/online_conduct/
[^steamrules]: https://help.steampowered.com/en/faqs/view/6862-8119-C23E-EA7B
[^ccby]: https://creativecommons.org/licenses/by/4.0/legalcode.en
[^ccbysa]: https://creativecommons.org/licenses/by-sa/4.0/legalcode.en
[^mit]: https://opensource.org/license/mit
[^req]: spec/client-requirements.md
[^user]: The user's decisions recorded in research/00-plan.md, 2026-10-30.
