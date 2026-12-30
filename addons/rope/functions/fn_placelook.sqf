// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// call agh_fnc_placeLook, on a machine with a player, every AGH_PLACE_LOOK s: whether the player's unit stands where a hook
// can be placed (PLC-01, CTL-02). agh_place_edge is the unit an edge was found for, or objNull; "Place hook" is offered by
// that alone (agh_fnc_addActions). It looks only for a unit on foot and off a rope that carries a hook to place, and only
// once it has moved or turned from where it was looked for last, agh_place_at, [unit, positionASL, direction]: a unit that
// stands still causes no look. It looks with the server's own scan (agh_fnc_findEdgeTop), a part of it a frame, so that no
// frame carries a whole look (PERF-08), and not at all where the ground lies too high for a drop. The server judges the
// request itself (agh_fnc_srvPlace).
#include "..\script_component.hpp"

if (agh_place_eh >= 0) exitWith {};
private _unit = call CBA_fnc_currentUnit;
if (!alive _unit || { !isNull objectParent _unit } || { (_unit getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }
    || { (["agh_hook_short", "agh_hook_long", "agh_placed_short", "agh_placed_long"] arrayIntersect itemsWithMagazines _unit) isEqualTo [] }) exitWith {
    agh_place_edge = objNull;
    agh_place_at = [objNull, [0, 0, 0], 0];
};

private _pos = getPosASL _unit;
private _dir = getDir _unit;
agh_place_at params ["_of", "_was", "_faced"];
if (_of isEqualTo _unit && { _was distance _pos < AGH_PLACE_MOVED } && { abs ((_dir - _faced + 540) % 360 - 180) < AGH_PLACE_TURNED }) exitWith {};
agh_place_at = [_unit, _pos, _dir];

// A lip has the drop setting free below it and lies no higher over the feet than the placing reach, so with no ground
// this far below the feet there is none (ROPE-03, PLC-01): nothing stands lower than the ground. The face below a lip
// 1.5 m off may lean out some 2 m more. This rules out level ground, streets and ground floors for a few heights read.
private _low = (_pos select 2) - (agh_edgeDrop - (0.5 max (agh_edgeCatchHeight + 0.05))) + AGH_PLACE_ROUGH;
if (AGH_PLACE_AROUND findIf { getTerrainHeightASL (_pos vectorAdd _x) < _low } < 0) exitWith { agh_place_edge = objNull };

agh_place_eh = [{
    params ["_args", "_eh"];
    private _r = _args call agh_fnc_findEdgeTop;
    if (_r isEqualTo []) exitWith {};
    agh_place_edge = [objNull, _args select 0] select (_r select 0);
    agh_place_eh = -1;
    [_eh] call CBA_fnc_removePerFrameHandler;
}, 0, [_unit, [], AGH_PLACE_UNITS]] call CBA_fnc_addPerFrameHandler;
