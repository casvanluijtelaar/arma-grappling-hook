// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [lipASL, facing, length, itemClass, source] call agh_fnc_ropeCreate, on the server: puts a rope up. Creates
// the anchor on the lip, writes the rope's state on it as public variables (07-tech-stack.md, section 6.4),
// counts the rope, and queues the rope's one join-in-progress entry, tied to its anchor (C5). The bottom is
// the ground below the rope's line, the lowest surface the line meets within its length, else the line's top
// less the length: the posed rope runs straight down through a ledge, a balcony or a lower roof that sticks
// out below the lip, and a climber slides and climbs through it as the rope does (ROPE-01, CLB-14, US-072).
// Returns the anchor.
#include "..\script_component.hpp"

params ["_lip", "_facing", "_length", "_item", "_source"];

private _anchor = createVehicle ["agh_anchor", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_anchor setDir _facing;
_anchor setPosASL _lip;

private _top = _lip vectorAdd [AGH_LINE_OUT * sin _facing, AGH_LINE_OUT * cos _facing, 0];
private _end = _top vectorAdd [0, 0, -_length];
private _hit = lineIntersectsSurfaces [_top vectorAdd [0, 0, -0.05], _end, _anchor, objNull, true, 64, "GEOM", "VIEW"];
private _bottom = if (_hit isEqualTo []) then { _end } else { (_hit select -1) select 0 };

_anchor setVariable ["agh_holder", objNull, true];
_anchor setVariable ["agh_length", _length, true];
_anchor setVariable ["agh_bottomASL", _bottom, true];
_anchor setVariable ["agh_item", _item, true];
_anchor setVariable ["agh_source", _source, true];
_anchor setVariable ["agh_facing", _facing, true];

// An anchor the engine, a mission script or another mod deletes or destroys takes its rope down as broken
// (ROPE-07). The mod's own removal marks the anchor first, so these handlers leave it alone.
_anchor addEventHandler ["Deleted", { [_this select 0] call agh_fnc_ropeBroken }];
_anchor addEventHandler ["Killed", {
    params ["_anchor"];
    [_anchor] call agh_fnc_ropeBroken;
    deleteVehicle _anchor;
}];

agh_ropeCount = agh_ropeCount + 1;
publicVariable "agh_ropeCount";

// The server steps the rope too: its rope is the one MP-01 measures every machine's against (C4).
if (agh_physLive) then { [_anchor] call agh_fnc_simAnchor };
[_anchor] remoteExecCall ["agh_fnc_clRopeAppeared", 0, _anchor];
_anchor
