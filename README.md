# Advanced Grappling

Grappling hooks for Arma 3 multiplayer: throw a hook onto a roof, a wall or a ledge, or fire one from the grapple gun, and climb its rope; place a hook at an edge you stand on; swing, walk the wall, push off, climb over at the top or step off onto a balcony. Every rope is shared: the server decides every catch and who is on which rope, and a player who joins later sees every rope as it is.

Requires **CBA_A3**. **ACE3** is optional. Runs in singleplayer and on Windows dedicated servers. It has not been checked on player-hosted servers or on Linux dedicated servers.

Copyright (C) 2026 the arma-grappling-hook authors.

This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version. This program is distributed in the hope that it will be useful, but **WITHOUT ANY WARRANTY**; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License, in the file `LICENSE` beside this README, for more details.

## Contents

- [For players](#for-players)
- [For server admins](#for-server-admins)
- [License, source and credits](#license-source-and-credits)

## For players

### The hooks

| Item | What it is | How you use it |
|---|---|---|
| Grappling hook (15 m), Grappling hook (30 m) | A hook you throw, with a 15 m or 30 m rope | A throwable: choose it with the game's throwable selection (by default the key that cycles your grenades) and throw it with the game's throw key, as a grenade. |
| Grappling hook to place (15 m), Grappling hook to place (30 m) | A hook you set at an edge you stand on | Stand on a roof or a ledge at its edge, facing out over the drop, and choose "Place hook (15 m)" or "Place hook (30 m)" in the scroll menu. |
| Grapple gun | A handgun that fires a hook with its rope | Load it with a grapple gun hook and fire it at the edge you want, as any handgun. |
| Grapple gun hook (15 m), Grapple gun hook (30 m) | The grapple gun's ammunition, one hook with its rope | Drag it onto the gun in the inventory, or press your reload key with the gun in hand. |

A thrown or fired hook flies with its rope trailing behind it. If it lands on an edge it can hold on, its rope hangs down the face and you hear it catch; if not, it falls and lies on the ground with its rope, and you hear it miss. A hook only holds within its rope's length of where it left your hand or the gun. Pick a missed hook up with the game's own "Take" from where it lies, as any item on the ground.

### On the rope

Walk up to the rope, within about 2 m of it at its foot or anywhere along it, or within 1.5 m of the hook at the top, and choose **Get on rope** in the scroll menu. A hint shows your keys for 5 seconds.

Every key is a CBA keybind under **Grappling hooks** in Esc, Options, Controls, Configure Addons, and every action is in the scroll menu while it applies. A key acts only while you are on a rope; otherwise it does what the game does.

| Action | Key, by default | Scroll menu | What it does |
|---|---|---|---|
| Climb up | your move-forward key (W), held | "Climb up the rope" | Climbs up, slower the more you carry. |
| Climb down | your move-back key (S), held | "Climb down the rope" | Climbs down, slower the more you carry. |
| Slide down | Shift with your move-back key, held | "Slide down the rope" | Slides down fast, whatever you carry. |
| Move left, move right along the wall | your strafe keys (A, D), held | "Move left along the wall", "Move right along the wall" | Walks the wall that way; let go of the key and gravity swings you back under the rope. |
| Push off the wall | your jump key, the game's "Step over" (V) | "Push off the wall" | Pushes you out from the wall; with a strafe key held, out and to that side. |
| Climb over | Ctrl+C | "Climb over" | At the top, climbs over the lip; lower down, steps off onto a balcony, ledge, sill or roof within reach of your feet. |
| Let go | Ctrl+X | "Let go of the rope" | Drops you at once. |

Climbing up, climbing down, walking the wall and pushing off use your stamina; holding on, sliding and the grapple gun's motor do not. Out of stamina, you can still hold on, climb down, slide and let go. Your feet reaching the ground, or solid ground under your feet anywhere on the rope, take you off the rope standing. If you let go, or are knocked out or killed on the rope, you fall; if the rope ends above the ground you stop at its end and hold on. On the rope you turn and look with your mouse, use your weapons, sights and reload, and switch to your primary weapon or your sidearm with their own keys, as on foot.

### The grapple gun

The gun fires its hook where your crosshair is, a long way: at 45° a hook flies about 100 m, but it only holds within its rope's length, 15 m or 30 m. Its rope ties nobody: walk to it and get on as on any rope. With the gun in your hands on any rope, climbing up and down is done by its motor, at a steady speed, whatever you carry and with no stamina. Draw your main weapon and you climb by hand again. Once fired, the gun is empty until you load another hook.

### Getting your hook back

Stand where you could get on the rope, at its foot, beside it or at its hook at the top, and choose **Retrieve rope** in the scroll menu: the rope comes down and you get the hook it was made with back, the thrown, placed or grapple gun hook alike. If you carry too much, the hook lies at your feet. Anyone can retrieve any rope nobody is on. A missed hook you take back with the game's "Take" from where it lies.

### What the license lets you do

You may use, copy, modify, repack and redistribute this mod, in your unit's modpack too, under the GNU General Public License version 2 or later: pass it on with the license, the notices above and the source, or the offer of it below.

## For server admins

### Installing

1. Load CBA_A3 and this mod on the server and on every client. ACE3 is optional.
2. Copy the key of this release, `keys/agh_<version>.bikey` in the mod's folder as Steam installed it, into the server's `keys` folder. Each release has its own key, so install the new key with each update and remove the old one.
3. If the server's missions whitelist remote execution, or BattlEye filters it, add the entries below.

### Settings

Every setting is a CBA setting under **Grappling hooks** in Esc, Options, Addon Options, global: the server's value holds for every player. To force them, set them in the server's tab of Addon Options, or in the mission's or the server's `cba_settings.sqf` with `force force`, as for any CBA setting.

| Setting | Variable | Default | Range |
|---|---|---|---|
| Rope length, short version (m) | `agh_ropeLengthShort` | 15 | 2 to 100 |
| Rope length, long version (m) | `agh_ropeLengthLong` | 30 | 2 to 100 |
| Hand climb-up speed (m/s) | `agh_speedUp` | 0.6 | 0.05 to 2 |
| Hand climb-down speed (m/s) | `agh_speedDown` | 0.5 | 0.05 to 2 |
| Slide speed (m/s) | `agh_speedSlide` | 3 | 0.5 to 6 |
| Sideways speed along the face (m/s) | `agh_speedSide` | 1.2 | 0.05 to 2 |
| Load factor floor | `agh_loadFloor` | 0.3 | 0 to 1 |
| Load slowdown multiplier | `agh_loadSlowdown` | 0.5 | 0 to 2 |
| Room to climb over: height (m) | `agh_roomHeight` | 1.25 | 0.5 to 2 |
| Room to climb over: depth (m) | `agh_roomDepth` | 1.3 | 0.3 to 2 |
| Room to climb over: width (m) | `agh_roomWidth` | 0.6 | 0.3 to 1.5 |
| Thrown hook launch speed (m/s) | `agh_throwSpeed` | 14 | 5 to 30 |
| Grapple gun: launch speed (m/s) | `agh_gunSpeed` | 31.3 | 10 to 100 |
| Grapple gun: motor speed (m/s) | `agh_speedMotor` | 1.0 | 0.2 to 5 |
| Edge: top normal (z) | `agh_edgeTopNormal` | 0.8 | 0.5 to 1 |
| Edge: top depth (m) | `agh_edgeTopDepth` | 0.15 | 0.05 to 1 |
| Edge: drop below the lip (m) | `agh_edgeDrop` | 1.5 | 0.5 to 5 |
| Edge: catch height (m) | `agh_edgeCatchHeight` | 1.0 | 0.3 to 2 |
| Edge: catch depth (m) | `agh_edgeCatchDepth` | 3.0 | 0.5 to 10 |

Climbing speeds by hand and walking the wall are multiplied by 1 − load slowdown × load, where load is the share of the most a soldier can carry, never below the load factor floor. The edge settings decide what a hook holds on; leave them at their defaults unless hooks catch where they should not, or miss where they should hold.

With ACE3's advanced fatigue on, ACE's fatigue does not apply to climbing: ACE counts a player on a rope as at rest, and the mod blocks no climb for stamina. With it off, the game's own stamina applies as above.

### Moving a player who is on a rope

A mission, Zeus or an admin tool that puts a climber into a vehicle, or moves them more than 5 m at once, takes them off the rope, and they stay where they were put. A move of 5 m or less leaves them on the rope, which holds them where they hung. Every way off a rope leaves it free for the next player.

### Remote execution: the whitelist

A player's game sends the server only these functions of the mod, each with one array of arguments, and the server sends players only those below them. A server whose missions keep the game's default remote execution, or no `CfgRemoteExec` of their own, needs nothing: the mod whitelists its own functions in its config. A mission that sets its own `CfgRemoteExec` replaces the mod's, so it must list them in its `description.ext`:

```cpp
class CfgRemoteExec {
    class Functions {
        mode = 1;
        // ... the mission's own entries ...
        // Advanced Grappling: what players send the server.
        class agh_fnc_srvGetOn     { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvHeight    { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvLeave     { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvClimbOver { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvRetrieve  { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvPlace     { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvLanding   { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvAnim      { allowedTargets = 2; jip = 0; };
        class agh_fnc_srvTaken     { allowedTargets = 2; jip = 0; };
        // Advanced Grappling: what the server sends players.
        class agh_fnc_clAnswer       { allowedTargets = 1; jip = 0; };
        class agh_fnc_clRelease      { allowedTargets = 1; jip = 0; };
        class agh_fnc_clRopeAppeared { allowedTargets = 1; jip = 1; };
        class agh_fnc_clAnim         { allowedTargets = 1; jip = 1; };
    };
};
```

The mod's players send no command of the game itself, so a whitelist of `Commands` needs no entry for the mod. If one of these calls is blocked anyway, nobody is dropped from a rope: a climber stays on and keeps climbing, and only what the blocked call asks for does not happen. A climber who lets go is off the rope even where `agh_fnc_srvLeave` is blocked, but the server then still counts them as on it, and nobody else can use that rope until that climber next chooses "Get on rope" at any rope, falls unconscious, dies, gets into a vehicle or leaves the game: list every entry.

### Remote execution: BattlEye

With BattlEye on, `remoteexec.txt` in the server's BattlEye folder filters every call a player sends. Add an exception for the mod's server functions to each restricting line of that file, the line that kicks for any call among them:

```
!="agh_fnc_srv(GetOn|Height|Leave|ClimbOver|Retrieve|Place|Landing|Anim|Taken) \[.*\]"
```

For example, a file whose one line is `5 ""` (kick for every call) becomes:

```
5 "" !="agh_fnc_srv(GetOn|Height|Leave|ClimbOver|Retrieve|Place|Landing|Anim|Taken) \[.*\]"
```

BattlEye matches a call as its function's name, a space and its arguments, and `!=` takes the exception as a regular expression the whole call must match, so it lets these nine functions through with any arguments and nothing else. The server checks every one of them itself: it acts only on a request for the sender's own unit, with the right arguments, and drops and logs any other, `AGH|refused|<function>|<sender>` in its RPT.

### Other mods

This release does not yet support ACE3's advanced throw and interaction menu, nor Animated Grenade Throwing's throw: throw the hooks with the game's own throw, and use the scroll menu or the keys above. It does not need Advanced Urban Rappelling, which the older Advanced Grappling required.

## License, source and credits

The mod is licensed under the GNU General Public License version 2, or at your option any later version, in the file `LICENSE`. Its own source files say so at their top.

**The complete source** of each release is in the repository at <https://github.com/casvanluijtelaar/arma-grappling-hook>, at the tag of the release, `v<version>`, such as `v0.1.0`: the scripts, configs, models' and animations' Blender sources, and the scripts that build them.

**Written offer.** For at least three years from the date of each release, anyone may have the complete corresponding source code of that release, in machine-readable form, at no charge beyond the cost of physically sending it: ask by opening an issue at <https://github.com/casvanluijtelaar/arma-grappling-hook/issues>, naming the release.

**Credits.** The mod includes the script macros of CBA_A3 (<https://github.com/CBATeam/CBA_A3>), which grew from those of ACE3 (<https://github.com/acemod/ACE3>); their headers are in the source unchanged, under CBA_A3's license, whose text this release carries in `include/x/cba/LICENSE.md`. Arma 3 is a trademark of Bohemia Interactive. This mod is not made, approved or supported by Bohemia Interactive, the CBA team or the ACE3 team. The models and animations are binarized with Bohemia Interactive's Arma 3 Tools, whose license restricts commercial use of content binarized with them; only Bohemia Interactive can settle what that means for a commercial use of this mod.
