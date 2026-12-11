// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, lipASL, endASL, inward] call agh_fnc_climbOverMove, where the unit is local, once the server has
// granted a climb over (PR-08 step 4). The hold ends in CLIMBING_OVER, in the mod's own climb over state
// (agh_rope_over, docs/animations.md); the unit moves in 1.2 s up to just above the lip and over it onto endASL,
// with setVelocityTransformation as the hold moves it (C3), and ends there crouched, OFF, holding the weapon
// it held on the rope, in the game's own crouching state of that weapon (CLB-08, CLB-09).
#include "..\script_component.hpp"

params ["_unit", "_lip", "_end", "_inward"];
if (isNull _unit || {!local _unit}) exitWith {};
[_unit, "over"] call agh_fnc_holdEnd;
_unit setVariable ["agh_climbState", "CLIMBING_OVER"];
[_unit, "CLIMBING_OVER"] call agh_fnc_holdAnim;

private _u = [sin _inward, cos _inward, 0];
private _mid = (_lip vectorAdd (_u vectorMultiply -0.2)) vectorAdd [0, 0, 0.3];
agh_climb_over = [_unit, getPosASL _unit, _mid, _end, _u, time];
agh_climb_overEh = addMissionEventHandler ["EachFrame", {
    agh_climb_over params ["_unit", "_from", "_mid", "_end", "_u", "_t0"];
    private _k = ((time - _t0) / 1.2) min 1;
    private _pos = if (_k < 0.6) then {
        _from vectorAdd ((_mid vectorDiff _from) vectorMultiply (_k / 0.6))
    } else {
        _mid vectorAdd ((_end vectorDiff _mid) vectorMultiply ((_k - 0.6) / 0.4))
    };
    if (!alive _unit || { _k >= 1 }) exitWith {
        removeMissionEventHandler ["EachFrame", _thisEventHandler];
        agh_climb_overEh = nil;
        agh_climb_over = nil;
        if (alive _unit) then {
            [_unit, true] call agh_fnc_weaponMove;
            _unit setPosASL _end;
            _unit setVelocity [0, 0, 0];
        };
        _unit setVariable ["agh_climbState", "OFF"];
    };
    _unit setVelocityTransformation [_pos, _pos, [0, 0, 0], [0, 0, 0], _u, _u, [0, 0, 1], [0, 0, 1], 1];
}];
