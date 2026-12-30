// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [itemClass] call agh_fnc_hookItem: what a hook's item class says of its rope: [the item its rope or its missed hook
// gives back (RET-01), its rope's length in metres (ITM-02)], both from its config entry, agh_gives and agh_length, the
// setting that holds the length. A class of release 0.1.0 gives back the item it became (07-tech-stack.md, section 6.1).
#include "..\script_component.hpp"

params ["_item"];
private _cfg = configFile >> "CfgMagazines" >> _item;
if (!isClass _cfg) then { _cfg = configFile >> "CfgWeapons" >> _item };
[getText (_cfg >> "agh_gives"), missionNamespace getVariable [getText (_cfg >> "agh_length"), 0]]
