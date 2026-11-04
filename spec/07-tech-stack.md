---
type: Specification
title: Tech stack
description: "The engineering principles of arma-grappling-hook, the stack with looked-up versions, the build and the gates, the source code folders, the contract the code and the acceptance suite are held to, how each choice serves each principle, and the alternatives rejected."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T22:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Tech stack

## 1. Engineering principles

**P1 Server authority.** The server decides every rule and writes all shared state: ropes, lines, holders, missed hooks, the rope count. A client asks, and acts on its own player only after the server's answer. A client's report (where a hook landed, where it was thrown from) is evidence the server checks, never a decision (MP-04, AUTH-01 to AUTH-09).

**P2 Locality.** Each thing lives where the engine puts it and is changed only there. Anchors, lines and ground holders are created by the server and stay local to it; the rope a machine draws is that machine's own, drawn from the state on the anchor. A player's unit is local to the player's machine, which alone moves it; the server never takes ownership of a unit and the mod never moves an object's locality. Code that acts on a local-argument command runs where the object is local. Server code is chosen by `isServer`, player code by `hasInterface`; never by `isDedicated`, and never with `-2` alone as "all players" (PLAT-01).

**P3 Join in progress and disconnect lose nothing.** A player who joins sees the mission as it is (PLAT-08): every rope with its anchor, length, bottom, item, source and holder; every missed hook; every grapple line and its holder; the server's settings; and every action that applies. A player who leaves or crashes (PLAT-09) leaves their ropes up and unchanged, frees any rope they held, takes their grapple line with them, and leaves their missed hooks on the ground. State therefore lives on server-owned objects, never on a client, and is delivered to a joining player with the object that carries it.

**P4 A bounded cost per rope.** A rope that nobody is on costs one anchor object and, on each machine with a player, the simple objects it is drawn with (one for every 0.3 m, 100 for the long 30 m rope), and nothing else: no per-frame script on any machine and no network traffic (PERF-01). A rope someone is on adds one per-frame handler on the climber's machine, which runs the climber's swing and its keep-out (CLB-14) at the cost SPK-08 allows, and a look for a top to step off onto at most twice a second (CLB-15); and on each machine with a player one that draws the rope through the climber's hands, posing it again at most 20 times a second; nothing goes over the network beyond the engine's own sync of the climber (PERF-02). The rope that swings (ROPE-09, ROPE-10, M14) keeps the same shape of cost: nothing per frame once it is still, and per frame while held only what SPK-07 measures and allows, its collision included. The rope limit (CFG-03) caps the total.

## 2. The stack

Versions were looked up on 2026-11-01.

| Part | Version | Released | Role |
|---|---|---|---|
| Arma 3 | 2.22 (Stable; build 2.22.154089 ran the edge-probe test on 2026-10-31) | current; last mini-update 2026-09-30 | The game. The mod's `requiredVersion` is 2.22, the version it is built and checked on (PLAT-06). |
| Arma 3 dedicated server | 2.22, shipped in the game folder; Steam app 233780 for Linux | as the game | Dedicated runs on the test machine; the Linux server (PLAT-02) runs in WSL2 on the same machine, installed with SteamCMD. |
| CBA_A3 | v3.19.0, Workshop 450814997 | 2026-08-11 | Required (CMP-04): settings, keybinds, extended event handlers, magazine wells, macros. Requires game 2.20. |
| ACE3 | v3.21.2, Workshop 463939057 | 2026-08-18 | Optional (CMP-01): interaction, unconscious state, advanced throwing. Requires game 2.22 and CBA 3.18.5. |
| Animated Grenade Throwing | no version number; Workshop 2935338016 | update of 2026-02-20 | Optional throw mod (CMP-02). |
| Enhanced Movement Rework | no version number; Workshop 2034363662 | update of 2024-02-01 | Movement mod the mod works alongside (CMP-06). |
| HEMTT | v1.23.1 | 2026-10-25 | Build, lint (`hemtt check`), pack, sign and release. |
| Languages | SQF; Arma config (`config.cpp`, `.hpp`); `stringtable.xml` | — | All mod code. No extension, so no native code (PLAT-03). |
| Windows PowerShell | 5.1, in Windows 11 | — | The test harness on the test machine. No Python on that machine. |
| Arma 3 Tools | the build Steam installs for game 2.22, Steam app 233800 | — | Binarizes the mod's models and animations, called by HEMTT. |
| Blender | 4.2.23 LTS | — | Makes the mod's animations and models, run headless by script. The newest LTS inside the range the add-on below was tested on (2.90 to 4.4). |
| Arma 3 Object Builder | v2.5.1, Blender add-on | 2025-04-23 | Imports and exports the game's model and animation formats from Blender. |
| Git | as installed on the test machine | — | Trunk-based on `main`, pushed to `origin`. |

**Animations and models.** The first version ships the mod's own animation states (climb up, climb down, slide, hold, hold with a weapon, walk the wall, push off, swing free of the face, climb over into a crouch, at the top or onto a top beside the rope) and its own models. Work starts on vanilla placeholder states so nothing waits on them. The agents install and drive the toolchain above by themselves: Blender runs headless from a script, the add-on exports, HEMTT binarizes. A step that needs a person, such as installing Arma 3 Tools through Steam or accepting its license, is handed to the coordinator as numbered steps to follow, and the work resumes when it is done. Models and animations are released under the GPL with the rest of the mod; the README notes that Bohemia's Tools license restricts commercial use of content binarized with its tools, a question only Bohemia can settle.

**Weights.** The game has no documented kilogram scale for `mass`. The mod uses ACE3's display convention, `ace_common_fnc_getWeight` at v3.21.2: one unit of `mass` is 0.1 lb, so `mass = kg × 22.046`, rounded to a whole number. The items' masses are: thrown and placed hook 35 (short) and 66 (long), 40mm grapple round 24 and 55, grapple gun 110. A vanilla hand grenade, `mass` 10, reads 0.45 kg on that scale.

## 3. Source code folders

The backend developer owns these. The test developer and the frontend developer do not open them; they run the harness through the commands in section 6.

| Folder | Holds |
|---|---|
| `addons/` | One folder per PBO, all names lower case, each with its `$PBOPREFIX$`. `main`: version, macros, `CfgPatches` of the mod, settings, remote-execution whitelist. `common`: the edge finder, the room check, hints, sounds, the request checks. `items`: the item classes, ammunition, models, icons. `rope`: the anchor and rope classes, the rope state and the server's rope handlers. `climb`: holding and moving the player, keys, stamina. `anims`: the animation states, with their Blender sources. `gun`: the grapple gun and its line. `throw`: finding thrown hooks (CBA fired handler, the Animated Grenade Throwing script). `eden`: the editor's "Hooked rope". `zeus`: Zeus placement and removal. `compat_ace`: everything that names ACE, with `skipWhenMissingDependencies = 1`. |
| `include/` | The CBA and ACE3 headers the mod includes, unchanged, at the versions of section 2, with their license files. No Arma 3 game file is committed. |
| `tests/` | The backend developer's unit, integration and end-to-end tests: one folder per test mission, written for the harness. |
| `harness/` | The PowerShell runner for test missions, grown from `research/tests/run-test.ps1`, the gate scripts, and the scripts that install and drive every setup and tool by themselves. It serves `research/tests/`, `tests/` and `acceptance/`. |
| `.hemtt/` | The HEMTT project: prefix, version source, launch profiles, signing. |

`acceptance/` is the test developer's; `docs/` and `spec/` are documents. The repository root holds `LICENSE` and `README.md`.

## 4. The build

- `hemtt check` lints config and SQF; a warning fails the build gate.
- `hemtt build` makes a development build; `hemtt release` makes a signed, versioned release with the key in `.hemtt/` (never committed). Until the mod has a model or an animation of its own, there is nothing to binarize, so the build runs as `hemtt build --no-bin`: binarizing needs Arma 3 Tools, which a person installs through Steam (section 2), and without it HEMTT warns. The build binarizes from the milestone that brings the first model or animation.
- The mod's prefix and tag is `agh`, short for "advanced grappling hooks". It is internal: no release name depends on it (GEN-04). The research tests in `research/tests/` keep their own `aght` prefix, so their log lines never mix with the mod's.
- The version is in `addons/main/script_version.hpp` and shows in `CfgPatches` and in one start line in the RPT.
- Every release (GEN-03) contains `LICENSE` (the GPL-2.0 text), a copyright and no-warranty notice, the README of DOC-02 with the source location (the Workshop item, a written offer, and the repository at the release tag), and the vendored headers' license files. Every source file of the mod carries a GPL-2.0-or-later notice.

## 5. The gates

A change lands on `main` when the gates of what it touched pass. A milestone is done when all pass.

| Gate | What it runs | Passes when |
|---|---|---|
| G1 Build | `hemtt check`, `hemtt build` (section 4) | No error, no warning. |
| G2 Names | `harness/check-names.ps1` | Every file and folder under `addons/` is lower case and every path the config and scripts name matches a file in case (PLAT-02). |
| G3 Unit | The touched area's test missions in singleplayer, through `-autotest`, with CBA, and with CBA and ACE | Every check passes; no script error in the RPT. |
| G4 Integration | The touched area's test missions on a local dedicated server with two game clients, one headless client and one client joining late, and on a player-hosted server with one more client, with CBA and with CBA and ACE | As G3, on every machine. |
| G5 Start | A dedicated server and a client with the mod and CBA but no ACE; the same with ACE | The server loads its mission, the client starts with no warning box, each logs no error from the mod (CMP-01, CMP-05). |
| G6 Acceptance | The acceptance suite for the milestone, run by the test developer | Every check passes; findings are closed. |
| G7 In game | The user's in-game checks of look and feel, in the harness's manual mode | The user signs them off in the milestone. |
| G8 Release | The acceptance suite on a Linux dedicated server in WSL2; the performance run of PERF-05 and PERF-06; the release contents of GEN-03 | Each passes. |

Every gate stops every process it started, pass or fail, and waits by polling with a ceiling, never by a fixed sleep.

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
| Anchor, public | `agh_source` | string | `thrown`, `40mm`, `placed`, `editor`, `zeus`. |
| Anchor, public | `agh_facing` | number | Direction out over the drop, in degrees. |
| Anchor, local to each machine with a player | `agh_ropeDrawn` | array of positions | The points, ASL, this machine draws the rope through, from the top along the rope to its free end. |
| Mission, public | `agh_ropeCount` | number | Ropes up, as the server counts them. |
| Unit, public | `agh_onRope` | object | The anchor or line anchor the unit holds, or `objNull`. |
| Unit, local to its machine | `agh_climbState` | string | `OFF`, `HOLDING`, `CLIMBING_UP`, `CLIMBING_DOWN`, `SLIDING`, `MOVING_SIDEWAYS`, `PUSHING_OFF`, `AT_TOP`, `AT_END`, `CLIMBING_OVER` (`02-domain-model.md`, section 4). |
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

One query a check may call on any machine, the server included: `[anchor, hands] call agh_fnc_ropePose` returns the points, ASL, that the rope's state poses, through `hands` (an ASL point, or `[]` for none). With `[anchor] call agh_fnc_ropeHands` on the server as `hands`, it is the server's rope, against which MP-01 measures every machine's `agh_ropeDrawn`.

Server functions, the only ones a client may remote-execute, each whitelisted for the server alone (AUTH-07). A malicious-intent check calls them directly with forged arguments:

| Function | Arguments |
|---|---|
| `agh_fnc_srvGetOn` | `[unit, anchor]` |
| `agh_fnc_srvLanding` | `[unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival]`; `arrival`, the hook's velocity at contact, may be left out |
| `agh_fnc_srvGunMiss` | `[unit]` |
| `agh_fnc_srvHeight` | `[unit, heightOnRope]` |
| `agh_fnc_srvLeave` | `[unit, "letGo" \| "ground" \| "down"]` |
| `agh_fnc_srvClimbOver` | `[unit]` |
| `agh_fnc_srvRetrieve` | `[unit, anchor]` |
| `agh_fnc_srvPlace` | `[unit, itemClass]` |
| `agh_fnc_srvZeusPlace` | `[unit, positionASL, direction]` |
| `agh_fnc_srvZeusRemove` | `[unit, anchor]` |

Server-to-client functions are whitelisted for clients alone: `agh_fnc_clAnswer`, `agh_fnc_clRelease`, `agh_fnc_clGunLoad`, and `agh_fnc_clRopeAppeared`, which is the one join-in-progress entry per rope, tied to its anchor.

### 6.6 Events

CBA local events the mod raises, which a check or another mod may listen to:

| Event | Raised on | Arguments |
|---|---|---|
| `agh_ropeUp` | every machine with a player, when a rope appears there (joining included) | `[anchor]` |
| `agh_ropeDown` | every machine with a player | `[anchor, reason]`, reason `retrieved`, `zeus`, `broken` |
| `agh_holderChanged` | every machine with a player | `[anchor, unit]` (`objNull` when freed) |
| `agh_decided` | the server | `[unit, itemClass, "catch" \| "miss", reason]`, reason `""` on a catch |
| `agh_soundPlayed` | the server | `[soundClass, positionASL]`, once for each catch or miss sound it plays, at the point it plays it (FB-02) |
| `agh_refused` | the acting player's machine | `[unit, reason]` |

Reasons are `taken`, `noEdge`, `noRoom`, `noStamina`, `limit`, `switchedOff`, `outOfReach`; each maps to one hint of FB-03.

### 6.7 How checks drive the game

From `research/14-test-automation.md`:

- **The harness.** It installs and runs every setup the spec names by itself, with no person: singleplayer, a player-hosted server, a Windows dedicated server, and a Linux dedicated server in WSL2, each with any of the mod sets below. `harness/run.ps1 -Mission <folder>[,<folder>...] -Setup sp|hosted|dedicated|linux [-Clients n] [-LateClients n] [-HeadlessClients n] -Mods cba[,ace][,agt][,emr] [-CeilingSec n] [-StallSec n] [-NoAutoInit] [-Manual]` builds the mod with HEMTT, builds the missions, starts the processes, collects the results and stops every process it started; `harness/run.ps1 -Stop` stops a manual run. Several missions run one after another in one game start, because a start costs far more than most checks: in singleplayer as one `-autotest` list, on a server as its mission cycle, with every client joining each mission in progress. Each mission has its own ceiling and its own result.
- **Stalls.** A run ends early, as a failure that names the stall, once no machine has logged a line for `-StallSec` seconds (`docs/harness.md` gives the default and why), instead of waiting out the ceiling.
- **Singleplayer** runs through the game's `-autotest`: the mission ends with `END1` on pass and `LOSER` on fail, and the game's exit code is 0 or 1.
- **Multiplayer** runs a local dedicated server with `loopback`, `kickDuplicate = 0`, BattlEye off, `verifySignatures = 0`, `persistent = 1`, a per-run `serverCommandPassword`, `skipLobby = 1` in the mission, game clients with `-connect`, and headless clients. With `-autoInit` every client joins in progress; `-NoAutoInit` lets clients be present from the start. At the last mission's `AGH_TEST|DONE` the harness stops every client and then the server.
- **Player-hosted** runs start a game client with `-host` that loads the mission and starts it with no person in the lobby; the other clients join it as on a dedicated server.
- **Linux** runs start the Linux dedicated server in WSL2 with the same `server.cfg`, and Windows game clients join it.
- **Missions create everything they need by script**: units, buildings, ropes, items. No Eden step.
- **Actions are called, not pressed.** A check calls the functions of 6.5, or engine commands for throwing and firing, on the machine where the unit is local, and asserts on 6.4 and 6.6. Key presses, looks and feel are in-game checks for the user, in the harness's manual mode.
- **Result lines.** A check writes `AGH_CHECK|<check id>|PASS|<detail>` or `AGH_CHECK|<check id>|FAIL|<detail>` with `diag_log`, and each mission ends with `AGH_TEST|DONE`. On a dedicated server, `AGH_TEST|START|<name>` starts or restarts the client named `<name>`, and `AGH_TEST|KILL|<name>` ends its process, which the server sees as a crash.
- **The result.** For each mission, the harness gathers every `AGH_` line and every script error that each machine's RPT logged during that mission into one `result.txt`, with the game version and the version of every mod loaded. A script error on any machine fails the mission.
- **Waiting.** A check polls for the state or event it expects, with a ceiling, and never sleeps a fixed time.
- **The mod's own log.** The mod writes to the RPT only its start line (`AGH|start|<version>`), errors, and one line per refused malformed request (`AGH|refused|<function>|<sender>`).

## 7. How each choice serves each principle

✔ serves it, · neutral, ✖ costs it (with the reason in the last column).

| Choice | P1 Authority | P2 Locality | P3 JIP and disconnect | P4 Cost per rope | Note |
|---|---|---|---|---|---|
| C1 The server creates every anchor, line and ground holder, and with the anchor the rope's state as public variables on it | ✔ | ✔ | ✔ | ✔ | State arrives with the object and goes with it. |
| C2 Requests go to the server by `remoteExecCall` to named functions; the claim is one unscheduled step; the sender is checked against the unit's owner | ✔ | ✔ | · | · | Two grabs in one frame give one holder (test `mp-claim-race`). |
| C3 The climber's own machine runs the climber's swing each frame, a point at the hands under gravity and damping on a rope that goes slack but never longer, kept out of surfaces by rays on the geometry LOD (CLB-14), and moves them to it with `setVelocityTransformation`, with the swing's velocity, within the server-granted range | ✔ | ✔ | · | ✔ | The unit is local there and only that machine moves it (P2); the server grants the range and checks nothing per frame (P1, AUTH-06). The velocity lets every other machine draw the swing smoothly (MP-06; SPK-02, SPK-08), and each machine poses the rope through the hands it sees, so the drawn rope follows the swing everywhere (C4, MP-01). A point mass costs a few vector sums a frame; the keep-out's rays are the cost to watch, measured in SPK-08 (P4, PERF-02). Per-frame cost only on the climber's machine. |
| C4 Every machine with a player draws each rope itself, as local simple objects of the game's rope segment model, posed from the rope's state: straight down from the lip to the bottom, the spare length a fixed coil there, and through the holder's hands as that machine sees them; each object made a feature with `setFeatureType 1`, which the engine draws to the object view distance | · | ✔ | ✔ | ✔ | Drawn alike on every machine, a late joiner included, and never at the map origin (MP-01; SPK-01 and its follow-up, `docs/milestones/m00.md`). Seen by everyone, as far as the wall it hangs on (ROPE-05): a plain object of a segment's size, 0.3 m across, the engine stops drawing at about 20 m (M00's G7). The engine took all 2,000 objects of 20 long ropes as features in test `m00-placed-rope`; the BI wiki names a limit on features of the map's objects and of vehicles, which local simple objects did not meet. No per-frame script while nobody is on it; while held, posed again at most 20 times a second. It does not sway, and runs straight through what sticks out below the lip, until the rope that swings of M14 (ROPE-09, ROPE-10; SPK-07, `plan/milestones/m14.md`). |
| C5 One join-in-progress entry per rope, tied to its anchor; functions compiled at pre-init | · | · | ✔ | ✔ | A joining player gets each rope once, nothing for removed ropes (test `mp-jip-state`). |
| C6 Every interaction-menu action is on the player's own unit, added by the player's machine and again on every unit change: get on and retrieve are offered while a rope the machine has from its join entry is in reach, place hook while the unit carries a placed hook, the actions of a player on a rope or line while the unit is on it (CTL-02); keys are CBA keybinds; nothing in the commanding menu | · | ✔ | ✔ | ✖ | Survives respawn (test `mp-action-presence`). An action on another object shows only while the crosshair is on it (the same test), and the anchor is invisible (ROPE-08), so the rope's actions cannot sit on the anchor, nor on the drawn rope, whose local simple objects take no actions (C4). Cost: the menu's condition looks for a rope in reach at most five times a second on a machine with a player, one distance per rope up. A mission's `removeAllActions` (US-052) needs the actions added again, which M03 builds. |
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
| C17 One PowerShell harness for engine tests, backend tests and acceptance | · | · | ✔ | · | JIP and crash are scripted (`START`, `KILL`), so P3 is checkable. |

## 8. Alternatives rejected

| Alternative | Rejected because |
|---|---|
| The throwing client creates the rope | The rope would depend on that client: it could be forged, and its fate when the client leaves is the engine's (P1, P2, MP-03). |
| Requests as CBA events | A CBA event does not carry its sender, so the server cannot check who asked (AUTH-02). |
| A scheduled claim handler (`remoteExec`, `spawn`) | The scheduler can pause between reading and writing the holder, letting two players on (AUTH-04). |
| Moving the climber with `setPosASL` each frame | A watcher saw it "jittery and glitchy" (test `player-hold-methods`; MP-06). |
| `attachTo` a moved helper as the main hold | As smooth, but a unit that goes down stays attached and looks broken, and wakes stuck; kept only as the fallback if C3 fails. |
| Walking the wall and pushing off as set movements: a fixed sideways speed that leaves the player where they stop, within 30° of straight below the lip, and a push off out 1.5 m and back in 2 s | The user's decision of 2026-11-04 (`human:casvanluijtelaar`): a climber hangs as a weight on a rope fixed at the top, which gravity keeps pulling back under it (CLB-14). A set movement does not drift back, cannot swing a player to a balcony or into a window, and its fixed reach would be one more rule to grant and check (AUTH-06). |
| Advanced Grappling's climber code, which is Advanced Urban Rappelling's `AUR_Rappel` | The user's decision of 2026-11-04: it is read for ideas and never reused (`research/01-advanced-grappling.md`, section 8). It runs in a scheduled loop and places the player with `setPosWorld` and no velocity, which gives a watcher nothing to predict with (MP-06), and its keep-out ball, 1.7 m across round one point, lets no window through. The keep-out of CLB-14 covers the body from the feet to the hands with a few rays along the step, not a ball of rays all round. |
| An action added once to the player | Lost on respawn (test `mp-action-presence`; CTL-03). |
| ACE actions added to single objects from one machine | They exist only on that machine; a joining player lacks them (CTL-03). |
| One public variable holding every rope | Resent whole on every change, to every machine (P4). |
| An engine rope (`ropeCreate`), made by the server or by each machine | Each machine simulates it apart. In SPK-01 and its follow-up no client drew the server's shape (2.2 m to 3.8 m off), a late joiner drew the rope of an attached anchor at the map origin, `ropeUnwind` put points at the origin, and a rope a client makes from its own local helpers still reaches every machine (MP-01). |
| A scripted chain that swings (Verlet), drawn by every machine | Drawn alike within 0.83 m in SPK-01's follow-up, a margin of 17 cm, at 2.0 ms a frame for each held rope on every machine with a player (P4, PERF-05). Its cheaper forms, with collision, are tried in SPK-07 before M14 (`plan/implementation-plan.md`, section 4). |
| A rope with a free bottom end | Each machine simulates the free end itself; in test `rope-mp-sync` it lay up to about 26 m apart between machines (MP-01). |
| A grapple gun with no magazine that fires by script | No sound, animation, recoil or AI hearing, and other clients barely saw its hook (test `grapple-gun-no-ammo`). |
| A thrown hook with a grenade's fuse and bounce | Raises no single first-contact event and explodes on its fuse (test `hook-projectile`). |
| Leaving a missed hook as a projectile | ACE's grenade pick-up takes it and it disappears by its fuse (test `throw-mod-hook`; THR-03). |
| ACE as a hard dependency, or an ACE addon without `skipWhenMissingDependencies` | Stops a server without ACE at a warning (test `ace-optional-addon-start`; CMP-01). |
| Scripted sounds to alert AI | Scripted sounds do not reach AI (test `ai-hearing`). |
| A Python harness, or SteamCMD on the test machine | The machine has no Python; SteamCMD needs a logged-in account against Steam Guard, while the Steam client is already logged in. |
| An extension for performance | Needs a Linux build and breaks PLAT-03; nothing measured needs it. |
