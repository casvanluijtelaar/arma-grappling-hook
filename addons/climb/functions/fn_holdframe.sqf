// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of the hold (PR-07), on the climber's machine: releases a unit that is down (CLB-05) or whose rope
// is gone, steps the unit along the line by its input, sets the climb state, puts the unit there with
// setVelocityTransformation (C3), and keeps the server told of the height on the rope, at most four times a
// second.
#include "..\script_component.hpp"

private _m = agh_climb_hold;
private _unit = _m get "unit";
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith { [_unit, "down"] call agh_fnc_holdEnd };
private _anchor = _m get "anchor";
if (isNull _anchor || {_anchor getVariable ["agh_rope_removed", false]}) exitWith { [_unit, "removed"] call agh_fnc_holdEnd };

private _top = _m get "topZ";
private _bottom = _m get "bottomZ";
private _input = _m get "input";
private _vz = [0, agh_speedUp, -agh_speedDown] select ((["up", "down"] find _input) + 1);
private _z = (((_m get "z") + _vz * diag_deltaTime) max _bottom) min _top;
if (_z >= _top || {_z <= _bottom}) then { _vz = 0 };

// The climber is put on the ground before the hold ends: a long frame carries the step far past where the
// last frame left them, and the hold's end leaves the unit where it stands.
if (_input isEqualTo "down" && {_z <= _bottom} && {_m get "ground"}) exitWith {
    _m set ["z", _z];
    private _pos = (_m get "line") vectorAdd [0, 0, _z];
    private _dir = vectorDir _unit;
    _dir = vectorNormalized [_dir select 0, _dir select 1, 0];
    _unit setVelocityTransformation [_pos, _pos, [0, 0, 0], [0, 0, 0], _dir, _dir, [0, 0, 1], [0, 0, 1], 1];
    [_unit, "ground"] call agh_fnc_holdEnd;
};

private _state = switch (true) do {
    case (_input isEqualTo "up" && {_z < _top}): { "CLIMBING_UP" };
    case (_input isEqualTo "down" && {_z > _bottom}): { "CLIMBING_DOWN" };
    case (_z >= _top): { "AT_TOP" };
    case (_z <= _bottom && {!(_m get "ground")}): { "AT_END" };
    default { "HOLDING" };
};
_m set ["z", _z];
_m set ["vz", _vz];
if (_state isNotEqualTo (_m get "state")) then {
    _m set ["state", _state];
    _unit setVariable ["agh_climbState", _state];
    [_unit, _state] call agh_fnc_holdAnim;
};

private _pos = (_m get "line") vectorAdd [0, 0, _z];
private _vel = [0, 0, _vz];
private _dir = vectorDir _unit;
_dir = vectorNormalized [_dir select 0, _dir select 1, 0];
_unit setVelocityTransformation [_pos, _pos, _vel, _vel, _dir, _dir, [0, 0, 1], [0, 0, 1], 1];

if (abs (_z - (_m get "sentZ")) > 0.1 && {diag_tickTime - (_m get "sentAt") >= 0.25}) then {
    _m set ["sentZ", _z];
    _m set ["sentAt", diag_tickTime];
    [_unit, _z - _bottom] remoteExecCall ["agh_fnc_srvHeight", 2];
};
