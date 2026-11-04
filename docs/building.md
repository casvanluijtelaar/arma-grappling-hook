---
type: Documentation
title: Building the mod
description: "How the mod is built with HEMTT on the test machine, what the build holds, and where it lands."
---

# Building the mod

The mod is built with HEMTT (`spec/07-tech-stack.md`, sections 2 and 4) from the repository root, in a shell where `hemtt` is on the path (on the test machine it is the WinGet install of HEMTT 1.23.1):

```
hemtt check
hemtt build --no-bin
```

`hemtt check` lints the config and the SQF of every addon. `hemtt build --no-bin` packs the addons into `.hemttout/build/addons/agh_<addon>.pbo`, with `LICENSE` beside them; `.hemttout/build` is the mod folder to load with `-mod=`. The build does not binarize: the mod has no model or animation of its own yet, and binarizing needs Arma 3 Tools, which is not installed on the test machine (section 4 of the tech stack). Gate G1 runs both commands and fails on any warning (`harness/gates.ps1 -Gate G1`).

## What is built

| Addon | PBO | Holds |
|---|---|---|
| `addons/main` | `agh_main` | The mod's `CfgPatches` and version, the shared macros, the settings `agh_ropeLengthShort`, `agh_ropeLengthLong`, `agh_speedUp`, `agh_speedDown`, `agh_throwReachHorizontal`, `agh_throwReachVertical`, `agh_edgeTopNormal`, `agh_edgeTopDepth`, `agh_edgeDrop`, `agh_edgeCatchHeight` and `agh_edgeCatchDepth`, the remote-execution whitelist, and the start line `AGH|start|<version>`. |
| `addons/common` | `agh_common` | The request checks, the server's answer to a request (`agh_fnc_clAnswer`), the refusal hints, the edge finder of a landing and of a placement, and the catch and miss sounds `agh_snd_catch` and `agh_snd_miss` (`docs/thrown-hook.md`). |
| `addons/items` | `agh_items` | The thrown hooks `agh_hook_short` and `agh_hook_long` with their muzzles and ammunition `agh_ammo_hook`, and the placed hooks `agh_placed_short` and `agh_placed_long`. |
| `addons/rope` | `agh_rope` | The anchor `agh_anchor`, the rope state, the missed hook `agh_hook_holder`, the server's landing, place, get-on and retrieve handlers, the join entry, the drawing of the rope on every machine with a player, and the interaction-menu actions. |
| `addons/climb` | `agh_climb` | Holding and moving the player on a rope, let go, the keys, and the server's height and leave handlers. |
| `addons/throw` | `agh_throw` | Finding a thrown hook through CBA's fired handler, its throw speed, and the report of its first contact to the server. |

The version is in `addons/main/script_version.hpp`; HEMTT reads it from there. Each addon has its `$PBOPREFIX$`, `z\agh\addons\<addon>`, and includes the CBA headers vendored in `include/x/cba/` at v3.19.0, with their license file. Every source file carries the GPL-2.0-or-later notice, and `LICENSE` at the root holds the GPL-2.0 text.

A function of the contract (`spec/07-tech-stack.md`, section 6.5) is a `CfgFunctions` entry of tag `agh` with its file named out in lower case, `functions\fn_<name>.sqf`, so every file name is lower case (PLAT-02).
