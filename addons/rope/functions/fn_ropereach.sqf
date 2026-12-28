// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor, to retrieve] call agh_fnc_ropeReach: how the unit is in reach of the rope (04-functional-requirements.md,
// section 1): "top" standing on the top within 1.5 m of the anchor, "line" within 2.0 m of the nearest
// point of the rope's line, or "" out of reach. A laid rope is in reach to retrieve within that of any point of it, its
// hook, its flat stretches and its coil among them (RET-01), and never to get on: nobody can climb it.
#include "..\script_component.hpp"

params ["_unit", "_anchor", ["_retrieve", false]];

private _pos = getPosASL _unit;
private _corners = _anchor getVariable "agh_corners";
if (!isNil "_corners") exitWith {
    if (!_retrieve) exitWith { "" };
    // A ball round the rope, its coil and the reach, worked out once: most ropes a player is not near end here.
    private _ball = _anchor getVariable "agh_rope_ball";
    if (isNil "_ball") then {
        private _mid = (_corners select 0) vectorAdd (((_corners select -1) vectorDiff (_corners select 0)) vectorMultiply 0.5);
        _ball = [_mid, 4 + selectMax (_corners apply { _x distance _mid })];
        _anchor setVariable ["agh_rope_ball", _ball];
    };
    if (_pos distance (_ball select 0) > (_ball select 1)) exitWith { "" };
    private _in = _pos distance (_corners select 0) <= AGH_REACH;
    for "_i" from 1 to (count _corners - 1) do {
        if (_in) exitWith {};
        private _a = _corners select (_i - 1);
        private _d = (_corners select _i) vectorDiff _a;
        private _len2 = _d vectorDotProduct _d;
        private _f = if (_len2 < 0.000001) then { 0 } else { 0 max ((((_pos vectorDiff _a) vectorDotProduct _d) / _len2) min 1) };
        _in = _pos distance (_a vectorAdd (_d vectorMultiply _f)) <= AGH_REACH;
    };
    if (!_in && { _pos distance (_corners select -1) < 4 }) then {
        _in = ((([_anchor] call agh_fnc_layPose) select 1) findIf { _pos distance _x <= AGH_REACH }) >= 0;
    };
    ["", "line"] select _in
};
private _anchorPos = getPosASL _anchor;
if (_pos distance _anchorPos <= 1.5 && {(_pos select 2) > (_anchorPos select 2) - 0.5}) exitWith { "top" };

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom"];
private _z = ((_pos select 2) max (_bottom select 2)) min (_top select 2);
private _nearest = [_top select 0, _top select 1, _z];
["", "line"] select (_pos distance _nearest <= AGH_REACH)
