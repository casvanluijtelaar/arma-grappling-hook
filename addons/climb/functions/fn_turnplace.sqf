// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [move, turn, place, layout] call agh_fnc_turnPlace: where in the rope state's animation, 0 to 1, a climber turned by
// turn degrees from facing the wall is, right positive, so their feet stay where they stand on the wall while the hips
// and the upper body turn (CLB-03); place is where an animation is now, or -1 as the state starts, and layout the
// agh_turns of the state place is in, the move's own when left out, so a walk goes on from another walk at the same
// step. An animation with the feet on the wall holds its pose at every turn the climber can make there
// (tools/anim_poses.py, docs/animations.md, "The turn on the wall"), laid out as the state's agh_turns says: 1, a
// still pose, a frame every AGH_TURN_FINE degrees, facing the wall first, to the limit on the right, then from the
// limit on the left back; 2, a walk, and 3, half a weapon switch, a row every AGH_TURN_ROW degrees in the same order,
// which plays on by itself within the row; 4, a walk facing the wall, its loop over and over, which plays on by itself
// (tools/anim_ahead.py). A row is kept until the climber is clearly nearer another's turn, a walk with rows goes back a
// loop once it has run past its row's loop, and one facing the wall once it has played AGH_AHEAD_LOOPS loops. Returns
// -1 for a state whose pose is the same at every turn.
#include "..\script_component.hpp"

params ["_move", "_turn", ["_place", -1], ["_layout", -1]];
if (isNil "agh_climb_turns") then { agh_climb_turns = createHashMap };
private _kind = agh_climb_turns getOrDefaultCall [_move, { getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _move >> "agh_turns") }, true];
if (_kind == 0) exitWith { -1 };
if (_layout < 0) then { _layout = _kind };
_turn = (_turn max -AGH_TURN_MAX) min AGH_TURN_MAX;
if (_kind == 1) exitWith {
    private _last = 2 * AGH_TURN_MAX / AGH_TURN_FINE + 1;
    (_turn / AGH_TURN_FINE + ([0, _last] select (_turn < 0))) / _last
};

private _rows = 2 * AGH_TURN_MAX / AGH_TURN_ROW + 1;
private _long = [AGH_WALK_ROW, AGH_SWITCH_ROW] select (_kind == 3);
private _last = _rows * _long - 1;
private _frame = (_place max 0 min 1) * _last;
// The step of a walk's loop the place is at, in either layout of a walk.
private _step = switch (_layout) do {
    case 4: { _frame mod AGH_WALK_LOOP };
    case 2: {
        private _s = _frame - (floor ((_frame + 0.001) / AGH_WALK_ROW)) * AGH_WALK_ROW;
        [_s, _s - AGH_WALK_LOOP] select (_s >= AGH_WALK_LOOP)
    };
    default { 0 };
};
if (_kind == 4) exitWith {
    if (_place < 0) exitWith { 0 };
    if (_layout == 4 && { _frame < AGH_AHEAD_LOOPS * AGH_WALK_LOOP }) exitWith { _frame / _last };
    _step / _last
};

private _row = floor ((_frame + 0.001) / _long);
private _in = _frame - _row * _long;
// The turn the row is for, and whether another row's is clearly nearer.
private _of = ([_row, _row - _rows] select (_row > _rows / 2)) * AGH_TURN_ROW;
if (_place < 0 || { _layout != _kind } || { abs (_turn - _of) > AGH_TURN_ROW * 0.55 }) then {
    _row = round (_turn / AGH_TURN_ROW);
    if (_row < 0) then { _row = _row + _rows };
};
if (_layout != _kind) then { _in = [0, _step] select (_place >= 0) };
if (_kind == 2 && { _in >= AGH_WALK_LOOP }) then { _in = _in - AGH_WALK_LOOP };
(_row * _long + _in) / _last
