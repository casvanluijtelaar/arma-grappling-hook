// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, turn] call agh_fnc_turnPose, each frame, on every machine that draws a climber on a rope: takes the rope
// state the unit is in to the place in its animation for a climber turned by turn degrees from facing the wall
// (agh_fnc_turnPlace), so their feet stay on the wall at every turn (CLB-03). Each machine reads the turn from the
// way it sees the unit face, so nothing goes over the network for it (PERF-03). Half a weapon switch that has
// played its row goes on to the next state here, as its animation has the other turns' rows after it. Returns the
// turn the pose is for.
#include "..\script_component.hpp"

params ["_unit", "_turn"];
private _move = animationState _unit;
if ((_move select [0, 9]) isNotEqualTo "agh_rope_") exitWith { 0 };
private _place = (getUnitMovesInfo _unit) select 0;
// The game goes into a weapon switch at any place in it: it is taken to the start of its row.
if (_move isNotEqualTo (_unit getVariable ["agh_turn_move", ""])) then {
    _unit setVariable ["agh_turn_move", _move];
    if ("_rfl_pst" in _move || { "_pst_rfl" in _move }) then { _unit switchMove [_move, [_move, _turn] call agh_fnc_turnPlace, 0, false]; _place = -1 };
};
private _to = [_move, _turn, _place] call agh_fnc_turnPlace;
if (_to < 0) exitWith { 0 };
private _kind = agh_climb_turns get _move;
if (_kind == 1) exitWith {
    if (abs (_to - _place) > 0.0004) then { _unit switchMove [_move, _to, 1, false] };
    _turn
};
private _long = [AGH_WALK_ROW, AGH_SWITCH_ROW] select (_kind == 3);
private _rows = 2 * AGH_TURN_MAX / AGH_TURN_ROW + 1;
private _frame = _to * (_rows * _long - 1);
private _row = floor ((_frame + 0.001) / _long);
if (_kind == 3 && { _frame - _row * _long >= AGH_SWITCH_ROW - 2 }) exitWith {
    private _next = switch (_move) do {
        case "agh_rope_rfl_pst": { "agh_rope_rfl_pst_end" };
        case "agh_rope_pst_rfl": { "agh_rope_pst_rfl_end" };
        case "agh_rope_rfl_pst_end": { "agh_rope_pst" };
        default { "agh_rope_rfl" };
    };
    _unit setVariable ["agh_turn_move", _next];
    _unit switchMove [_next, [_next, _turn] call agh_fnc_turnPlace, 1, false];
    _turn
};
if (_place >= 0 && { abs (_to - _place) > 0.0001 }) then { _unit switchMove [_move, _to, 1, false] };
([_row, _row - _rows] select (_row > _rows / 2)) * AGH_TURN_ROW
