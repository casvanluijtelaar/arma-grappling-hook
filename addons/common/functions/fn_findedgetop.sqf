// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_findEdgeTop: the edge in front of a player standing on a top, for a placed hook
// (PLC-01). Returns [found, lipASL, facing], facing being the direction out over the drop in degrees.
//
// This is the stand-in of plan/implementation-plan.md, section 5, until M01: the top-side finder of
// research/tests/edge-probe/fn/fn_findEdgeFromTop.sqf, demoed only on a target it finds. It walks downward
// probes out from the player's feet in the direction they face, 0.2 m to 1.5 m, each from 0.5 m above the
// feet to 0.5 m below, until the surface ends; the last surface hit is the lip. Beyond the lip nothing may
// lie within 1.5 m below.
#include "..\script_component.hpp"

params ["_unit"];

private _pos = getPosASL _unit;
private _dir = vectorDir _unit;
_dir set [2, 0];
_dir = vectorNormalized _dir;

private _last = [];
private _endFound = false;
for "_s" from 0.2 to 1.5 step 0.1 do {
    private _p = _pos vectorAdd (_dir vectorMultiply _s) vectorAdd [0, 0, 0.5];
    private _ix = lineIntersectsSurfaces [_p, _p vectorAdd [0, 0, -1], _unit, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) exitWith { _endFound = true };
    _last = _ix select 0;
};
if (!_endFound || {_last isEqualTo []}) exitWith { [false, [], 0] };

_last params ["_topPos", "_topNormal", "_obj", "_parent"];
if ((_topNormal select 2) < 0.8) exitWith { [false, [], 0] };
private _host = [_parent, _obj] select (isNull _parent);
if !([_host] call agh_fnc_isEdgeHost) exitWith { [false, [], 0] };

private _beyond = _topPos vectorAdd (_dir vectorMultiply 0.3) vectorAdd [0, 0, -0.1];
if ((lineIntersectsSurfaces [_beyond, _beyond vectorAdd [0, 0, -1.5], _unit, objNull, true, 1, "GEOM", "VIEW"]) isNotEqualTo []) exitWith {
    [false, [], 0]
};

[true, _topPos, (((_dir select 0) atan2 (_dir select 1)) + 360) mod 360]
