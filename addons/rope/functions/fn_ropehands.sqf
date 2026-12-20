// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeHands: where this machine draws the rope through its holder, ASL, or [] when nobody
// holds it (PR-07 step 5): the hip a climber hangs by, as from a harness, or the hands of a rider of the grapple
// gun's line. Read from the holder as this machine draws them, AGH_HIP_UP straight above the unit's origin, so the
// rope meets the hip of the body this machine draws and follows the climber's swing as it sees it (ROPE-01,
// MP-01). Only within the range the server granted (AUTH-06): never above the rope's top, nor further from it than
// the server's length of rope above the hip, agh_rope_above, plus the range tolerance of 1.5 m; a hip seen outside
// it has the rope drawn through the nearest point within it.
#include "..\script_component.hpp"

params ["_anchor"];

private _holder = _anchor getVariable ["agh_holder", objNull];
if (isNull _holder || {!alive _holder} || {(_holder getVariable ["agh_onRope", objNull]) isNotEqualTo _anchor}) exitWith { [] };
private _top = ([_anchor] call agh_fnc_ropeLine) select 0;
private _hip = (getPosASLVisual _holder) vectorAdd [0, 0, AGH_HIP_UP];

([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop"];
private _max = (_anchor getVariable ["agh_rope_above", _anchor getVariable ["agh_length", 0]]) + 1.5;
private _r = _hip vectorDiff _top;
if (vectorMagnitude _r > _max) then { _hip = _top vectorAdd ((vectorNormalized _r) vectorMultiply _max) };
// A holder on foot may stand as high as the top or higher, on a floor that rises past it (CLB-16).
if (!(_anchor getVariable ["agh_onFoot", false]) && { (_hip select 2) > (_top select 2) - _lenTop }) then { _hip set [2, (_top select 2) - _lenTop] };
_hip
