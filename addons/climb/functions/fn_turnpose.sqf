// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, turn] call agh_fnc_turnPose, each frame, on every machine that draws a climber on a rope: takes the rope
// state the unit is in to the place in its animation for a climber turned by turn degrees from facing the wall
// (agh_fnc_turnPlace), so their feet stay on the wall at every turn (CLB-03). Each machine reads the turn from the
// way it sees the unit face, so nothing goes over the network for it (PERF-03). Half a weapon switch that has
// played its row goes on to the next state here, as its animation has the other turns' rows after it. On the
// climber's own machine each switch is one other machines see the climber fall by until their next update, so it
// goes through agh_fnc_holdSwitch, and a turn's switch comes at most once in AGH_SWITCH_GAP; a walk's loop goes back
// and half a weapon switch goes on whenever due (MP-06). In a singleplayer game no other machine draws the climber,
// so the pose follows the turn in every frame and the feet stay on the wall however fast the climber turns (US-008).
// A walk facing the wall plays its loop on by itself and goes back once in AGH_AHEAD_LOOPS loops. Returns the turn
// the pose is for.
#include "..\script_component.hpp"

params ["_unit", "_turn"];
private _move = animationState _unit;
if ((_move select [0, 9]) isNotEqualTo "agh_rope_") exitWith { 0 };
private _place = (getUnitMovesInfo _unit) select 0;
private _hold = missionNamespace getVariable ["agh_climb_hold", createHashMap];
private _own = local _unit && { (_hold getOrDefault ["unit", objNull]) isEqualTo _unit };
// Whether the turn may switch the pose now: always on another machine, where a switch moves nothing. On the climber's
// own it waits for the game's blend into the state, and for the gap where another machine draws the climber.
private _free = !_own || {
    diag_tickTime - (_hold getOrDefault ["blendAt", -1e9]) >= AGH_SWITCH_GAP
    && { !isMultiplayer || { diag_tickTime - (_hold getOrDefault ["switchAt", -1e9]) >= AGH_SWITCH_GAP } }
};
// The game goes into a weapon switch at any place in it: it is taken to the start of its row.
if (_move isNotEqualTo (_unit getVariable ["agh_turn_move", ""])) then {
    _unit setVariable ["agh_turn_move", _move];
    // A state the game blends into reads the place of the state it blends from for a moment: the climber's own
    // machine leaves its pose for the gap. A state it put the unit in itself reads its own place at once.
    if (_own) then {
        if ((_hold getOrDefault ["putIn", ""]) isNotEqualTo _move) then { _hold set ["blendAt", diag_tickTime]; _free = false };
        _hold set ["putIn", ""];
    };
    if ("_rfl_pst" in _move || { "_pst_rfl" in _move }) then { [_unit, [_move, [_move, _turn] call agh_fnc_turnPlace, 0, false]] call agh_fnc_holdSwitch; _place = -1 };
};
private _to = [_move, _turn, _place] call agh_fnc_turnPlace;
if (_to < 0) exitWith { 0 };
private _kind = agh_climb_turns get _move;
if (_kind == 1) exitWith {
    // A pose within AGH_TURN_NEAR of the turn is kept, and the last frame comes round to the first, so a place a hair
    // before the end is the start's pose.
    private _off = abs (_to - _place);
    if ((_off min (1 - _off)) <= AGH_TURN_NEAR / (AGH_TURN_FINE * (2 * AGH_TURN_MAX / AGH_TURN_FINE + 1))) exitWith { _turn };
    if (_free) exitWith { [_unit, [_move, _to, 1, false]] call agh_fnc_holdSwitch; _turn };
    // Held back by the gap: the pose is still the one for the turn of the frame it is at.
    private _stills = 2 * AGH_TURN_MAX / AGH_TURN_FINE + 1;
    private _at = round ((_place max 0 min 1) * _stills);
    ([_at, _at - _stills] select (_at > _stills / 2)) * AGH_TURN_FINE
};
private _long = [AGH_WALK_ROW, AGH_SWITCH_ROW] select (_kind == 3);
private _rows = 2 * AGH_TURN_MAX / AGH_TURN_ROW + 1;
private _last = _rows * _long - 1;
// A walk facing the wall plays on by itself and is put back once it has played AGH_AHEAD_LOOPS loops.
if (_kind == 4) exitWith {
    if (_place >= 0 && { abs (_to - _place) > 0.0001 }) then { [_unit, [_move, _to, 1, false]] call agh_fnc_holdSwitch };
    0
};
private _frame = _to * _last;
private _row = floor ((_frame + 0.001) / _long);
if (_kind == 3 && { _frame - _row * _long >= AGH_SWITCH_ROW - 2 }) exitWith {
    private _next = switch (_move) do {
        case "agh_rope_rfl_pst": { "agh_rope_rfl_pst_end" };
        case "agh_rope_pst_rfl": { "agh_rope_pst_rfl_end" };
        case "agh_rope_rfl_pst_end": { "agh_rope_pst" };
        default { "agh_rope_rfl" };
    };
    _unit setVariable ["agh_turn_move", _next];
    [_unit, [_next, [_next, _turn] call agh_fnc_turnPlace, 1, false]] call agh_fnc_holdSwitch;
    _turn
};
// A walk that has run past its row's loop goes back now; a change of row waits for the gap, and the row the walk
// is in is the one its pose is for meanwhile.
private _now = (_place max 0) * _last;
private _due = _kind == 2 && { _now - (floor ((_now + 0.001) / _long)) * _long >= AGH_WALK_LOOP };
if (_place >= 0 && { abs (_to - _place) > 0.0001 }) then {
    if (_due || { _free }) then {
        [_unit, [_move, _to, 1, false]] call agh_fnc_holdSwitch;
    } else {
        _row = floor ((_now + 0.001) / _long);
    };
};
([_row, _row - _rows] select (_row > _rows / 2)) * AGH_TURN_ROW
