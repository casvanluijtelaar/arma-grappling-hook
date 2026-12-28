// @check CLB-03 On a wall the feet stay on it in every frame of a turn at 90, 180 and 360 degrees a second, holding still and climbing
// @tags backend backend-climb CLB-03 US-008 M06-016
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-03 and US-008 criterion 2 while the climber turns (docs/animations.md, "The turn on the wall"). p1 hangs against
// the middle of the stack's face with the MX in hand and turns 100 degrees to the right and back and 100 to the left and
// back, a little in each frame. In every frame p1's machine draws (Draw3D), the balls of the feet and the joints of the
// drawn body are measured from the face (feetOff and bodyRoom, tests/_lib/backend_weapons.sqf), with the turn and the
// turn the pose in the animation is for, so a foot off the wall can be told from a pose that is late. Holding still, both
// feet stay within 0.16 m of the face and no part of the body is more than 3 cm in it. A walk has a pose every 10 degrees
// and goes to the next one 5.5 degrees on, so climbing, one foot stays within 0.2 m, and the body no more than 6 cm in,
// what it reaches round the joint of a foot, so no joint is in the wall.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _top = (_scene get "onTopA") vectorAdd [2, 0, 0];
private _foot = (_scene get "belowA") vectorAdd [2, 0, 0];
private _a = ["p1", "agh_placed_long", _top, 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
[{ if (!isNil "bk_turnEh") then { removeMissionEventHandler ["Draw3D", bk_turnEh]; bk_turnEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["p1 gets on with the MX in hand and hangs at rest with 10 m of rope above its hip", {
    ["p1", _foot, 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_w"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        // [unit, degrees a second] call bk_turnLog: turns the unit 100 degrees to each side and back at the speed, and
        // returns each drawn frame: [turn, the turn of the pose, left foot off, right foot off, room, the joint, the state,
        // the place in it in frames of a walk].
        bk_turnLog = {
            params ["_u", "_speed"];
            bk_turnRows = [];
            bk_turnUnit = _u;
            bk_turnEh = addMissionEventHandler ["Draw3D", {
                private _k = call skd_lib_backend_weapons;
                private _stills = 2 * 120 / 5 + 1;
                private _move = animationState bk_turnUnit;
                private _place = (getUnitMovesInfo bk_turnUnit) select 0;
                private _pose = switch (getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _move >> "agh_turns")) do {
                    case 1: { private _at = _place * _stills; ([_at, _at - _stills] select (_at > _stills / 2)) * 5 };
                    case 2: { private _row = floor ((_place * 399 + 0.001) / 16); ([_row, _row - 25] select (_row > 12)) * 10 };
                    default { 0 };
                };
                bk_turnRows pushBack ([agh_climb_hold get "turn", _pose] + ([bk_turnUnit] call (_k get "feetOff")) + ([bk_turnUnit] call (_k get "bodyRoom")) + [_move, _place * 399]);
            }];
            private _t = diag_tickTime;
            {
                private _to = _x;
                private _frame = diag_frameNo;
                waitUntil {
                    private _off = _to - (agh_climb_hold get "turn");
                    if (diag_frameNo > _frame) then {
                        _frame = diag_frameNo;
                        private _step = (_speed * diag_deltaTime) min abs _off;
                        [_u, [_step, -_step] select (_off < 0)] call agh_fnc_ropeTurn;
                    };
                    abs (_to - (agh_climb_hold get "turn")) < 0.01 || { diag_tickTime - _t > 30 }
                };
            } forEach [100, 0, -100, 0];
            removeMissionEventHandler ["Draw3D", bk_turnEh];
            bk_turnEh = nil;
            bk_turnRows
        };
        if !([_u, _w] call (_k get "take")) exitWith { "not taken" };
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u, 10] call (_s get "toLen");
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        [1.5] call (_s get "waitGame");
        "on"
    }, [_p1, _a, _kit select 0], 60] call skd_fnc_on;
    [_r, "==", "on", "p1 is on the rope with the MX"] call skd_fnc_expect;
}] call skd_fnc_step;

private _found = [];
{
    private _climbs = _x;
    private _doing = ["holding still", "climbing"] select _climbs;
    {
        private _speed = _x;
        [format ["%1, p1 turns at %2 degrees a second", _doing, _speed], {
            private _rows = ["p1", {
                params ["_u", "_speed", "_climbs"];
                private _s = call skd_lib_backend_swing;
                [_u, 10] call (_s get "toLen");
                if (_climbs) then { [_u, "down"] call agh_fnc_setClimbInput; [0.6] call (_s get "waitGame") };
                private _rows = [_u, _speed] call bk_turnLog;
                [_u, "none"] call agh_fnc_setClimbInput;
                _rows apply { _x apply { if (_x isEqualType 0) then { round (_x * 1000) / 1000 } else { _x } } }
            }, [_p1, _speed, _climbs], 90] call skd_fnc_on;
            private _nearest = _rows apply { [(_x select 2) max (_x select 3), (_x select 2) min (_x select 3)] select _climbs };
            private _late = _rows apply { abs ((_x select 0) - (_x select 1)) };
            ["frames, the furthest foot off the face, the least room, the latest pose in degrees", [count _rows, selectMax _nearest, selectMin (_rows apply { _x select 4 }), selectMax _late]] call skd_fnc_evidence;
            private _bad = [];
            private _bars = [[0.16, -0.03], [0.2, -0.06]] select _climbs;
            {
                if (_nearest select _forEachIndex > _bars select 0 || { (_x select 4) < _bars select 1 }) then {
                    { _bad pushBackUnique _x } forEach [(_forEachIndex - 1) max 0, _forEachIndex, (_forEachIndex + 1) min (count _rows - 1)];
                };
            } forEach _rows;
            ["the frames off the wall or in it, one more to each side: frame, turn, pose's turn, left, right, room, joint, state, place", (_bad select [0, 60]) apply { [_x] + (_rows select _x) }] call skd_fnc_evidence;
            _found pushBack ([format ["%1 at %2 degrees a second", _doing, _speed], count _rows, selectMax _nearest, selectMin (_rows apply { _x select 4 })] + _bars);
        }] call skd_fnc_step;
    } forEach [90, 180, 360];
} forEach [false, true];

["the feet stayed on the wall in every frame of each turn", {
    {
        _x params ["_what", "_frames", "_off", "_room", "_offMost", "_roomLeast"];
        [_frames, ">=", 20, format ["%1: the turn was drawn in enough frames to tell", _what]] call skd_fnc_expect;
        [_off, "<=", _offMost, format ["%1: the feet stay on the wall in every frame", _what]] call skd_fnc_expect;
        [_room, ">=", _roomLeast, format ["%1: no part of the body goes into the wall", _what]] call skd_fnc_expect;
    } forEach _found;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _top, 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
