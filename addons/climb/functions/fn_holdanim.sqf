// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, climbState] call agh_fnc_holdAnim, where the unit is local, each frame of a hold and on each change of
// climb state: plays the mod's own animation state (addons/anims, docs/animations.md) of the climb state and the
// weapon in hand, and returns its name. The climber hangs by the hip with both hands free of the rope, so the rifle
// or the sidearm stays up in their hands and works as standing still allows, holding on and moving alike (CLB-03,
// CLB-09). With their feet on the wall (agh_fnc_wallPose) they walk it, up, down and to the sides, at the pace they
// move at (CLB-01); otherwise they hang with their legs free. With the grapple gun in hand its motor climbs up and
// down, in states of the mod's own that neither drain nor recover stamina (GUN-07, the hold's "motor"): a pose of its
// own, sat in the harness with the legs round the rope, not a faster walk; drawing another weapon goes back to the hand
// climb. A slide holds the legs round the rope too, as a fast-roper does. Elsewhere the feet
// stay on the wall at every turn the climber can make there: each state starts, and stays, at
// the place in its animation for the climber's turn (agh_fnc_turnPlace, agh_fnc_turnPose). A change of state blends
// from a rope state; the first state, and a state the game has not reached within AGH_ANIM_SETTLE, is put at once.
// Every switch of the climber's own state goes through agh_fnc_holdSwitch, so other machines keep drawing them on the
// rope (MP-06).
// Each rope state the unit reaches is sent to every other machine (agh_fnc_animSend), as the game shows a remote
// unit only in states its own moves lead to.
#include "..\script_component.hpp"

params ["_unit", "_state"];

private _m = missionNamespace getVariable ["agh_climb_hold", createHashMap];
private _tail = switch ([_unit] call agh_fnc_weaponKind) do {
    case "rfl": { "_rfl" };
    case "pst": { "_pst" };
    default { "" };
};
private _still = "agh_rope" + (["_hold", _tail] select (_tail isNotEqualTo ""));
// A walk on the wall at the pace nearest the climber's: a loop of it is so much rope or wall, and the paces go up by
// a factor of the square root of two. The pace that plays is kept until another is clearly nearer.
// Facing the wall it plays the walk whose loop goes on by itself; turned from the wall more than half a row's turn, the
// walk with a row for each turn, which the climber's machine puts back each loop (agh_fnc_turnPose, MP-06).
private _now = animationState _unit;
private _turn = _m getOrDefault ["turn", 0];
private _walk = {
    params ["_move", "_speed", "_loop", ["_from", 0], ["_to", 9], ["_tail", _tail]];
    private _at = 6 + 2 * (log ((_speed / _loop) max 0.01) / log 2);
    private _i = _m getOrDefault ["pace", -1];
    if (_i < 0 || { abs (_at - _i) > 0.65 }) then { _i = round _at };
    _i = _from max _i min _to;
    _m set ["pace", _i];
    private _turned = abs _turn > AGH_TURN_ROW * ([0.55, 0.45] select ("_turned_" in _now));
    format ["agh_rope_%1%2%3_%4", _move, _tail, ["", "_turned"] select _turned, AGH_ANIM_PACES select _i]
};
private _motor = (_m getOrDefault ["motor", false]) && { _state in ["CLIMBING_UP", "CLIMBING_DOWN"] };
private _want = switch (true) do {
    case (_state isEqualTo "CLIMBING_OVER"): { ["agh_rope_over", "agh_rope_over_rfl"] select (_tail isEqualTo "_rfl") };
    case (_motor && { !(_m getOrDefault ["onWall", true]) }): { "agh_rope_swing_climb_gun" };
    case (_motor): { "agh_rope_motor" };
    case !(_m getOrDefault ["onWall", true]): {
        "agh_rope_swing" + (switch (_state) do {
            case "PUSHING_OFF";
            case "CLIMBING_UP";
            case "CLIMBING_DOWN";
            case "MOVING_SIDEWAYS": { "_climb" };
            case "SLIDING": { "_slide" };
            default { "" };
        }) + _tail
    };
    case (_state isEqualTo "PUSHING_OFF"): { "agh_rope_push" + _tail };
    case (_state isEqualTo "CLIMBING_UP"): { ["up", abs (_m get "lenRate"), AGH_ANIM_LOOP] call _walk };
    case (_state isEqualTo "CLIMBING_DOWN"): { ["down", abs (_m get "lenRate"), AGH_ANIM_LOOP] call _walk };
    case (_state isEqualTo "SLIDING"): { "agh_rope_slide" + _tail };
    case (_state isEqualTo "MOVING_SIDEWAYS"): {
        // The key held against gravity, where the walk ends, stands still to the side (CLB-11).
        private _out = _m get "out";
        private _along = (_m get "vel") vectorDotProduct [-(_out select 1), _out select 0, 0];
        if (abs _along < AGH_REST_SPEED) then { "agh_rope_side" + _tail } else {
            [["side_left", "side_right"] select (_along > 0), abs _along, AGH_ANIM_SIDE_LOOP, 2, 9] call _walk
        }
    };
    default { _still };
};

// The game plays a weapon switch on the ground in the gesture layer, as a standing state's move ("amov..."). A
// unit put in a rope state while it plays keeps that gesture's last state, which never ends and holds the
// trigger dead (M05-003); the rope's own switch plays in the mod's states, so a standing gesture on the rope is
// always such a leftover and is ended (CLB-03).
if ((gestureState _unit select [0, 4]) isEqualTo "amov") then { _unit switchGesture ["<none>"] };
// Where the state starts: at the climber's turn, and from one walk to another with the feet where they are.
private _kindNow = getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _now >> "agh_turns");
private _kindWant = getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _want >> "agh_turns");
private _start = {
    private _from = -1;
    if (_kindNow in [2, 4] && { _kindWant in [2, 4] }) then { _from = (getUnitMovesInfo _unit) select 0 };
    ([_want, _turn, _from, [-1, _kindNow] select (_from >= 0)] call agh_fnc_turnPlace) max 0
};
if ((_now select [0, 9]) isEqualTo "agh_rope_") then { [_unit, _now] call agh_fnc_animSend };
if (_now isEqualTo _want) exitWith {
    _unit setVariable ["agh_anim_want", [_want, time]];
    _m set ["poseTurn", [_unit, _turn] call agh_fnc_turnPose];
    _want
};
// The game's own weapon switch on the rope runs through the mod's switch states (CLB-03), holding still and moving;
// it is let run, and the climber's move plays on after it.
if (_now in ["agh_rope_rfl_pst", "agh_rope_rfl_pst_end", "agh_rope_pst_rfl", "agh_rope_pst_rfl_end"] && { _tail isNotEqualTo "" } && { _state isNotEqualTo "CLIMBING_OVER" }) exitWith {
    _unit setVariable ["agh_anim_want", ["", time]];
    _m set ["poseTurn", [_unit, _turn] call agh_fnc_turnPose];
    _want
};

(_unit getVariable ["agh_anim_want", ["", -1]]) params ["_asked", "_at"];
if (_asked isNotEqualTo _want) then {
    _unit setVariable ["agh_anim_want", [_want, time]];
    if ((_now select [0, 9]) isEqualTo "agh_rope_" && { _state isNotEqualTo "CLIMBING_OVER" }) then {
        // Between the rifle's states and the sidearm's the game's own way leads through the switch states (CLB-03). A
        // state that starts at the start of its animation, as every one does facing the wall, blends in as the game
        // plays it, which costs other machines nothing (MP-06); one that starts elsewhere in it is switched to.
        // A still pose's last frame comes round to its first: a climber a hair to the left of facing the wall is at it.
        // From one pace of the walk facing the wall to another the game goes on at the same step as it blends in.
        private _from = call _start;
        private _near = AGH_TURN_NEAR / (AGH_TURN_FINE * (2 * AGH_TURN_MAX / AGH_TURN_FINE + 1));
        if (_from < _near || { _from > 1 - _near } || { _kindNow == 4 && { _kindWant == 4 } } || { "_rfl" in _now && { "_pst" in _want } } || { "_pst" in _now && { "_rfl" in _want } }) then {
            _unit playMoveNow _want;
        } else {
            [_unit, [_want, _from, 0, false]] call agh_fnc_holdSwitch;
        };
    } else {
        // A state put at once is reached at once, and sent now: the climb over is put once and not looked at again.
        [_unit, [_want, call _start, 1, false]] call agh_fnc_holdSwitch;
        [_unit, _want] call agh_fnc_animSend;
    };
} else {
    if (time - _at > AGH_ANIM_SETTLE) then {
        _unit setVariable ["agh_anim_want", [_want, time]];
        [_unit, [_want, call _start, 1, false]] call agh_fnc_holdSwitch;
        [_unit, _want] call agh_fnc_animSend;
    };
};
_want
