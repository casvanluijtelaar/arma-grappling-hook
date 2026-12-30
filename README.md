<p align="center">
  <img src="https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/banner.jpg" alt="Advanced Grappling. Throw a hook. Climb the rope. A soldier hangs on a rope at a white wall, the hook holding on the roof above." width="100%">
</p>

# Advanced Grappling

**Grappling hooks for Arma 3, in singleplayer and multiplayer: throw a hook onto a roof, a wall or a ledge, and climb its rope.**

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499) · [Video](https://youtu.be/u4T9eJqN-1w) · [Changelog](https://github.com/casvanluijtelaar/arma-grappling-hook/blob/main/CHANGELOG.md) · [Report a problem](https://github.com/casvanluijtelaar/arma-grappling-hook/issues) · [Contributing](https://github.com/casvanluijtelaar/arma-grappling-hook/blob/main/CONTRIBUTING.md)

[![Steam Workshop subscribers](https://img.shields.io/steam/subscriptions/3123207499?label=Workshop%20subscribers)](https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499) [![License: GPL-2.0-or-later](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)](#license-source-and-credits)

- **Four ways up.** Throw a hook, fire one from the grapple gun or from a 40 mm grenade launcher, or place one at an edge you stand on.
- **A rope that lies where it falls.** Over roofs, balconies, walls and rocks, and down between them. A hook that finds no edge still leaves its rope.
- **Move on the rope.** Climb, slide, walk the wall, push off and swing. Climb over at the top, or step off onto a balcony.
- **Keep fighting.** Aim, fire and reload while you hang.
- **One rope for everyone.** The server decides every catch and who is on which rope. A player who joins later sees every rope as it is.

**You need** [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997). ACE3 is optional. The mod runs in singleplayer and on Windows dedicated servers. It has not been checked on player-hosted servers or on Linux dedicated servers.

## Contents

- [Quickstart](#quickstart)
- [Gallery](#gallery)
- [For players](#for-players): the hooks, the keys, the grapple gun, the 40 mm round
- [For server admins](#for-server-admins): installing, settings, remote execution, BattlEye
- [Contributing](#contributing)
- [License, source and credits](#license-source-and-credits)

## Quickstart

### Play

1. Subscribe to [Advanced Grappling](https://steamcommunity.com/sharedfiles/filedetails/?id=3123207499) and [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997) on the Steam Workshop, and load both in the Arma 3 launcher.
2. In the Arsenal, take a **Grappling Hook (15 m)** or **(30 m)** from the throwables.
3. Choose the hook as you choose a grenade, aim at the edge of a roof and throw it with your throw key (G by default). You hear it hit, and its rope hangs down the wall.
4. Walk up to the rope and choose **Get on rope** in the scroll menu. A hint shows your keys.

| Key, by default | What it does |
|---|---|
| W, S | Climb up, climb down |
| Shift+S | Slide down |
| A, D | Walk along the wall |
| V | Push off the wall |
| Ctrl+C | Climb over at an edge the rope hangs over, or step off onto a balcony or ledge |
| Ctrl+X | Let go |

To take your hook back, stand at the rope and choose **Retrieve rope** in the scroll menu. More in [For players](#for-players).

### Run a server

1. Load CBA_A3 and this mod on the server and on every client.
2. Copy the release's key, `keys/agh_<version>.bikey` in the mod's folder, into the server's `keys` folder.
3. If a mission whitelists remote execution, or BattlEye is on, add the entries in [For server admins](#for-server-admins).

## Gallery

<p align="center">
  <a href="https://youtu.be/u4T9eJqN-1w"><img src="https://i.ytimg.com/vi/u4T9eJqN-1w/maxresdefault.jpg" alt="Watch the video on YouTube: a soldier on a rope at a wall aims a rifle" width="640"></a><br>
  <a href="https://youtu.be/u4T9eJqN-1w"><b>▶ Watch the video</b></a>
</p>

| ![A soldier has thrown a hook, which flies toward the roof of a house with its rope behind it](https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/page/gallery/1-throw.jpg)<br>**Throw a hook at a roof** | ![A steel hook holds on the edge of a tiled roof, its rope hanging down the wall](https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/page/gallery/2-hook.jpg)<br>**It holds on a real edge** |
|:---:|:---:|
| ![A soldier on a rope swings clear of the wall of a house](https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/page/gallery/3-push-off.jpg)<br>**Push off the wall and swing** | ![A soldier hanging on a rope, feet on the wall, aims a rifle](https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/page/gallery/4-weapons.jpg)<br>**Use your weapons on the rope** |
| ![A soldier goes up a rope with the grapple gun in hand](https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/page/gallery/5-motor.jpg)<br>**Let the grapple gun's motor pull you up** | ![A soldier crouches on the roof above the hook they climbed](https://raw.githubusercontent.com/casvanluijtelaar/arma-grappling-hook/main/tools/media/page/gallery/6-over.jpg)<br>**Climb over onto the roof** |

## For players

### The hooks

| Item | What it is | How you use it |
|---|---|---|
| Grappling Hook (15 m), Grappling Hook (30 m) | A hook you throw or place, with a 15 m or 30 m rope | To throw it, choose it with the game's throwable selection (by default the key that cycles your grenades) and throw it with the game's throw key, as a grenade. To place it, stand on a roof or a ledge at its edge, facing out over the drop, and choose "Place hook (15 m)" or "Place hook (30 m)" in the scroll menu, which shows them only where there is an edge to place a hook on. |
| Grapple gun | A handgun that fires a hook with its rope | Load it with a grapple gun round and fire it at the edge you want, as any handgun. |
| Grapple Gun Round (100 m) | The grapple gun's ammunition, one hook with its 100 m rope | Drag it onto the gun in the inventory, or press your reload key with the gun in hand. |
| 40 mm Grapple Round (100 m) | One hook with its 100 m rope, for a grenade launcher under a rifle | Load it into the launcher as any 40 mm grenade and fire it at the edge you want. |

- **Its rope.** Every hook leaves a rope. Near an edge the hook holds on it. With no edge near, it falls or slides until it lies still, and its rope starts there. You hear one metal cling where it hits.
- **Over things.** The rope lies over the roofs, balconies, walls and rocks under the hook's flight and hangs down between them. Vehicles, people, trees, bushes and fences hold no hook. The rope of a hook you place hangs straight down and ends on the first thing you can stand on: to go on from a balcony, place another hook there.
- **The length.** The rope runs from the hook back toward you: 15 m or 30 m for a hook you throw, 100 m for the grapple gun's and the 40 mm round's. Throw too far and it ends before it reaches you: walk to it.

### On the rope

Walk up to the rope, within about 2 m of it where it hangs, from below, beside it or on top of the edge it hangs over, and choose **Get on rope** in the scroll menu. A hint shows your keys for 5 seconds. A railing between you and the rope is no hindrance, a wall is.

Every key is a CBA keybind under **Grappling hooks** in Esc, Options, Controls, Configure Addons, and every action is in the scroll menu while it applies. A key acts only while you are on a rope; otherwise it does what the game does.

| Action | Key, by default | Scroll menu | What it does |
|---|---|---|---|
| Climb up | your move-forward key (W), held | "Climb up the rope" | Climbs up, slower the more you carry. |
| Climb down | your move-back key (S), held | "Climb down the rope" | Climbs down, slower the more you carry. |
| Slide down | Shift with your move-back key, held | "Slide down the rope" | Slides down fast, whatever you carry. |
| Move left, move right along the wall | your strafe keys (A, D), held | "Move left along the wall", "Move right along the wall" | Walks the wall that way; let go of the key and gravity swings you back under the rope. |
| Push off the wall | your jump key, the game's "Step over" (V) | "Push off the wall" | Pushes you out from the wall; with a strafe key held, out and to that side. |
| Climb over | Ctrl+C | "Climb over" | At an edge the rope hangs over, climbs onto it; elsewhere, steps off onto a balcony, ledge, sill or roof within reach of your feet. |
| Let go | Ctrl+X | "Let go of the rope" | Drops you at once. |

- **One stretch at a time.** Where the rope lies over a balcony, a ledge or a wall you stop at the edge. Climb over and you stand on it, off the rope. To go on, face the way you want to go, the wall above you or the drop on the other side, and get on again.
- **Stamina.** Climbing up, climbing down, walking the wall and pushing off use your stamina; holding on, sliding and the grapple gun's motor do not. Out of stamina, you can still hold on, climb down, slide and let go.
- **Getting off.** Your feet reaching the ground, or solid ground under your feet anywhere on the rope, take you off the rope standing. If the rope ends above the ground you stop at its end and hold on.
- **Falling.** If you let go, or are knocked out or killed on the rope, you fall.
- **Weapons.** You turn and look with your mouse, use your weapons, sights and reload, and switch to your primary weapon or your sidearm with their own keys, as on foot.

### The grapple gun

- **Firing.** The gun fires its hook where your crosshair is, a long way: at 45° a hook flies about 100 m, and its rope reaches 100 m back from it. Once fired, the gun is empty until you load another round.
- **Its rope** ties nobody: walk to it and get on as on any rope.
- **Its motor.** With the gun in your hands on any rope, climbing up and down is done by its motor, at a steady speed, whatever you carry and with no stamina. Draw your main weapon and you climb by hand again.

### The 40 mm round

- **Launchers.** It fits every single-shot 40 mm launcher of the game, the MX 3GL's among them, where it loads as one round. It fits no launcher that takes 40 mm rounds by the six, and none of the GP-25 family.
- **Loading and firing.** Choose the launcher as you do for a grenade, load the round with your reload key or by dragging it onto the launcher in the inventory, and fire. At 45° it lands about 50 m away, and fired straight up it rises about 25 m.
- **Aim higher than for a grenade.** The launcher's sight is marked for its own grenades, which fly much faster, so the round falls far short of the mark. For a point on the ground 40 m away use the mark of 400 m, for 28 m the mark of 300 m, and for 17 m the mark of 200 m.

### Getting your hook back

Stand within about 2 m of the rope anywhere along it, at its hook, its middle or its end, and choose **Retrieve rope** in the scroll menu: the rope comes down and you get back what it was made with: the hook, to throw or place again, the grapple gun's round, or the 40 mm round. If you carry too much, the hook lies at your feet. Anyone can retrieve any rope nobody is on. A hook that lies on the ground without a rope you take with the game's "Take".

### What the license lets you do

You may use, copy, modify, repack and redistribute this mod, in your unit's modpack too, under the GNU General Public License version 2 or later: pass it on with the license, the notices and the source, or the offer of it, all [below](#license-source-and-credits).

## For server admins

### Installing

1. Load CBA_A3 and this mod on the server and on every client. ACE3 is optional.
2. Copy the key of this release, `keys/agh_<version>.bikey` in the mod's folder as Steam installed it, into the server's `keys` folder. Each release has its own key, so install the new key with each update and remove the old one.
3. If the server's missions whitelist remote execution, or BattlEye filters it, add the entries of [the whitelist](#remote-execution-the-whitelist) and [BattlEye](#remote-execution-battleye).

### Settings

Every setting is a CBA setting under **Grappling hooks** in Esc, Options, Addon Options, global: the server's value holds for every player. To force them, set them in the server's tab of Addon Options, or in the mission's or the server's `cba_settings.sqf` with `force force`, as for any CBA setting.

| Setting | Variable | Default | Range |
|---|---|---|---|
| Rope length, the hook of 15 m (m) | `agh_ropeLengthShort` | 15 | 2 to 100 |
| Rope length, the hook of 30 m (m) | `agh_ropeLengthLong` | 30 | 2 to 100 |
| Rope length, the grapple gun's round and the 40 mm round (m) | `agh_ropeLengthRound` | 100 | 2 to 100 |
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
| 40 mm round: launch speed (m/s) | `agh_40mmSpeed` | 22.1 | 10 to 100 |
| Edge: top normal (z) | `agh_edgeTopNormal` | 0.8 | 0.5 to 1 |
| Edge: top depth (m) | `agh_edgeTopDepth` | 0.15 | 0.05 to 1 |
| Edge: drop below the lip (m) | `agh_edgeDrop` | 1.5 | 0.5 to 5 |
| Edge: catch height (m) | `agh_edgeCatchHeight` | 1.0 | 0.3 to 2 |
| Edge: catch depth (m) | `agh_edgeCatchDepth` | 3.0 | 0.5 to 10 |

Climbing speeds by hand and walking the wall are multiplied by 1 − load slowdown × load, where load is the share of the most a soldier can carry, never below the load factor floor. The edge settings decide what a hook holds on; leave them at their defaults unless hooks hold where they should not, or fall where they should hold.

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

- **ACE3 and Animated Grenade Throwing.** This release does not support ACE3's advanced throw and interaction menu, nor Animated Grenade Throwing's throw: throw the hooks with the game's own throw, and use the scroll menu or the keys above.
- **Advanced Urban Rappelling.** The mod does not need it.
- **Missions made for the old Advanced Grappling.** This mod has other items than the old one of the same name. The [changelog](https://github.com/casvanluijtelaar/arma-grappling-hook/blob/main/CHANGELOG.md) names what to replace in missions, loadouts and arsenal lists.

## Contributing

Found a problem, or have an idea? [Open an issue](https://github.com/casvanluijtelaar/arma-grappling-hook/issues). [CONTRIBUTING.md](https://github.com/casvanluijtelaar/arma-grappling-hook/blob/main/CONTRIBUTING.md) says what to put in a report, how to build the mod from source and how to propose a change.

## License, source and credits

Copyright (C) 2026 the arma-grappling-hook authors.

This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version. This program is distributed in the hope that it will be useful, but **WITHOUT ANY WARRANTY**; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License, in the file `LICENSE` beside this README, for more details.

Each of the mod's own source files says so at its top.

**The complete source** of each release is in the repository at <https://github.com/casvanluijtelaar/arma-grappling-hook>, at the tag of the release, `v<version>`, such as `v0.1.0`: the scripts, configs, models' and animations' Blender sources, and the scripts that build them.

**Written offer.** For at least three years from the date of each release, anyone may have the complete corresponding source code of that release, in machine-readable form, at no charge beyond the cost of physically sending it: ask by opening an issue at <https://github.com/casvanluijtelaar/arma-grappling-hook/issues>, naming the release.

**Credits.** The mod includes the script macros of CBA_A3 (<https://github.com/CBATeam/CBA_A3>), which grew from those of ACE3 (<https://github.com/acemod/ACE3>); their headers are in the source unchanged, under CBA_A3's license, whose text this release carries in `include/x/cba/LICENSE.md`. Arma 3 is a trademark of Bohemia Interactive. This mod is not made, approved or supported by Bohemia Interactive, the CBA team or the ACE3 team. The models and animations are binarized with Bohemia Interactive's Arma 3 Tools, whose license restricts commercial use of content binarized with them; only Bohemia Interactive can settle what that means for a commercial use of this mod.
