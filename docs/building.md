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
| `addons/main` | `agh_main` | The mod's `CfgPatches` and version, the shared macros, the settings `agh_ropeLengthShort`, `agh_ropeLengthLong`, `agh_speedUp` and `agh_speedDown`, the remote-execution whitelist, and the start line `AGH|start|<version>`. |
| `addons/common` | `agh_common` | The request checks, the server's answer to a request (`agh_fnc_clAnswer`), the refusal hints, and the stand-in edge finder for a placed hook. |
| `addons/items` | `agh_items` | The placed hooks `agh_placed_short` and `agh_placed_long`. |
| `addons/rope` | `agh_rope` | The anchor `agh_anchor`, the rope state, the server's place, get-on and retrieve handlers, the join entry, the drawing of the rope on every machine with a player, and the interaction-menu actions. |
| `addons/climb` | `agh_climb` | Holding and moving the player on a rope, let go, the keys, and the server's height and leave handlers. |

The version is in `addons/main/script_version.hpp`; HEMTT reads it from there. Each addon has its `$PBOPREFIX$`, `z\agh\addons\<addon>`, and includes the CBA headers vendored in `include/x/cba/` at v3.19.0, with their license file. Every source file carries the GPL-2.0-or-later notice, and `LICENSE` at the root holds the GPL-2.0 text.

A function of the contract (`spec/07-tech-stack.md`, section 6.5) is a `CfgFunctions` entry of tag `agh` with its file named out in lower case, `functions\fn_<name>.sqf`, so every file name is lower case (PLAT-02).
