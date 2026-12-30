---
type: Documentation
title: Building the mod
description: "How the mod is built with HEMTT, what the build holds, and where it lands."
---

# Building the mod

The mod is built with HEMTT (`spec/07-tech-stack.md`, sections 2 and 4) from the repository root, in a shell where `hemtt`, HEMTT's launcher, is on the path:

```
hemtt check
hemtt build
```

`hemtt check` lints the config and the SQF of every addon. `hemtt build` binarizes the models (`.p3d`) and animations (`.rtm`) with Arma 3 Tools, which HEMTT finds by its registry key, and packs the addons into `.hemttout/build/addons/agh_<addon>.pbo`, with `LICENSE` beside them; `.hemttout/build` is the mod folder to load with `-mod=`. The Blender sources, `*.blend`, stay out of the PBOs (`.hemtt/project.toml`, `exclude`). The models, pictures and animations are made in Blender by the scripts of `tools/` and committed; the build does not run them (`docs/assets.md`, `docs/animations.md`). Gate G1 runs both commands and fails on any warning, a `WARN` line of HEMTT's own log included; on a machine without Arma 3 Tools the build warns that it cannot binarize, and fails G1.

## Installing Arma 3 Tools and Blender

A person installs these, since Steam's licence and Blender's add-on are accepted and enabled by hand (`spec/07-tech-stack.md`, section 2):

1. Arma 3 Tools from Steam's Tools library, app 233800; start it once and accept its licence, which writes the registry key `HKCU\Software\Bohemia Interactive\Arma 3 Tools` HEMTT and the scripts read.
2. Blender 4.2 LTS from blender.org, into `C:\Program Files\Blender Foundation\Blender 4.2`.
3. The Arma 3 Object Builder add-on v2.5.1 from its GitHub release, installed in Blender's preferences as an extension and enabled, so it is `bl_ext.user_default.Arma3ObjectBuilder`.

## Installing HEMTT

HEMTT runs at its latest release, through its launcher, which updates itself (`spec/07-tech-stack.md`, section 2). On Windows:

1. `winget install BrettMayson.HEMTT` installs the launcher (`hemtt/launcher`) and puts its `hemtt` on the user's path.
2. In a new shell, `hemtt --version` fetches the latest HEMTT release, if the launcher does not have it yet, and prints its version, `hemtt 1.25.0` on 2026-12-26. A command run after a new HEMTT release prints `Updating HEMTT <old> to <new>` once and runs the new one.

No version is pinned, so a build is traced by its record: each release's milestone report records the version `hemtt --version` printed for its G1 and its `hemtt release`.

## The game's wiki

`hemtt check` and `hemtt build` load the game's wiki, the command list and the current stable game version they lint against, as a git clone in `%LOCALAPPDATA%\acemod\arma3-wiki\data`. When HEMTT cannot open or clone it, it logs `WARN Failed to load Arma 3 wiki from git, falling back to bundled version` and lints against the copy built into the HEMTT release, which fails G1. `hemtt check -vv` names the reason on the `TRACE` line before it. A folder there that is not a clone HEMTT can open, such as one owned by another account, which git refuses as unsafe, makes the clone fail with "exists and is not an empty directory". The folder is outside the checkout and belongs to the machine, so it is the user who repairs it: remove `%LOCALAPPDATA%\acemod\arma3-wiki`, and the next `hemtt check` clones it again, after which `data\version.txt` there names the current stable game version and neither command logs the warning. On 2026-12-08 that repair made G1 pass on the project's machine, with `version.txt` reading 2.22 (`docs/milestones/m00.md`, the G1 criterion).

## What is built

| Addon | PBO | Holds |
|---|---|---|
| `addons/main` | `agh_main` | The mod's `CfgPatches` and version, the shared macros, the settings `agh_ropeLengthShort`, `agh_ropeLengthLong`, `agh_ropeLengthRound`, `agh_speedUp`, `agh_speedDown`, `agh_throwSpeed`, `agh_loadSlowdown`, `agh_gunSpeed`, `agh_40mmSpeed`, `agh_edgeTopNormal`, `agh_edgeTopDepth`, `agh_edgeDrop`, `agh_edgeCatchHeight` and `agh_edgeCatchDepth`, the remote-execution whitelist, and the start line `AGH|start|<version>`. |
| `addons/common` | `agh_common` | The request checks, the server's answer to a request (`agh_fnc_clAnswer`), the refusal hints, what an item says of its rope (`agh_fnc_hookItem`), the edge finder of a placement and of a step off the rope, and the sound of a landing, `agh_snd_cling` (`docs/thrown-hook.md`). |
| `addons/items` | `agh_items` | The grappling hooks `agh_hook_short` and `agh_hook_long`, thrown and placed, with their muzzles and ammunition `agh_ammo_hook`, the gun's round `agh_gunhook_long`, the 40mm round `agh_40mm` with its magazine wells and ammunition `agh_ammo_40mm`, and the hidden classes of release 0.1.0, with the hook's and the round's models and the items' pictures in `data/` (`docs/assets.md`). |
| `addons/gun` | `agh_gun` | The grapple gun `agh_gun`, whose magazine is its round, its shot's sound, and its model and picture in `data/` (`docs/grapple-gun.md`). |
| `addons/rope` | `agh_rope` | The anchor `agh_anchor`, the rope state, the missed hook `agh_hook_holder`, the falling hook `agh_hook_falling`, the server's landing, place, get-on and retrieve handlers, the join entry, the drawing of the rope on every machine with a player, and the interaction-menu actions. |
| `addons/climb` | `agh_climb` | Holding and moving the player on a rope, the stop at a surface and the step off onto ground (CLB-14, CLB-16), the motor, let go, the keys, the weapon keys on the rope, and the server's height and leave handlers. |
| `addons/anims` | `agh_anims` | The mod's own animation states on a rope, `agh_rope_*`, their actions classes and their animations, `data/*.rtm`, binarized (`docs/animations.md`). |
| `addons/throw` | `agh_throw` | Finding a thrown hook through CBA's fired handler, its throw speed, the report of its first contact to the server, its loose rope, and the server's hiding of a missed hook taken with the game's Take (`agh_fnc_srvTaken`). |

The version is in `addons/main/script_version.hpp`; HEMTT reads it from there. Each addon has its `$PBOPREFIX$`, `z\agh\addons\<addon>`, and includes the CBA headers vendored in `include/x/cba/` at v3.20.0, with their license file. Every source file carries the GPL-2.0-or-later notice, and `LICENSE` at the root holds the GPL-2.0 text.

A function of the contract (`spec/07-tech-stack.md`, section 6.5) is a `CfgFunctions` entry of tag `agh` with its file named out in lower case, `functions\fn_<name>.sqf`, so every file name is lower case (PLAT-02).

## The name check

Gate G2 is HEMTT's script `.hemtt/scripts/check_names.rhai`, run from the repository root:

```
hemtt script check_names
```

It walks `addons/` on the real file system and holds PLAT-02: every file and folder name there is lower case, and every path the files name matches a file in case. The paths are each `#include`, each `\z\agh\addons\...` path written in a `.sqf`, `.cpp`, `.hpp`, `.inc` or `.ext` file, and each `AGH_CFGFUNC(name,file)` entry, whose file is `functions\fn_<file>.sqf` of its addon. A path into `\x\cba\` is looked up in `include/x/cba`; a path into the game's own files (`\A3\...`) is not, since they are not in the repository. `$PBOPREFIX$` is HEMTT's prefix file. It compares names as text, from each folder's listing, so the result is the same on a file system that ignores case as on one that does not. It ends with HEMTT's `fatal` on the first name that fails, naming the file and the path, and exits 1; when every name holds it prints how many paths it checked and exits 0.

It then walks `tests/backend/` and holds the in-game checks apart (`spec/07-tech-stack.md`, section 6.7, "The filter"): a check that calls `skd_fnc_handOver` outside a comment must lie in `tests/backend/g7/`, every check there must carry the tags `G7` and `G7-mNN` and no other, and no other check may carry a `G7` tag. So `--tag backend`, an area tag, a milestone tag such as `backend-m17` or an ID never selects a check that hands over and waits for the user. On 2026-12-19 it passed with the 15 in-game checks, and failed as it should on a `backend-m17` tag planted on one of them and then removed.

On 2026-12-08 it passed on the tree with 147 paths, and failed as it should on three names planted for the test and then removed: a file `addons\main\Planted.txt`, an `#include "\z\agh\addons\main\Script_Mod.hpp"`, and an `AGH_CFGFUNC(letGo,LetGo)`.

## The release

`hemtt release`, from the repository root, builds as `hemtt build` does, signs every PBO with a key pair it makes for the release, authority `agh_<version>` (`agh_0.1.0` for 0.1.0), keeps only its public key, and writes the release folder `.hemttout/release` and its zip in `releases/` (which git ignores; `spec/07-tech-stack.md`, section 4). The release folder holds `addons/` with each `agh_<addon>.pbo` and its `.bisign`, `keys/agh_<version>.bikey`, and the files `.hemtt/project.toml` names in `[files] include`: `LICENSE`, `README.md`, and `include/x/cba/LICENSE.md`, the license of the CBA_A3 headers the mod includes (GEN-03).

`README.md` at the repository root is the front page of the repository on GitHub and the release's README. It opens with the banner, what the mod is, a quickstart and the gallery; then come the player documentation (DOC-02: the hooks, the grapple gun, its motor and getting a hook back, the keys and their defaults, every action, what the license allows), the server admin documentation (DOC-01: installing the key, every setting with its default and range, forcing them, the whitelist entries a mission lists, the BattlEye exception, what moving a climber does, ACE's fatigue and the throws not yet supported), and the copyright and no-warranty notice, the license, the source at the release's tag, the written offer and the credits to CBA_A3 and ACE3. The mod's folder holds no picture and none of the other documents, so the README names each picture and each document but `LICENSE` by its full address on `main`: a picture or a document it names keeps its path, or the README of every release that names it breaks. `CONTRIBUTING.md` beside it is for a person outside the project, is in no release, and its links are relative.

G8 holds the release's contents with HEMTT's script `.hemtt/scripts/check_release.rhai`, after `hemtt release`:

```
hemtt script check_release
```

It reads `.hemttout/release` and ends with `fatal`, naming what is missing, unless it holds the GPL-2.0 text; a README with the copyright and no-warranty notice, the license's name and what it allows, the credits, the repository, the source at the tag, the written offer, the player's and the admin's sections, the whitelist entries and the BattlEye exception; CBA_A3's license; one `.bikey`; and every addon of `addons/` packed and signed by that key. On 2026-12-26 it passed on the release of the branch `backend/m06-release`, with one key and 8 signed addons.

`python tools/release/gated.py keep` then keeps the build the gates run on, and `compare` holds the build `hemtt publish` makes to it (`docs/releasing.md`).
