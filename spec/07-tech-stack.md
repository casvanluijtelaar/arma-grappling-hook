---
type: Specification
title: Tech stack
description: "The engineering principles of arma-grappling-hook, the stack with looked-up versions and the machine it runs on, the build and the gates, the source code folders, the contract the code and the acceptance suite are held to, how checks run on Shakedown, how each choice serves each principle, and the alternatives rejected."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T22:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Tech stack

## 1. Engineering principles

**P1 Server authority.** The server decides every rule and writes all shared state: ropes, lines, holders, missed hooks, the rope count. A client asks, and acts on its own player only after the server's answer. A client's report (where a hook landed, where it was thrown from) is evidence the server checks, never a decision (MP-04, AUTH-01 to AUTH-09).

**P2 Locality.** Each thing lives where the engine puts it and is changed only there. Anchors, lines and ground holders are created by the server and stay local to it; the rope a machine draws is that machine's own, drawn from the state on the anchor. A player's unit is local to the player's machine, which alone moves it; the server never takes ownership of a unit and the mod never moves an object's locality. Code that acts on a local-argument command runs where the object is local. Server code is chosen by `isServer`, player code by `hasInterface`; never by `isDedicated`, and never with `-2` alone as "all players" (PLAT-01).

**P3 Join in progress and disconnect lose nothing.** A player who joins sees the mission as it is (PLAT-08): every rope with its anchor, length, bottom, item, source and holder; every missed hook; every grapple line and its holder; the server's settings; and every action that applies. A player who leaves or crashes (PLAT-09) leaves their ropes up and unchanged, frees any rope they held, takes their grapple line with them, and leaves their missed hooks on the ground. State therefore lives on server-owned objects, never on a client, and is delivered to a joining player with the object that carries it.

**P4 A bounded cost per rope.** A rope that nobody is on costs one anchor object and, on each machine with a player, the simple objects it is drawn with (one for every 0.3 m, 100 for the long 30 m rope), and nothing else: no per-frame script on any machine and no network traffic (PERF-01). A rope someone is on adds one per-frame handler on the climber's machine, which runs the climber's swing and its keep-out (CLB-14) at the cost SPK-08 allows, and a look for a top to step off onto at most twice a second (CLB-15); and on each machine with a player one that draws the rope through the climber's hip, posing it again in each frame the hip has moved 2 cm within 50 m of the player's view, and at most 20 times a second further off; nothing goes over the network beyond the engine's own sync of the climber, the climber's report of their height on the rope and the server's share of it (PERF-02, AUTH-06). The rope that swings (ROPE-09, ROPE-10, M14) keeps the same shape of cost: nothing per frame once it is still, and per frame while held only what SPK-07 measures and allows, its collision included. The rope limit (CFG-03) caps the total.

## 2. The stack

Versions were looked up on 2026-11-01, Shakedown's on 2026-12-03, CBA_A3's, ACE3's and HEMTT's on 2026-12-08, and Arma 3 Tools', Blender's and the Object Builder add-on's on 2026-12-15, on the machine where the user installed them: Blender's own banner (`blender --version`), the add-on's `blender_manifest.toml`, and Arma 3 Tools' Steam manifest `appmanifest_233800.acf` and registry key.

| Part | Version | Released | Role |
|---|---|---|---|
| Arma 3 | 2.22 (Stable; build 2.22.154089 ran the edge-probe test on 2026-10-31) | current; last mini-update 2026-09-30 | The game. The mod's `requiredVersion` is 2.22, the version it is built and checked on (PLAT-06). |
| Arma 3 dedicated server | 2.22, shipped in the game folder; Steam app 233780 for Linux | as the game | Dedicated sessions run through Shakedown; the Linux server (PLAT-02) runs in WSL2 on the same machine, installed with SteamCMD, on the setup SPK-06 adds to Shakedown before M16 (section 6.7). |
| CBA_A3 | v3.20.0 (`cba_main` `versionStr` 3.20.0.261124), Workshop 450814997 | 2026-11-24 | Required (CMP-04): settings, keybinds, extended event handlers, magazine wells, macros. Requires game 2.22. |
| ACE3 | v3.21.4 (`ace_main` `versionStr` 3.21.4.117), Workshop 463939057 | 2026-11-28 | Optional (CMP-01): interaction, unconscious state, advanced throwing. Requires game 2.22 and CBA 3.18.5. |
| Animated Grenade Throwing | no version number; Workshop 2935338016 | update of 2026-02-20 | Optional throw mod (CMP-02). |
| Enhanced Movement Rework | no version number; Workshop 2034363662 | update of 2024-02-01 | Movement mod the mod works alongside (CMP-06). |
| HEMTT | 1.24.0, GitHub release `v1.24.0`, the release build for the machine's platform (`windows-x64.zip` on Windows) | 2026-12-04 | Build, lint (`hemtt check`), pack, sign and release, and the name check of G2 (`hemtt script check_names`, section 5). |
| Languages | SQF; Arma config (`config.cpp`, `.hpp`); `stringtable.xml`; Rhai for HEMTT's scripts | — | All mod code. No extension, so no native code (PLAT-03). |
| Shakedown | 0.2.1, GitHub release `v0.2.1` | 2026-12-03 | The one way the backend's checks, the acceptance checks and the in-game checks run, and with them gates G3 to G7 (section 6.7). Installed from the release with its installer (Shakedown 0.2.1, `docs/install.md`). |
| Arma 3 Tools | Steam app 233800, build 18764601 (updated 2025-09-15; its registry key gives version 1.042), at `D:\Program Files (x86)\Steam\steamapps\common\Arma 3 Tools` on the machine, its licence accepted | 2025-09-15 | Binarizes the mod's models and animations, called by HEMTT, which finds it by its registry key `HKCU\Software\Bohemia Interactive\Arma 3 Tools`; its man skeleton, `FBXToRTM\Skeleton\Male\Male.p3d`, is the rig the animations are keyed on. |
| Blender | 4.2.23 LTS (hash `d0cbe84903e8`), at `C:\Program Files\Blender Foundation\Blender 4.2\blender.exe` on the machine | 2026-07-21 | Makes the mod's animations and models, run headless by the scripts of `tools/` with its own Python 3.11. The newest LTS inside the range the add-on below was tested on (2.90 to 4.4). The scripts stop on another 4.x. |
| Arma 3 Object Builder | v2.5.1, Blender add-on, enabled in Blender as the extension `bl_ext.user_default.Arma3ObjectBuilder` | 2025-04-23 | Imports the game's man skeleton and exports the mod's `.rtm` and `.p3d` files from Blender. The scripts stop on another version. |
| Git | as installed on the machine | — | Trunk-based on `main`, pushed to `origin` (section 6.7). |

Shakedown starts no session whose CBA or ACE is another version than the project pins (section 6.7), and the Workshop updates both by itself, so a Workshop update moves this table, `include/` and the pins in `shakedown.toml` together. Where each was looked up on 2026-12-08: the newest GitHub releases, `api.github.com/repos/CBATeam/CBA_A3/releases` (v3.20.0, published 2026-11-24) and `api.github.com/repos/acemod/ACE3/releases` (v3.21.4, published 2026-11-28); the Workshop folders `C:\SteamLibrary\steamapps\workshop\content\107410\450814997` and `...\463939057` after Steam updated them, whose `mod.cpp` names CBA_A3 v3.20.0 and ACE3 v3.21.4; the `versionStr` every machine loaded, as the result file of Shakedown run `r-20261208-183234-2` records it, from which the pins are copied; the required game and CBA versions in each tag's `addons/main/script_mod.hpp`; and the headers in `include/`, copied unchanged from CBA_A3's tag `v3.20.0`. Shakedown 0.2.1 is the release `v0.2.1` (`api.github.com/repos/casvanluijtelaar/shakedown/releases/tags/v0.2.1`), installed with its `install.ps1`.

HEMTT 1.24.0 is the release `v1.24.0`, the newest on 2026-12-08 (`api.github.com/repos/BrettMayson/HEMTT/releases/tags/v1.24.0` and `.../releases/latest`, published 2026-12-04), the user's choice for the project. It is installed from the release's zip for the platform, checked against the SHA-256 digest the release lists for that asset (`windows-x64.zip`: `641f5ea028342c9f1950a2fc53ad3ebb2e4bf3deba72d9fbf551dda2460d8a86`), and unpacked into a folder on the path, on Windows `%LOCALAPPDATA%\Programs\HEMTT`; `hemtt --version` then prints `hemtt 1.24.0`. The winget package `BrettMayson.HEMTT` is not a way to install it: it installs HEMTT's launcher (`hemtt/launcher`), not HEMTT. Every round builds with the one HEMTT on the path, so the version the gates run is the version this table names.

**The machine.** Every session, of every role, runs on the machine that holds the checkout, in its own git worktree, and that machine does everything: it builds and lints the mod, runs the name check, and runs Arma 3 for every gate and check that needs the game. Section 6.7 says how rounds take turns on it. Every check and gate runs through Shakedown or HEMTT, so none is written in a shell's own language or in Python.

**Animations and models.** The first version ships the mod's own animation states (climb up, climb down, slide, hold, hold with a weapon, walk the wall, push off, swing free of the face, climb over into a crouch, at the top or onto a top beside the rope) and its own models. Work starts on vanilla placeholder states so nothing waits on them. The agents install and drive the toolchain above by themselves: Blender runs headless from a script, the add-on exports, HEMTT binarizes. A step that needs a person, such as installing Arma 3 Tools through Steam or accepting its license, is handed to the coordinator as numbered steps to follow, and the work resumes when it is done. Models and animations are released under the GPL with the rest of the mod; the README notes that Bohemia's Tools license restricts commercial use of content binarized with its tools, a question only Bohemia can settle.

**Weights.** The game has no documented kilogram scale for `mass`. The mod uses ACE3's display convention, `ace_common_fnc_getWeight` at v3.21.2: one unit of `mass` is 0.1 lb, so `mass = kg × 22.046`, rounded to a whole number. The items' masses are: thrown and placed hook 35 (short) and 66 (long), 40mm grapple round 24 and 55, grapple gun 110. A vanilla hand grenade, `mass` 10, reads 0.45 kg on that scale.

## 3. Source code folders

The backend developer owns these. The test developer and the frontend developer do not open them; they run the mod through Shakedown's commands, as section 6.7 says.

| Folder | Holds |
|---|---|
| `addons/` | One folder per PBO, all names lower case, each with its `$PBOPREFIX$`. `main`: version, macros, `CfgPatches` of the mod, settings, remote-execution whitelist. `common`: the edge finder, the room check, hints, sounds, the request checks. `items`: the item classes, ammunition, models, icons. `rope`: the anchor and rope classes, the rope state and the server's rope handlers. `climb`: holding and moving the player, keys, stamina. `anims`: the animation states, with their Blender sources. `gun`: the grapple gun and its line. `throw`: finding thrown hooks (CBA fired handler, the Animated Grenade Throwing script). `eden`: the editor's "Hooked rope". `zeus`: Zeus placement and removal. `compat_ace`: everything that names ACE, with `skipWhenMissingDependencies = 1`. |
| `include/` | The CBA and ACE3 headers the mod includes, unchanged, at the versions of section 2, with their license files. No Arma 3 game file is committed. |
| `shakedown.toml` | At the repository root: the project file of the one Shakedown project, its mods, pins, setups and reload (section 6.7). |
| `tests/` | The tests folder of that project (section 6.7). `tests/backend/` is the backend's: its unit, integration and end-to-end tests as Shakedown checks, one `.sqf` file per check in a folder per area (`rope/`, `throw/`, `start/`, ...), the spikes in `spk/`, the in-game checks of G7 in `g7/`, and the rebuild that a reload runs. `tests/_lib/` is the library folder, whose `backend_` files are the backend's. `tests/acceptance/` is the test developer's and is no source folder. No other `.sqf` file lies under `tests/`, since Shakedown takes every one as a check. |
| `tools/` | The scripts that drive a tool by themselves: the Blender and Object Builder scripts from M05, `make_anims.py`, which makes every `.rtm` of `addons/anims` and its Blender source, and `make_models.py`, which makes the models, textures and pictures of the hooks and the gun and their Blender sources, each run headless by Blender (`docs/animations.md`, `docs/assets.md`). |
| `.hemtt/` | The HEMTT project: prefix, version source, launch profiles, signing, and `scripts/check_names.rhai`, the name check of G2. |
| `.mcp.json` | At the repository root, where every session starts: the Shakedown agent tools server of the project, `shakedown mcp` (section 6.7). |

`tests/acceptance/` and the `acceptance_` files of `tests/_lib/` are the test developer's; `docs/` and `spec/` are documents. The repository root holds `LICENSE`, and from M06 the `README.md` of GEN-03. `research/` is the record of the research, its engine tests included, which no gate runs.

## 4. The build

- `hemtt check` lints config and SQF; a warning fails the build gate.
- `hemtt build` makes a development build; `hemtt release` makes a signed, versioned release with the key in `.hemtt/` (never committed). The build binarizes the mod's models and animations with Arma 3 Tools (section 2), which a person installs through Steam; without it HEMTT warns and the build gate fails. The Blender sources stay out of the PBOs (`.hemtt/project.toml`, `exclude`).
- The mod's prefix and tag is `agh`, short for "advanced grappling hooks". It is internal: no release name depends on it (GEN-04). The research's engine tests in `research/tests/`, kept as a record, use their own `aght` prefix, so their log lines never mix with the mod's.
- The version is in `addons/main/script_version.hpp` and shows in `CfgPatches` and in one start line in the RPT.
- Every release (GEN-03) contains `LICENSE` (the GPL-2.0 text), a copyright and no-warranty notice, the README of DOC-02 with the source location (the Workshop item, a written offer, and the repository at the release tag), and the vendored headers' license files. Every source file of the mod carries a GPL-2.0-or-later notice.

## 5. The gates

A change lands on `main` when the gates of what it touched pass. A milestone is done when all pass. G3 to G8 start the game (section 6.7). The setups named below are those of section 6.7; the selection is the checks' tags, as `--tag rope` for the area a change touched.

**Once, in singleplayer.** The user's decision of 2026-12-16 (`human:casvanluijtelaar`): "lets run all tests once and in singleplayer only". G3 and G6 run each check once, in `sp-cba`, and a check that needs ACE once in `sp-cba-ace`. A check that failed is fixed and run again, and an `invalid` one is run again. G4, G5 and G6's runs in a dedicated setup are run when the user asks for them; what has not run on a dedicated server is reported as not run, never as passed.

| Gate | What it runs | Passes when |
|---|---|---|
| G1 Build | `hemtt check`, `hemtt build` (section 4) | No error, no warning. A `WARN` line of HEMTT's own log is a warning too, as one about the game's wiki: HEMTT lints the SQF and the required version against its copy of the wiki, and a copy it fell back to can be older than the game. |
| G2 Names | `hemtt script check_names`, the HEMTT script `.hemtt/scripts/check_names.rhai`, which reads the real file system and ends with HEMTT's `fatal` on the first name that fails | Every file and folder under `addons/` is lower case and every path the config and scripts name matches a file in case (PLAT-02). It gives the same result on a file system that ignores case as on one that does not, because it compares names as text, not by opening them. |
| G3 Unit | The backend's checks of the areas the change touched, by their tags `backend-<area>`, once in `sp-cba`, `shakedown run --setup sp-cba --tag backend-<area>`, and those that need ACE, by id, once in `sp-cba-ace`; `--each-setup` would also start every dedicated setup the checks name, the two-player ones among them | The run exits 0: every check passes. A script error on any machine fails its check. An `invalid` check, the environment's and not the mod's, is run again and never counts as a pass. A check that names none of the run's setup ends `not run` and does not fail the gate. |
| G4 Integration | When the user asks for it: the same over the dedicated setups of section 6.7 that this machine runs, `dedicated-hc-cba` and `dedicated-hc-cba-ace`, a dedicated server, a game client and a headless client, one `shakedown run --setup <setup>` per setup. The setups with two players, `dedicated-two-*`, a dedicated server and two game clients, and `dedicated-late-*`, a dedicated server, a game client and a game client that a check joins late, are not run on this machine: they wait on another machine (`plan/deferred/07-multi-player-setups-on-another-machine.md`, DEF-07). From M16 also the player-hosted setups and the Linux dedicated setups, which SPK-04 and SPK-06 add to Shakedown | As G3, on every machine. A check that names none of the run's setup ends `not run` and does not fail the gate. |
| G5 Start | When the user asks for it: `shakedown run --each-setup --tag G5`, whose check `backend/start/G5-start` runs in `dedicated-hc-cba` and `dedicated-hc-cba-ace`, which start every kind of machine a dedicated session has: the server, a game client and a headless client; then, in a session of each of those setups, `shakedown logs --machine <m>` with no `--run` over each machine, which reads the machine's whole log from its game start (a run's logs hold only the lines from the run's start on, after the game started; Shakedown 0.2.1, `docs/script-errors-and-logs.md`), with the two greps of the log rule below | The session starts, which means the server loaded its mission and every client joined it; the check passes; and no machine's log from its game start holds a `Warning Message` line, the text of a warning box, or a warning or error that names the mod (CMP-01, CMP-05), but for the one engine line below, on the machine `server` of a dedicated setup. |
| G6 Acceptance | The test developer's checks, `shakedown run --setup <setup> --tag acceptance-<milestone>`, run by the test developer, once in `sp-cba`, and those that need ACE once in `sp-cba-ace`; in `dedicated-hc-cba` and `dedicated-hc-cba-ace` when the user asks for it. A check's runs in `dedicated-two-*` and `dedicated-late-*` wait on another machine (DEF-07) | Every check passes in the setup it ran in; a check that names none of the run's setup ends `not run`; findings are closed. A verify round runs a finding's checks once, in the setup where the finding showed. |
| G7 In game | With the user at the machine: the backend's in-game checks of the milestone, `--tag G7`, each run alone with `shakedown run --setup <setup> <id>`: the check builds the situation and hands it over to the user with `skd_fnc_handOver` (section 6.7) | The user signs them off in the milestone. |
| G8 Release | The acceptance suite on the dedicated setups, from M06, and from M16 on the Linux dedicated setups too; the performance run of PERF-05 and PERF-06; the release contents of GEN-03 | Each passes. |

**The engine's start-up line.** A dedicated server of game 2.22 writes this line to its log during engine start-up, about 6 s before it starts the mission:

```
Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted.\na3_characters_f
```

The game's own server writes it with no Shakedown, no mod and no mission: a bare `arma3server_x64.exe` (2.22.154089 Stable, Windows x64) wrote it with Shakedown's generated mission, with that mission's `addons[]` emptied, with no `class Missions`, without `-autoInit`, and with `-world=empty` with and without a mission, while `A3_Characters_F` is in the server's `CfgPatches` once it is up. It shows on no game client, no headless client and in no singleplayer session. It is reported as https://github.com/casvanluijtelaar/shakedown/issues/1. Neither the mod nor a check causes it, so it does not fail G5, the user's decision of 2026-12-08 (`human:casvanluijtelaar`). It is accepted only as that whole line, the time the log puts before it aside, and only in the log of `server` on a dedicated setup; the same text on a game client, a headless client or in singleplayer, the same text naming another addon, and every other warning box on any machine still fail G5. The rule is two greps of `shakedown logs`, whose regular expressions have no look-around:

- **The G5 grep**, on every machine: `(?i)warning message|(warning|error).*agh`. On a game client and a headless client it prints no line.
- **The accepted-line grep**, on `server` only: `^\s*\d{1,2}:\d{2}:\d{2} Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted\.\x5Cna3_characters_f$`. On `server` every line the G5 grep prints is a line this grep prints too; a line only the G5 grep prints fails G5. The backslash before `n` is written `\x5C`, because Git Bash hands a `\\` in an argument to `shakedown.exe` as one backslash, and the grep then matches nothing.

The test of the rule is the backend check `backend/start/G5-log-rule` (`docs/testing.md`, "The log rule of G5"). It writes these lines into the RPT on purpose, so it carries no `G5` tag and never runs in a session whose whole log G5 reads.

Every gate stops every process it started, pass or fail: a Shakedown session it started ends with `shakedown session stop`, after which `shakedown status` shows none, except a G7 hand over, which stays up while the user looks (section 6.7). Every gate waits by polling with a ceiling, never by a fixed sleep.

## 6. The contract

The code and the acceptance suite are held to this section and to the spec. A check uses only what is named here and in `docs/`; the code keeps every name here stable within a major version.

### 6.1 Classes

| Kind | Class | What it is |
|---|---|---|
| Thrown hook | magazines `agh_hook_short`, `agh_hook_long`; muzzles `agh_muzzle_hook_short`, `agh_muzzle_hook_long` of the game's `Throw` weapon; ammunition `agh_ammo_hook` | Throwables (THR-01). The ammunition is grenade-family, harmless, and raises one hit event on first contact. |
| 40mm grapple round | magazines `agh_40mm_short`, `agh_40mm_long` in `CBA_40mm_M203` and `UGL_40x36`; ammunition `agh_ammo_40mm` | GL-01. |
| Placed hook | items `agh_placed_short`, `agh_placed_long` | PLC-01. |
| Grapple gun | weapon `agh_gun`; hidden one-hook magazine `agh_gun_hook` (scope 1); ammunition `agh_ammo_gun` | GUN-01, ITM-04. |
| Anchor | `agh_anchor` | The object a rope hangs from and carries its state; invisible, no inventory, not a vehicle other mods act on (ROPE-08). |
| Rope | No class: local simple objects of the game's rope segment model, `\A3\Data_F\proxies\Rope\rope.p3d`, that each machine with a player makes, one from each point of the rope's pose to the next (C4) | ROPE-01, ROPE-08. No engine rope, so nothing breaks it (ROPE-06). |
| Grapple line | `agh_line_anchor` | The line's anchor; never offers get on or retrieve. |
| Missed hook | `agh_hook_holder`, a falling ground holder | THR-03, GL-02. |
| Editor and Zeus rope | `agh_editor_rope`, in an editor category the game defines | MSN-01, MSN-02. |
| Sounds | `agh_snd_catch`, `agh_snd_miss`, `agh_snd_gun` | FB-02, SIG-01. |

### 6.2 Settings

All CBA settings, global (the server's value overrides every client's), in the category of the mod:

`agh_ropeLengthShort`, `agh_ropeLengthLong`, `agh_throwReachHorizontal`, `agh_throwReachVertical`, `agh_gunRange`, `agh_speedUp`, `agh_speedDown`, `agh_speedSlide`, `agh_speedSide`, `agh_speedMotor`, `agh_loadFloor`, `agh_ropeLimit`, `agh_edgeTopNormal`, `agh_edgeTopDepth`, `agh_edgeDrop`, `agh_edgeCatchHeight`, `agh_edgeCatchDepth`, `agh_roomHeight`, `agh_roomDepth`, `agh_roomWidth`, `agh_reelSpeed`, `agh_enableThrown`, `agh_enable40mm`, `agh_enableGun`, `agh_enablePlaced`. Defaults and ranges are in `04-functional-requirements.md`, section 1.

### 6.3 Keybinds and scroll-menu actions

CBA keybinds `agh_climbUp`, `agh_climbDown`, `agh_slide`, `agh_letGo`, `agh_climbOver` (CTL-01), `agh_moveLeft`, `agh_moveRight` (CLB-11) and `agh_pushOff` (CLB-12), with their defaults in `04-functional-requirements.md`, registered under the CBA mod name `Grappling hooks`, so `["Grappling hooks", "agh_letGo"] call CBA_fnc_getKeybind` finds one.

The scroll-menu actions of CTL-02 are `addAction` actions on the player's own unit (C6), so `(actionIDs player) apply { (player actionParams _x) select 0 }` lists their titles, and an action's condition, `(player actionParams _id) select 7`, says whether it is offered now. The titles in English: "Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"; the actions of slide, climb up, climb down, climb over, move left, move right and push off take their titles in the milestone that builds them.

### 6.4 State a check may read

| Where | Variable | Type | Meaning |
|---|---|---|---|
| Anchor, public | `agh_holder` | object | The holder, or `objNull`. |
| Anchor, public | `agh_length` | number | Rope length in metres. |
| Anchor, public | `agh_bottomASL` | position | The rope's bottom end. |
| Anchor, public | `agh_item` | string | The item class a retrieval gives. |
| Anchor, public | `agh_source` | string | `thrown`, `40mm`, `placed`, `editor`, `zeus`; `gun` on a line anchor. |
| Line anchor, public | `agh_shooter` | object | The unit that fired the line, who alone is ever its holder (GUN-05). A line anchor also carries `agh_holder`, `agh_length`, `agh_bottomASL`, the point the shooter's hands were at when they fired, `agh_item` `agh_gun_hook`, `agh_source` and `agh_facing`. |
| Anchor, public | `agh_facing` | number | Direction out over the drop, in degrees. |
| Anchor, local to each machine with a player | `agh_ropeDrawn` | array of positions | The points, ASL, this machine draws the rope through, from the top along the rope to its free end; on a line anchor, from the hook to the gun in the hands. |
| Mission, public | `agh_ropeCount` | number | Ropes up, as the server counts them. |
| Unit, public | `agh_onRope` | object | The anchor or line anchor the unit holds, or `objNull`. |
| Unit, local to its machine | `agh_climbState` | string | `OFF`, `HOLDING`, `CLIMBING_UP`, `CLIMBING_DOWN`, `SLIDING`, `MOVING_SIDEWAYS`, `PUSHING_OFF`, `AT_TOP`, `AT_END`, `CLIMBING_OVER` (`02-domain-model.md`, section 4); on the grapple gun's line `HOLDING`, `MOTOR_UP`, `MOTOR_DOWN`, `AT_TOP` (section 5 of the same file). |
| Unit, public | `agh_gunState` | string | `LOADED`, `HOOK_OUT`, `ON_LINE`, `REELING`, `DISABLED` (section 5 of the same file). |

These are written only by the mod; a check never writes them.

### 6.5 Functions

Client functions, which the actions and keys call and a check may call on the machine where the unit is local. Each takes one array; none returns a result: the outcome shows in 6.4 and 6.6.

| Function | Arguments | Process |
|---|---|---|
| `agh_fnc_getOn` | `[unit, anchor]` | PR-06 |
| `agh_fnc_setClimbInput` | `[unit, "up" \| "down" \| "slide" \| "none"]` | PR-07 |
| `agh_fnc_setSideInput` | `[unit, "left" \| "right" \| "none"]` | PR-07, CLB-11 |
| `agh_fnc_pushOff` | `[unit]` | PR-07, CLB-12 |
| `agh_fnc_letGo` | `[unit]` | PR-09 |
| `agh_fnc_climbOver` | `[unit]` | PR-08: at the top (CLB-06, CLB-08), or onto a top within the reach to step off (CLB-15) |
| `agh_fnc_retrieve` | `[unit, anchor]` | PR-10 |
| `agh_fnc_placeHook` | `[unit, itemClass]` | PR-05 |
| `agh_fnc_zeusPlace` | `[unit, positionASL, direction]` | PR-16 |
| `agh_fnc_zeusRemove` | `[unit, anchor]` | PR-17 |

Throwing and firing are done with the engine's own commands (`forceWeaponFire`, `fire`), as a player's input would.

One query a check may call on any machine, the server included: `[anchor, hip] call agh_fnc_ropePose` returns the points, ASL, that the rope's state poses, through `hip`, the point the holder hangs from it by (an ASL point, or `[]` for none), and for a line anchor the line from its hook to the rider's hands given there. With `[anchor] call agh_fnc_ropeHands` on the server, which gives that point for a rope and a line alike, as `hip`, it is the server's rope, against which MP-01 measures every machine's `agh_ropeDrawn`.

Server functions, the only ones a client may remote-execute, each whitelisted for the server alone (AUTH-07). A malicious-intent check calls them directly with forged arguments:

| Function | Arguments |
|---|---|
| `agh_fnc_srvGetOn` | `[unit, anchor]` |
| `agh_fnc_srvLanding` | `[unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival]`; `arrival`, the hook's velocity at contact, may be left out |
| `agh_fnc_srvGunMiss` | `[unit]` |
| `agh_fnc_srvHeight` | `[unit, heightOnRope]` |
| `agh_fnc_srvLeave` | `[unit, "letGo" \| "ground" \| "down"]` |
| `agh_fnc_srvClimbOver` | `[unit]` |
| `agh_fnc_srvAnim` | `[unit, move]`, a rope state of the mod's or a game state a climber leaves the rope in |
| `agh_fnc_srvRetrieve` | `[unit, anchor]` |
| `agh_fnc_srvPlace` | `[unit, itemClass]` |
| `agh_fnc_srvZeusPlace` | `[unit, positionASL, direction]` |
| `agh_fnc_srvZeusRemove` | `[unit, anchor]` |

Server-to-client functions are whitelisted for clients alone: `agh_fnc_clAnswer`, `agh_fnc_clRelease`, `agh_fnc_clGunLoad`, `agh_fnc_clRopeAppeared`, which is the one join-in-progress entry per rope, tied to its anchor, and `agh_fnc_clAnim`, which shows a climber in a state on the other machines, with one join-in-progress entry per climber, tied to the unit, for its last rope state while the server has it holding a rope or a line, removed when the server frees the hold however it ends. No machine puts a unit that is dead or down in a rope state.

### 6.6 Events

CBA local events the mod raises, which a check or another mod may listen to:

| Event | Raised on | Arguments |
|---|---|---|
| `agh_ropeUp` | every machine with a player, when a rope appears there (joining included) | `[anchor]` |
| `agh_ropeDown` | every machine with a player | `[anchor, reason]`, reason `retrieved`, `zeus`, `broken`; on `broken` the anchor is `objNull` where the engine or a script deleted it, since the event reaches the machine after the anchor is gone |
| `agh_holderChanged` | every machine with a player | `[anchor, unit]` (`objNull` when freed) |
| `agh_decided` | the server | `[unit, itemClass, "catch" \| "miss", reason]`, reason `""` on a catch |
| `agh_soundPlayed` | the server | `[soundClass, positionASL]`, once for each catch or miss sound it plays, at the point it plays it (FB-02) |
| `agh_refused` | the acting player's machine | `[unit, reason]` |

Reasons are `taken`, `noEdge`, `noRoom`, `noStamina`, `limit`, `switchedOff`, `outOfReach`; each maps to one hint of FB-03.

### 6.7 How checks drive the game

Every check, the backend's and the test developer's, and every in-game check runs on Shakedown 0.2.1 (section 2), and on nothing else, but for a G7 step Shakedown cannot set up, which the user does by hand ("In-game checks (G7)", below); G1 and G2 are HEMTT's build, lint and name check (section 5). A test developer writes checks from this section, `docs/` and Shakedown's own contract and documentation, without reading the source. Shakedown's documents are cited below by their path in its release, tag `v0.2.1`; its contract is `engineering/spec/contract/` there (`check-api.md`, `cli.md`, `mcp-tools.md`, `result-file.md`), and what it does not do is in its `engineering/spec/00-overview.md`, "Scope".

**One project.** A Shakedown project is a folder with a `shakedown.toml` (`docs/project-file.md`). The repository root is the one project of both roles: its `shakedown.toml` names `tests = "tests"` and `lib = "tests/_lib"`. The tests folder holds `tests/backend/`, the backend's, and `tests/acceptance/`, the test developer's: its checks in one folder per milestone, `tests/acceptance/mNN/`, its findings in `tests/acceptance/findings/mNN/`, the last full run of each milestone in `tests/acceptance/coverage/mNN.md` and how the suite works in `tests/acceptance/docs/`. No file under `tests/` but a check or a library file is `.sqf`. A check's id is its path under `tests/` without `.sqf`, such as `backend/rope/US-009-1` or `acceptance/m01/US-025-3`. Each owner edits only its own folder and its own library files. `shakedown.toml` is the backend's; the test developer reads it and asks for a change to it by a finding. One project means one set of mods, pins and setups, so a setup named in a finding, a check or a gate means the same to both roles, and one kept session serves both.

**The mods.** The project declares, with paths relative to the repository root so a committed file works in every checkout and worktree:

| Mod | `path` | `patch` | `version` |
|---|---|---|---|
| `cba` | the Workshop folder of CBA_A3, item 450814997 | `cba_main` | the `versionStr` of the CBA_A3 version of section 2 |
| `ace` | the Workshop folder of ACE3, item 463939057 | `ace_main` | the `versionStr` of the ACE3 version of section 2 |
| `agh` | the checkout's HEMTT build, `.hemttout/build` (section 4) | `agh_main` | none: it is the build under test |

A `version` is the exact string the result file records for that mod; a start in which a machine loaded another version fails before any check runs, so a Workshop update stops every run until section 2, `include/` and the pins move together (`docs/starting-and-failed-starts.md`, "A mod in another version"). Mods `agt` (Animated Grenade Throwing) and `emr` (Enhanced Movement Rework) come in M11 and M13, with their setups.

**The setups.** On the world `VR`, the mods loaded in the order shown, the framework's addon after them (`docs/project-file.md`):

| Setup | `mode` | Machines | `mods` |
|---|---|---|---|
| `sp-cba` | `singleplayer` | `p1` | `cba`, `agh` |
| `sp-cba-ace` | `singleplayer` | `p1` | `cba`, `ace`, `agh` |
| `dedicated-hc-cba` | `dedicated`, `clients = 1`, `headless = 1` | `server`, `p1`, `hc1` | `cba`, `agh` |
| `dedicated-hc-cba-ace` | the same | the same | `cba`, `ace`, `agh` |
| `dedicated-two-cba` | `dedicated`, `clients = 2` | `server`, `p1`, `p2` | `cba`, `agh` |
| `dedicated-two-cba-ace` | the same | the same | `cba`, `ace`, `agh` |
| `dedicated-late-cba` | `dedicated`, `clients = 1`, `late = 1` | `server`, `p1`; `p2` joins late | `cba`, `agh` |
| `dedicated-late-cba-ace` | the same | the same | `cba`, `ace`, `agh` |

**Three games at most.** No setup runs more than three games at once: the server, every game client, every headless client, and a late client while it is in the game, each count as one. This is the user's decision of 2026-12-08 (`human:casvanluijtelaar`). The project's machine has 4 cores and 15.8 GB of memory, about 11 GB free with no game running. A dedicated server and a headless client take about 2.5 GB each and a game client 3.0 to 3.4 GB, so four games, a server, two clients and a headless client, took 10.5 to 11.3 GB: free memory fell to 0.2 to 0.6 GB within a minute, the machine paged, and the health watch ended checks `invalid` at 0.9 to 9.4 frames a second (`docs/milestones/m00.md`, "G3 and G4 on Shakedown"). Shakedown 0.2.1's project file has no key for a game's launch options, so no memory cap can be set instead. Each dedicated setup therefore has one shape, and each shape shows the promises about more than one machine that need it:

- **`dedicated-hc-*`**, the server's authority and the headless client: a client asks and the server decides (P1, MP-04), the client draws the server's rope (MP-01), a client's hold on a dedicated server, and the headless client that runs no player code and sends no request (PLAT-05, AUTH-02). It starts every kind of machine a dedicated session has, so G5 reads it.
- **`dedicated-two-*`**, two players at once: one climbs while the other watches and draws the rope through the hip it sees (MP-01, MP-06); one is refused a rope the other holds (AUTH-04, AUTH-09); one sends forged requests for the other's unit (AUTH-02, AUTH-03); one retrieves a rope the other placed, and a rope stays when its placer leaves (MP-03, PLAT-09).
- **`dedicated-late-*`**, a player who joins in progress (PLAT-08, C5): the check joins `p2` at the point the promise needs, and from then on `p1` and `p2` are two clients in the game.

**Two players wait on another machine.** This machine runs `sp-*`, and `dedicated-hc-*` when the user asks for it (section 5, "Once, in singleplayer"), and not `dedicated-two-*` or `dedicated-late-*`: the user's decision of 2026-12-10 (`human:casvanluijtelaar`). Two game clients beside a server leave it 1.5 to 3.5 GB free, and 1.5 GB in `dedicated-two-cba-ace` is the lowest of any setup; a client that joins or comes back takes the other under the health watch's floor, so about half the repeats of a check that joins or sends away a client end `invalid` (`docs/milestones/m00.md`, "G3, G4 and G5 in three games at most"); and Claude Code stops a round's shell that waits on a run when free memory falls low. These setups stay in `shakedown.toml` and in the table above, and their checks keep naming them; the promises only they show, those of the two bullets above, are run on another machine (`plan/deferred/07-multi-player-setups-on-another-machine.md`, DEF-07).

MP-01 holds each machine to the server's rope, not to another client's, and each machine draws a rope from the state on its anchor and the hip it sees (P2, C4), so what one machine draws does not depend on which other machines are in the game. A promise about every machine is therefore shown machine by machine, each kind in the shape that has it, and never needs every kind at once. A promise that would take a fourth game is split into checks of these shapes. A check that joins a late client, or brings back one that left, keeps the count at three or under.

A check names the setups it runs in with `// @setups`; a check runs in singleplayer unless its promise needs more than one machine, then in the dedicated shape its promise needs, and with ACE only when its promise concerns ACE. Which of these setups a gate runs is in section 5, "Once, in singleplayer". The player-hosted setups and the Linux dedicated setups come with M16, as setups that SPK-04 and SPK-06 add to Shakedown (`plan/implementation-plan.md`, section 4). Shakedown 0.2.1 has neither, nothing is built for them before M16 (ORD-05), and no check runs on anything but Shakedown to reach them.

**A check.** One `.sqf` file under the project's tests folder, with a header (`// @check <ID> <sentence>`, `// @tags`, `// @setups`, `// @timeout`, `// @reset`) and an SQF body; no `#include` and no macro, so a check writes `agh_fnc_getOn`, not a macro for it. Its id is its path under the tests folder without `.sqf`, such as `backend/rope/US-009-1`. It is named by the ID it holds the mod to, a story's criterion or a requirement, and tagged with that ID and with tags its role owns: a backend check with `backend`, `backend-mNN` for its milestone and `backend-<area>` for the area it drives, and `G5`, `G7` or a spike's ID where it is one; an acceptance check with `acceptance`, `acceptance-mNN` and the ID of every finding it proves (`docs/writing-checks.md`; `engineering/spec/contract/check-api.md`, "The check file"). Helpers that several checks share are files of the library folder, `tests/_lib/`, each compiled on every machine as `skd_lib_<file name>`: the backend's are named `backend_<name>.sqf` and the test developer's `acceptance_<name>.sqf`, and neither role reads the other's.

**Machines.** `server`, the game clients `p1` to `pN` and the headless clients `hc1` to `hcN`; the groups `all`, `clients` and `headless`. A check's body runs on the lead machine, `server` on a dedicated session and `p1` in singleplayer, and reaches every other machine with `skd_fnc_on` and the waits and assertions, which take the machine they run on; code sent to a machine sees only the `args` it is given. `["p1"] call skd_fnc_player` names a player's unit in every setup (`docs/dedicated-sessions.md`).

**Building the scene.** The session plays one mission Shakedown generates, with `p1` at `spawn` and no mission file of the mod's. A check creates everything it needs by script, units, buildings and items, with `skd_fnc_create` and `skd_fnc_place`, and puts ropes up through the mod's own functions (6.5). No Eden step. Before every check the session is reset in place: everything any check created on any machine is deleted, and players, time and weather are restored. State the reset cannot name stays, such as `agh_ropeCount`, a variable on a unit or a CBA setting a check changed; a check that changes such state registers a `skd_fnc_cleanup` on the machine where it lives, and a check that needs a fresh mission says `// @reset mission` (`docs/scenes-resets-and-cleanups.md`, "A check that needs a fresh mission"). A check that needs a setting other than its default sets it on the server with CBA's `CBA_settings_fnc_set` and registers the cleanup that sets it back.

**Late joiners, leaving and headless clients.** The late client of `dedicated-late-*`, `p2`, is not started with the session: the check joins it with `["p2"] call skd_fnc_join` at the point the promise needs, after the scene is built, as a player joins in progress, and raises its `@timeout` by about 40 s per join. `["p2"] call skd_fnc_leave` has the server kick the client, which it sees as a disconnect (`PlayerDisconnected`), and `skd_fnc_join` brings it back. The reset before the next check restores the machines the session started with. A check cannot make a client crash: a game process that ends without the runner asking makes the check `invalid` (`docs/outcomes-and-broken-sessions.md`), so the crash half of PLAT-09, US-029 and US-031 is a G7 step the user does by hand, ending a client's game process while a check holds the situation, until Shakedown lets a check do it (DEF-05). The headless client `hc1` runs no player code; a check asserts on it with `["hc1", { ... }] call skd_fnc_on` like on any machine.

**Actions are called, not pressed.** A check calls the functions of 6.5 on the machine where the unit is local, through `skd_fnc_on`, and throws and fires with the engine's commands there. It uses a scroll-menu action of 6.3 as the player's own choice by its title, `["p1", target, "Get on rope"] call skd_fnc_useAction`, which waits until the action is offered and in reach; it presses a CBA keybind of 6.3 by its mod and action names, `["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey`, which runs the keybind's code as a press does; and, from M10, it uses an ACE interaction action by its path of action names with `skd_fnc_useAceAction`, the paths named in 6.3 by M10 (`docs/ace-interaction.md`). A check cannot send a real key to the game's window. How a key, a look and a feel come across is an in-game check of G7. A check asserts on 6.4 and 6.6.

**Events.** A check records the events of 6.6 on the machines it names with `["all", "agh_holderChanged"] call skd_fnc_record`, waits for one with `skd_fnc_waitEvent` and reads them, with each machine's clocks, with `skd_fnc_events`. Recording ends with the check (`engineering/spec/contract/check-api.md`, "Recording events").

**Waiting.** A check waits with `skd_fnc_waitUntil`, `skd_fnc_expectOn`, `skd_fnc_expectEach` and `skd_fnc_expectAgree`, each with a ceiling, and never sleeps a fixed time; Shakedown's API has no sleep. `skd_fnc_expectAgree` with a tolerance holds MP-01's promise that machines read the same.

**Results.** Each check execution ends `pass`, `fail` or `invalid`, with a reason when it is not `pass` (`docs/outcomes-and-broken-sessions.md`). `fail` is the mod's or the check's; `invalid` means the environment stopped the check from reaching a verdict, says nothing about the mod, and is run again. `shakedown run` exits 0 when every check passed, 1 when one failed or a repeated check was `flaky`, 2 when none failed and one was `invalid` or not run. Each run writes `result.json`, valid against Shakedown's `result.schema.json`, and each machine's log and each check's log lines, in the project's `.shakedown/runs/<run id>/`, which git ignores; the result records the game version and, by each mod's `patch`, the version every machine loaded. What a round keeps is the run's summary line, its run id and its result in the report or coverage file the round writes.

**Script errors.** A script error on any machine during a check fails it, `fail` / `script-error`, naming the machine, the error, its file and line, and the step. A check that means to cause one wraps the code in `skd_fnc_expectError` (`docs/script-errors-and-logs.md`).

**The mod's own log.** The mod writes to the RPT only its start line (`AGH|start|<version>`), errors, and one line per refused malformed request (`AGH|refused|<function>|<sender>`). Each check keeps every machine's log lines for it in the run folder, `checks/<n>/<machine>.log`, and `shakedown logs --machine <m> --run <id> --check <id> --grep <regex>` reads them; a promise about the RPT during a check, such as AUTH-03's line logged once, is judged from them. A promise about the game's start, such as the start line or G5's absent warning box, is judged from the machine's whole log, which `shakedown logs --machine <m>` with no `--run` reads while the session runs, since a run's lines begin at the run's start marker, after the game started (`docs/script-errors-and-logs.md`). A promise of no warning box holds on every machine but for the one line a dedicated server of game 2.22 writes during engine start-up, which is accepted on `server` alone and only as that whole line, by the two greps of section 5, "The engine's start-up line" (https://github.com/casvanluijtelaar/shakedown/issues/1).

**The filter.** A check is selected by its id or its tags, `shakedown run <id>...` or `shakedown run --tag <tag>`, and `shakedown list` shows a selection without the game. A check matches when it carries any tag given, and no folder selects its checks, so a round selects by its own role's tags or by check ids; an ID tag such as `US-009` selects the checks of both roles. A finding's `checks` key names check ids, and every check that proves a finding also carries the finding's ID as a tag, so `shakedown run --tag <finding ID>` reruns it. A case a check tries that a round must run alone, such as one height of a let go, is a check id or a tag of its own. A promise the coordinator defers after its finding's fix rounds, as a `Deferred` concept with acceptance criteria in `plan/deferred/`, is held by an acceptance check of its own, tagged `acceptance`, the deferral's ID and the finding's ID but not `acceptance-mNN`: G6 leaves it out, the finding takes a `verified` entry that names the deferral, and `shakedown run --tag DEF-NN` runs it for the deferral's acceptance criteria, so the promise stays held and in sight rather than skipped. The check returns to `acceptance-mNN` when the deferral's work lands. `--each-setup` runs the selection in every setup its checks name, one session after the other, with no session running; against a kept session a run takes the setup that session has.

**Repeats and slow steps.** `--repeat <n>` runs each selected check `n` times in a row, each with its own reset, and sums each up as `pass`, `fail`, `flaky` or `invalid` (`docs/every-setup-and-repeats.md`). A round and a gate run each check once (section 5, "Once, in singleplayer"). `shakedown.toml` keeps `slow_step` at 10 s, Shakedown's default: a step longer than that, and a check that took more than half its `@timeout`, is flagged `slow` in the run's lines and the result, and a round names its slow steps in its report. A join, about 40 s, is always flagged and expected.

**The health watch.** While a check runs, Shakedown watches each machine's frame rate, its answer time and its clocks, and ends a check `invalid` / `unhealthy` when a machine's mission time or frame number stands still, its frame rate falls under 10 a second or its answers take over 2 s, and `invalid` / `machine-lost` when a machine stops answering for 10 s or its process ends (`docs/outcomes-and-broken-sessions.md`). The game's clock stands still while the machine's display is disconnected or asleep, so a run made then ends `invalid` and is run again with the display awake. Each check's `@timeout` and the run's ceiling, the sum of its checks' timeouts plus 60 s, end a check or a run that hangs.

**A session kept up, and reload.** One Shakedown session serves every run and reload of one round's turn in one setup, so a change costs a reload and not a game start (`docs/reloading.md`). `shakedown.toml` declares, for the mod `agh`, `source = "addons"`, `prefix = 'z\agh\addons'` and a `rebuild`: a command in `tests/backend/` that copies the changed loose files of `addons/` to the same paths below `z\agh\addons` in the game folder, which the game reads through file patching. It writes nothing the game holds, never rewrites a PBO, and exits 0 within Shakedown's ceiling of 120 s when the copy succeeded; when no game process runs, as at a game restart, it also runs `hemtt build`. It copies no model, animation or Blender source, and removes any from the copy, so the game plays the binarized models and animations of the build, as a release ships them; a changed model or animation reaches the game at its next restart, when the rebuild builds it. `shakedown reload` then applies the level each changed file needs: none for a check, which is read from disk at each execution, and none for a library file, which the reload compiles again on every machine; `mission-restart` for a changed `.sqf` of the mod, after which every machine runs the new code, with each check's `reload` field `partial` until the next game restart for code a `postInit` took by value; `game-restart` for a new or deleted file, for config, string tables and every `.hpp`, `.inc` or `.ext`. The game reads the loose copy below `z\agh\addons` before the build, so a turn mirrors its own worktree's `addons/` there before its first `session start`, and no loose copy another worktree left decides what runs. A session belongs to the round that started it from its own worktree's `shakedown.toml`: no other round runs against it, reloads it or stops it.

**Fast turns.** A game start costs 40 to 60 s in singleplayer and 45 to 80 s on a dedicated server, a mission restart about 10 s and 50 s, and a changed check nothing, so a round spends its turn on reloads and runs against a kept session, and these rules hold for both roles (`docs/sessions-and-the-runner.md`, `docs/reloading.md`):

- **SPD-01** While it works, a round starts one session in the setup its work needs, `shakedown session start --setup <setup>`, and runs every check against it with `shakedown run <id>...` or `--tag`. `shakedown run --setup` and `--each-setup` start and stop a session of their own and are for a whole pass nobody waits on between runs: a gate run, an acceptance round's full run and its coverage.
- **SPD-02** A round works in `sp-cba` first and takes a dedicated setup, or a setup with ACE, when the promise it works on needs it; a check names a dedicated setup only for a promise about more than one machine, and only the shape that promise needs ("Three games at most", above).
- **SPD-03** After a change a round runs `shakedown reload`, never `session stop` and `session start`. It makes the changes that need a game restart together and early in a turn, new and deleted files and config among them, and then works in `.sqf`, which takes a mission restart.
- **SPD-04** A check cleans up what Shakedown's reset in place, under 1 s, leaves (`docs/scenes-resets-and-cleanups.md`, "The reset between checks"), and says `// @reset mission`, about 2 s in singleplayer and 50 s on a dedicated server, only for state no cleanup can name.
- **SPD-05** A check joins a late client with `skd_fnc_join`, about 30 to 40 s, only where its promise is about joining late, and holds one such promise.
- **SPD-06** A check's `@timeout` is about three times what a passing execution takes, at least 30 s, so a hang ends within that and not within the default 120 s.
- **SPD-07** A round runs the checks its change touched, by id or by its role's tags, and the whole of a milestone's tag only for a gate or a full round.
- **SPD-08** A round looks into a failed or broken session with `inspect`, `exec`, `logs` and `errors` before it acts, and brings a broken session back with `shakedown reload`, which restarts the game, rather than with a new session.
- **SPD-09** A round drives Shakedown through its agent tools as through the command line: `run_start` returns at once and the round polls `run_status` with a wait of up to 50 s; `session_start` and `reload` answer after 50 s with `starting` or `applying` while they go on, and the round polls `status`.
- **SPD-10** A library file is small and shared with care: one that does not compile fails every check of both roles. A round that changes one reloads and runs one check of each role that uses the library before its other runs.
- **SPD-11** A round never works around a problem in Shakedown: a command that fails, hangs or refuses where Shakedown's documentation says it works, an outcome neither the check nor the mod explains, or something the checks need that Shakedown lacks. A round first rules out its check and the mod, as SPD-08 says, and Shakedown's own documented answers, such as `shakedown reload` for a broken session, are not workarounds. Beyond them it does not start the game by hand, run a check by any other means, edit Shakedown's files, its output or its session, retry until a run passes, or bend a check around the problem. It stops the work that needs Shakedown, stops its session, and reports the command it ran, what Shakedown answered, the run or session id and Shakedown's version, with the way forward it suggests: a fix or a feature in Shakedown, another Shakedown version, or a change to the spec. A problem in Shakedown is not a finding against the mod.

**In-game checks (G7).** Each look and feel a milestone's G7 asks for is a backend check in `tests/backend/g7/`, tagged `G7` and with its milestone, that builds the situation in the setup it needs, makes sure by waits that what the user is to judge is there and in reach, and ends with `["p1", [<things to look for>]] call skd_fnc_handOver` to the game client whose window the user takes (`docs/handing-over.md`). Each runs alone, `shakedown run --setup <setup> <id>`, while the user is at the machine to take the client's window. The hand over ends the run with the session up and `ready`, the list of things on the client's screen under `Shakedown: look for`; the user plays from there, and the round records what the user says in the milestone and stops the session with `shakedown session stop` when the user is done. A hand over to `server` or a headless client is refused. A look that needs what Shakedown cannot set up, such as a server with BattlEye on, which Shakedown leaves out of its scope, is a step the user does by hand, written out in the milestone's G7 and, where it fits, its demo, with what to look for; it is the one kind of check that does not run on Shakedown.

**Agent tools.** `shakedown mcp` gives a Claude Code session every command as a tool, with the same results as the command line (`docs/agent-tools.md`). The repository root's `.mcp.json` declares the project's server, so a session started at the root has it. Every tool works, and a round looks into a failed check in the kept session with `inspect`, `exec`, `logs` and `errors` before it reloads or stops it.

**A round works on its branch.** A round works on its branch, `<role>/<topic>`, in a worktree beside the checkout, and runs there everything its work needs, the game included; it fixes what fails where it fails and commits its results and fixes on the same branch. A subagent never pushes. The coordinator fast-forwards `main` to the branch once every gate of what it touched has passed, pushes `main` and deletes the branch. The results are commits: a gate's summary line and run id in `docs/milestones/mNN.md` for the backend, the coverage and findings files for the test developer, and the session's commit messages.

**One session at a time.** The machine runs one Shakedown session at a time, which Shakedown enforces: a second `session start` is refused while one runs. Before its first run a round reads `shakedown status`: the machine is free when it shows no session. A session whose id has no folder under the round's own worktree, in `.shakedown/sessions/`, belongs to another round; the round waits, reading `shakedown status` once a minute for at most 30 minutes, and then stops and reports it, and never stops another round's session. A round leaves the machine free by `shakedown session stop` before its turn ends, pass or fail, and sees `shakedown status` show no session; the runner exits by itself 60 s later.

**What the machine needs before a run,** which a round checks before its first run of a turn: `shakedown version` prints the version of section 2; Steam runs and is logged in, which `shakedown session start` checks before any game process starts and refuses naming it, so a round starts Steam and starts the session again; the drive of the game and the checkout has at least 10 GB free, read in the round's shell (Shakedown refuses a start under 2 GB on the drive of the project's `.shakedown` folder); the Workshop serves the CBA and ACE versions `shakedown.toml` pins, which the first `session start` checks; and the machine's display stays on, unlocked and awake for the turn, as the health watch needs.

## 7. How each choice serves each principle

✔ serves it, · neutral, ✖ costs it (with the reason in the last column).

| Choice | P1 Authority | P2 Locality | P3 JIP and disconnect | P4 Cost per rope | Note |
|---|---|---|---|---|---|
| C1 The server creates every anchor, line and ground holder, and with the anchor the rope's state as public variables on it | ✔ | ✔ | ✔ | ✔ | State arrives with the object and goes with it. |
| C2 Requests go to the server by `remoteExecCall` to named functions; the claim is one unscheduled step; the sender is checked against the unit's owner | ✔ | ✔ | · | · | Two grabs in one frame give one holder (test `mp-claim-race`). |
| C3 The climber's own machine runs the climber's swing each frame, a point at the hip under gravity and damping on a rope that goes slack but never longer, kept out of surfaces by rays on the geometry LOD (CLB-14), and moves the unit itself to it each frame with `setVelocityTransformation`, with half the swing's velocity, attached to nothing, within the server-granted range | ✔ | ✔ | · | ✔ | The unit is local there and only that machine moves it (P2); the server grants the range and checks nothing per frame (P1, AUTH-06). A unit attached to nothing turns, aims, uses the sights, reloads and opens the scroll menu by the player's own input, which an attached unit does not (CLB-03, CTL-02; `research/05-engine-player-on-rope.md`, section 2), as Advanced Urban Rappelling leaves its player (the user's decision of 2026-12-16, `research/01-advanced-grappling.md`, section 8.10). Every other machine draws the unit where the climber's machine puts it, run on by the velocity it carries until the next update: with the whole swing's velocity a push off was drawn within 0.03 m a frame, but a frame the climber's game held 0.54 s was drawn on ahead and back by up to 0.14 m (US-074); with half of it, both stay within 0.08 m on the server and the headless client of a dedicated server, under the 0.1 m bar (MP-06, US-074, SPK-08; `docs/milestones/m05.md`). Each machine poses the rope through the hip it sees, so the drawn rope follows the swing everywhere (C4, MP-01). A point mass costs a few vector sums a frame; the keep-out's rays are the cost to watch, measured in SPK-08 (P4, PERF-02). Per-frame cost only on the climber's machine. |
| C4 Every machine with a player draws each rope itself, as local simple objects of the game's rope segment model, posed from the rope's state: straight down from the lip to the bottom, the spare length a fixed coil there, and through the holder's hip as that machine sees them; each object at the model's own size at every distance, and made a feature with `setFeatureType 1` | · | ✔ | ✔ | ✔ | Drawn alike on every machine, a late joiner included, and never at the map origin (MP-01; SPK-01 and its follow-up, `docs/milestones/m00.md`). Seen by everyone near it, as thick as the game's own rope (ROPE-05): the engine stops drawing an object by how small it shows on screen, a feature or not, which for a segment, 0.3 m across, is about 20 m away (M00's G7). Segments scaled up with the distance, which show farther, are rejected (section 8). The engine took all 2,000 objects of 20 long ropes as features in M00's runs of 2026-11-04 (`docs/milestones/m00.md`). No per-frame script while nobody is on it; while held, posed again in each frame the hip has moved 2 cm within 50 m of the player's view, and at most 20 times a second further off; on the climber's own machine by the hold, once it has placed the climber, since posed before it the rope hangs where the last frame had them. It does not sway, and runs straight through what sticks out below the lip, until the rope that swings of M14 (ROPE-09, ROPE-10; SPK-07, `plan/milestones/m14.md`). |
| C5 One join-in-progress entry per rope, tied to its anchor; functions compiled at pre-init | · | · | ✔ | ✔ | A joining player gets each rope once, nothing for removed ropes (test `mp-jip-state`). |
| C6 Every interaction-menu action is on the player's own unit, added by the player's machine and again on every unit change: get on and retrieve are offered while a rope the machine has from its join entry is in reach, place hook while the unit carries a placed hook, the actions of a player on a rope or line while the unit is on it (CTL-02); keys are CBA keybinds; nothing in the commanding menu | · | ✔ | ✔ | ✖ | Survives respawn (test `mp-action-presence`). An action on another object shows only while the crosshair is on it (the same test), and the anchor is invisible (ROPE-08), so the rope's actions cannot sit on the anchor, nor on the drawn rope, whose local simple objects take no actions (C4). Cost: the menu's condition looks for a rope in reach at most five times a second on a machine with a player, one distance per rope up. A mission's `removeAllActions` (US-052) takes them away and the game raises no event for it, so the machine looks once a second whether the unit still has each of them and adds them again. |
| C7 The server frees a rope on disconnect and treats a dead or null holder as free | ✔ | · | ✔ | · | A missed event never blocks a rope. |
| C8 The shooter's machine reports a hook's first contact; the server reruns reach and edge checks | ✔ | ✔ | · | ✔ | Only the shooter's machine sees hits on buildings (test `hook-projectile`). |
| C9 The grapple gun has one hidden one-hook magazine, refilled only on the server's word; spare copies are removed | ✔ | ✔ | · | · | Engine shot, sound, animation and AI hearing; dry click for free. |
| C10 A missed hook becomes a falling ground holder of the mod's class, made by the server | ✔ | ✔ | ✔ | · | Seen by joining players; no grenade pick-up takes it. |
| C11 All tunables are global CBA settings | ✔ | · | ✔ | · | Every machine has the server's values. |
| C12 Everything ACE in one addon with `skipWhenMissingDependencies` | · | · | · | · | Serves CMP-01: no server or client stops without ACE. |
| C13 Catch and miss sounds are played once by the server at a point | ✔ | · | · | ✔ | One call reaches every player. |
| C14 The edge finder is a short probe at the landing point; the full scan only for placements | ✔ | · | · | ✔ | Under 1 ms per landing. |
| C15 A rope break releases the holder and clears state | · | · | ✔ | · | Serves ROPE-07. |
| C16 Lower-case names, no extension | · | · | · | · | Serves PLAT-02 and PLAT-03. |
| C17 One test framework, Shakedown 0.2.1, for the backend's checks, the acceptance checks, the gates and the in-game checks, in one project with a folder per owner | · | · | ✔ | · | A late join, a leave and a rejoin are scripted (`skd_fnc_join`, `skd_fnc_leave`), and `skd_fnc_expectAgree` compares every machine, so P3 is checkable; a crash is not, until DEF-05. One session serves a round's runs and a changed `.sqf` reloads by a mission restart, so a fix costs seconds, not a game start. |

## 8. Alternatives rejected

| Alternative | Rejected because |
|---|---|
| The throwing client creates the rope | The rope would depend on that client: it could be forged, and its fate when the client leaves is the engine's (P1, P2, MP-03). |
| Requests as CBA events | A CBA event does not carry its sender, so the server cannot check who asked (AUTH-02). |
| A scheduled claim handler (`remoteExec`, `spawn`) | The scheduler can pause between reading and writing the holder, letting two players on (AUTH-04). |
| Moving the climber with `setPosASL` each frame | A watcher saw it "jittery and glitchy" (test `player-hold-methods`; MP-06). |
| Hanging the climber by `attachTo` from a helper moved with `setVelocityTransformation` | A watcher drew it smoothly (SPK-08), but an attached player does not turn, aim, use the sights or reload by their own input, and their scroll menu does not open: the user could not use the scroll menu, switch weapons or look up and down in M05's G7 check (`plan/milestones/m05.md`; `research/05-engine-player-on-rope.md`, section 2). The unit moved itself with half the swing's velocity is drawn within the same bar (C3). |
| Walking the wall and pushing off as set movements: a fixed sideways speed that leaves the player where they stop, within 30° of straight below the lip, and a push off out 1.5 m and back in 2 s | The user's decision of 2026-11-04 (`human:casvanluijtelaar`): a climber hangs as a weight on a rope fixed at the top, which gravity keeps pulling back under it (CLB-14). A set movement does not drift back, cannot swing a player to a balcony or into a window, and its fixed reach would be one more rule to grant and check (AUTH-06). |
| Advanced Grappling's climber code, which is Advanced Urban Rappelling's `AUR_Rappel`, for the climber's motion | The user's decision of 2026-11-04: its motion is read for ideas and never reused (`research/01-advanced-grappling.md`, section 8); how a player uses their weapons, looks round and uses the scroll menu on a rope follows it, the user's decision of 2026-12-16 (section 8.10). It runs in a scheduled loop and places the player with `setPosWorld` and no velocity, which gives a watcher nothing to predict with (MP-06), and its keep-out ball, 1.7 m across round one point, lets no window through. The keep-out of CLB-14 covers the body from the feet to the shoulders with a few rays across the ground along and beside the step, not a ball of rays all round. |
| An action added once to the player | Lost on respawn (test `mp-action-presence`; CTL-03). |
| ACE actions added to single objects from one machine | They exist only on that machine; a joining player lacks them (CTL-03). |
| One public variable holding every rope | Resent whole on every change, to every machine (P4). |
| An engine rope (`ropeCreate`), made by the server or by each machine | Each machine simulates it apart. In SPK-01 and its follow-up no client drew the server's shape (2.2 m to 3.8 m off), a late joiner drew the rope of an attached anchor at the map origin, `ropeUnwind` put points at the origin, and a rope a client makes from its own local helpers still reaches every machine (MP-01). |
| A scripted chain that swings (Verlet), drawn by every machine | Drawn alike within 0.83 m in SPK-01's follow-up, a margin of 17 cm, at 2.0 ms a frame for each held rope on every machine with a player (P4, PERF-05). Its cheaper forms, with collision, are tried in SPK-07 before M14 (`plan/implementation-plan.md`, section 4). |
| A drawn rope whose segments are scaled up with the camera's distance, so it shows from as far as the wall it hangs on | The user's decision of 2026-12-17 (`human:casvanluijtelaar`), from M00's G7 check of ROPE-05: "the rope is waaay to thick. go back to the arma native rope, even if that means not seeing the rope from far away". It also costs each machine with a player a look at every rope's distance four times a second (P4). |
| A rope with a free bottom end | Each machine simulates the free end itself; in test `rope-mp-sync` it lay up to about 26 m apart between machines (MP-01). |
| A grapple gun with no magazine that fires by script | No sound, animation, recoil or AI hearing, and other clients barely saw its hook (test `grapple-gun-no-ammo`). |
| A thrown hook with a grenade's fuse and bounce | Raises no single first-contact event and explodes on its fuse (test `hook-projectile`). |
| Leaving a missed hook as a projectile | ACE's grenade pick-up takes it and it disappears by its fuse (test `throw-mod-hook`; THR-03). |
| ACE as a hard dependency, or an ACE addon without `skipWhenMissingDependencies` | Stops a server without ACE at a warning (test `ace-optional-addon-start`; CMP-01). |
| Scripted sounds to alert AI | Scripted sounds do not reach AI (test `ai-hearing`). |
| A test runner of the mod's own, in PowerShell or Python, beside or instead of Shakedown | A runner of the mod's own starts the game for every run and reads the RPT afterwards; Shakedown keeps a session up, reloads a changed `.sqf` by a mission restart, judges script errors per machine and step, and tells the environment's failure from the mod's (section 6.7). Two runners would split the checks and the gates. A setup Shakedown lacks is added to Shakedown, never run on a runner of the mod's own. |
| SteamCMD to install the game | SteamCMD needs a logged-in account against Steam Guard, while the Steam client is already logged in. SteamCMD installs only the Linux dedicated server of M16, which the Steam client cannot install. |
| G2's name check as a shell script | A shell script ties G2 to one platform's shell. HEMTT, which the build needs anyway, runs a Rhai script from `.hemtt/scripts/` alike on every platform. |
| An extension for performance | Needs a Linux build and breaks PLAT-03; nothing measured needs it. |
