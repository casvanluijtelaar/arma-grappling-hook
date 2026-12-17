// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [move, turn, place] call agh_fnc_turnPlace: where in the rope state's animation, 0 to 1, a climber turned by turn
// degrees from facing the wall is, right positive, so their feet stay where they stand on the wall while the hips
// and the upper body turn (CLB-03); place is where the animation is now, or -1 as the state starts. An animation
// with the feet on the wall holds its pose at every turn the climber can make there (tools/anim_poses.py,
// docs/animations.md, "The turn on the wall"), laid out as the state's agh_turns says: 1, a still pose, a frame every
// AGH_TURN_FINE degrees, facing the wall first, to the limit on the right, then from the limit on the left back;
// 2, a walk, and 3, half a weapon switch, a row every AGH_TURN_ROW degrees in the same order, which plays on by
// itself within the row. It stays in its row until the climber is clearly nearer another's turn, and a walk goes back
// a loop once it has run past its row's loop. Returns -1 for a state whose pose is the same at every turn.
#include "..\script_component.hpp"

params ["_move", "_turn", ["_place", -1]];
if (isNil "agh_climb_turns") then { agh_climb_turns = createHashMap };
private _kind = agh_climb_turns getOrDefaultCall [_move, { getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _move >> "agh_turns") }, true];
if (_kind == 0) exitWith { -1 };
_turn = (_turn max -AGH_TURN_MAX) min AGH_TURN_MAX;
if (_kind == 1) exitWith {
    private _last = 2 * AGH_TURN_MAX / AGH_TURN_FINE + 1;
    (_turn / AGH_TURN_FINE + ([0, _last] select (_turn < 0))) / _last
};

private _rows = 2 * AGH_TURN_MAX / AGH_TURN_ROW + 1;
private _long = [AGH_WALK_ROW, AGH_SWITCH_ROW] select (_kind == 3);
private _last = _rows * _long - 1;
private _at = _place max 0 min 1;
private _frame = _at * _last;
private _row = floor ((_frame + 0.001) / _long);
private _in = _frame - _row * _long;
// The turn the row is for, and whether another row's is clearly nearer.
private _of = ([_row, _row - _rows] select (_row > _rows / 2)) * AGH_TURN_ROW;
if (_place < 0 || { abs (_turn - _of) > AGH_TURN_ROW * 0.55 }) then {
    _row = round (_turn / AGH_TURN_ROW);
    if (_row < 0) then { _row = _row + _rows };
};
if (_kind == 2 && { _in >= AGH_WALK_LOOP }) then { _in = _in - AGH_WALK_LOOP };
(_row * _long + _in) / _last
