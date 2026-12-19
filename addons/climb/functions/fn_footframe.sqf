// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of the hold on foot (GUN-02, CLB-16, C19), on the holder's machine. Ends it once the unit is down or in a
// vehicle or the rope is no longer theirs. Where the distance from the rope's top to the hip reaches the length on
// foot, the rope is taut: a unit whose feet have left the ground and who falls faster than AGH_CATCH_SPEED, or
// whose feet stay off the ground for AGH_CATCH_AIR with the rope taut, held up by it, is caught, hanging on the rope at that length with the speed it fell at (section 1 of 04, "A fall caught on foot");
// otherwise the part of its movement that would take the hip further along the rope is taken away, and the unit is
// put back onto the length in the same frame, so it stops as at a wall and does not bounce.
#include "..\script_component.hpp"

private _f = agh_foot_hold;
private _unit = _f get "unit";
private _anchor = _f get "anchor";
if (!alive _unit || { !(lifeState _unit in ["HEALTHY", "INJURED"]) }) exitWith { [_unit, "down"] call agh_fnc_footEnd };
if (isNull _anchor || { _anchor getVariable ["agh_rope_removed", false] }
    || { time - (_f get "at") > 2 && { (_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit } }) exitWith {
    [_unit, "freed"] call agh_fnc_footEnd;
};
if (vehicle _unit isNotEqualTo _unit) exitWith { [_unit, "vehicle"] call agh_fnc_footEnd };

private _len = _f get "len";
private _top = _f get "top";
private _pos = getPosASL _unit;
private _hip = _pos vectorAdd [0, 0, AGH_HIP_UP];
private _d = _hip vectorDiff _top;
private _r = vectorMagnitude _d;
if (_r < _len - 0.02) exitWith {};

private _n = _d vectorMultiply (1 / (_r max 0.001));
private _v = velocity _unit;
// Off the ground: no surface lies within 0.3 m below the feet but the rope drawn from the hip to them. The engine's
// own touch is no guide while the rope holds the unit: it flickers for a walker held back, and holds for one the
// rope holds up in the air.
private _off = ((lineIntersectsSurfaces [_pos vectorAdd [0, 0, 0.5], _pos vectorAdd [0, 0, -0.3], _unit, objNull, true, 16, "GEOM", "VIEW"])
    findIf { isNull (_x select 2) || { ((getModelInfo (_x select 2)) select 0) isNotEqualTo "rope.p3d" } }) < 0;
if (!_off) then { _f set ["air", -1] } else { if ((_f getOrDefault ["air", -1]) < 0) then { _f set ["air", time] } };
if (_off && { (_v select 2) < -AGH_CATCH_SPEED || { time - (_f get "air") >= AGH_CATCH_AIR } }) exitWith {
    // The fall is caught: the unit hangs on the rope at the length on foot, the server told (agh_fnc_srvCaught).
    [_unit, "caught"] call agh_fnc_footEnd;
    [_unit, _anchor, false, _len, _v] call agh_fnc_holdStart;
    [_unit, _len] remoteExecCall ["agh_fnc_srvCaught", 2];
    ["agh_caught", [_unit, _anchor, _len, _v]] call CBA_fnc_localEvent;
};
if (_r <= _len) exitWith {};
private _outV = _v vectorDotProduct _n;
if (_outV > 0) then { _v = _v vectorDiff (_n vectorMultiply _outV) };
private _feet = ((_top vectorAdd (_n vectorMultiply _len)) vectorAdd [0, 0, -AGH_HIP_UP]);
// Held on the ground, the feet stay at the ground's height: the rope takes the hip back across it, not up.
private _h = (_d select 2);
if (!_off && { abs _h < _len }) then {
    private _across = [_d select 0, _d select 1, 0];
    private _keep = sqrt ((_len * _len) - (_h * _h));
    _feet = (_top vectorAdd ((vectorNormalized _across) vectorMultiply _keep)) vectorAdd [0, 0, _h - AGH_HIP_UP];
    // Across the ground, not up the rope's sphere: the movement out across it goes, and none goes up.
    _v = velocity _unit;
    private _acrossN = vectorNormalized _across;
    private _outH = _v vectorDotProduct _acrossN;
    if (_outH > 0) then { _v = _v vectorDiff (_acrossN vectorMultiply _outH) };
    _v set [2, (_v select 2) min 0];
};
private _dir = vectorDir _unit;
_unit setVelocityTransformation [_feet, _feet, _v, _v, _dir, _dir, vectorUp _unit, vectorUp _unit, 1];
