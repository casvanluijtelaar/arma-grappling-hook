// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeBroken, on the server, from the anchor's Deleted and Killed handlers: the engine,
// a mission script or another mod has deleted or destroyed a rope's anchor that the mod did not take down
// (ROPE-07, C15). The rope comes down as broken: its holder falls as if they let go, the count drops,
// agh_ropeDown with "broken" reaches every machine with a player, and the hook falls from the lip out over
// the drop and lies at the foot of the face as a missed hook of the item the rope came from. The hook of a laid rope
// that lies with no edge stays where it lies.
#include "..\script_component.hpp"

params ["_anchor"];
if (isNull _anchor || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};

private _item = _anchor getVariable ["agh_item", ""];
private _facing = _anchor getVariable ["agh_facing", getDir _anchor];
private _out = [sin _facing, cos _facing, 0];
private _lip = getPosASL _anchor;
private _lies = !(_anchor getVariable ["agh_caught", true]);
[_anchor, "broken"] call agh_fnc_ropeRemove;
if (_item isNotEqualTo "") then {
    if (_lies) then { [_item, _lip, [0, 0, 1]] call agh_fnc_missedHook } else {
        [_item, _lip vectorAdd (_out vectorMultiply AGH_LINE_OUT), _out] call agh_fnc_missedHook;
    };
};
