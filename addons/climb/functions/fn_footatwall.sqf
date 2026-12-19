// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] call agh_fnc_footAtWall: whether a holder on foot is at the wall (section 1 of 04, "At the wall, on
// foot"): in reach to get on the rope, with a face within the wall reach in front of the body, toward the face the
// rope hangs down, against the anchor's facing: at the foot of the wall, a face at the body's height; at the edge
// of a balcony or a ledge, the face going down below its edge, which the ground ending within the wall reach out
// toward the rope shows (GUN-02, CLB-16).
#include "..\script_component.hpp"

params ["_unit", "_anchor"];
if (([_unit, _anchor] call agh_fnc_ropeReach) isEqualTo "") exitWith { false };
private _facing = _anchor getVariable ["agh_facing", 0];
private _out = [sin _facing, cos _facing, 0];
private _feet = getPosASL _unit;
private _hit = {
    params ["_a", "_b"];
    ((lineIntersectsSurfaces [_a, _b, _unit, objNull, true, 4, "GEOM", "VIEW"])
        findIf { isNull (_x select 2) || { ((getModelInfo (_x select 2)) select 0) isNotEqualTo "rope.p3d" } }) >= 0
};
private _reach = AGH_WALL_REACH + AGH_BODY_REACH;
private _face = [0.5, 1.0] findIf {
    private _p = _feet vectorAdd [0, 0, _x];
    [_p, _p vectorAdd (_out vectorMultiply -_reach)] call _hit
} >= 0;
if (_face) exitWith { true };
private _beyond = (_feet vectorAdd (_out vectorMultiply _reach)) vectorAdd [0, 0, 0.3];
!([_beyond, _beyond vectorAdd [0, 0, -1.3]] call _hit)
