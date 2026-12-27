// @check CLB-03 On a wall the feet stay on it at every turn a climber can make, holding still and in every move, with the rifle, the sidearm and empty hands, and the turn rests at a limit on each side
// @tags backend backend-m05 backend-climb CLB-01 CLB-03 CLB-14 US-008 US-072
// @setups sp-cba
// @timeout 420

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-03, CLB-01 and CLB-14 (docs/climbing.md, "The turn on the wall"). p1 hangs at rest against the stack's face,
// with the MX in hand, then the P07, then nothing. It turns 30 degrees at a time to the right until the turn gives no
// more, and then to the left: the turn never passes 120 degrees, and a turn back is taken whole. At each turn, and
// climbing up and down and walking left and right at the limit and half way to it on both sides, the body the game
// draws is measured from the face (bodyRoom and feetOff, tests/_lib/backend_weapons.sqf): both balls of the feet are
// within 12 cm of it at rest, and within 16 cm one of them in every frame of a move and each of them in some, as a
// walk is made for every 10 degrees of the turn, no joint is more than
// 2 cm in it, the depth of a boot's tread, the rope is drawn within 5 cm of the hip, and the state is never one of the
// hanging legs. The walk takes its steps at the pace of the move. Pushed off and turned round to face away, p1 is
// turned back to the limit as its feet come to the wall, no faster than 240 degrees a second.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
// The middle of the 6 m wide face: a walk of 1.8 s at the sideways speed, 1.2 m/s, ends on the face to both sides.
private _top = (_scene get "onTopA") vectorAdd [2, 0, 0];
private _foot = (_scene get "belowA") vectorAdd [2, 0, 0];
private _a = ["p1", "agh_placed_long", _top, 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;

["p1 gets on with the MX in hand and hangs at rest with 10 m of rope above its hip", {
    ["p1", _foot, 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_w"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        // [unit, anchor, seconds] call bk_watch: over the seconds of game time, [the least room and its joint, the most
        // the nearer foot is off the face, the least each foot is, the most either is, the rope's furthest from the hip,
        // the states seen, the loops a second the walk took].
        bk_watch = {
            params ["_u", "_a", "_secs"];
            private _k = call skd_lib_backend_weapons;
            private _rope = call skd_lib_backend_rope;
            private _s = call skd_lib_backend_swing;
            private _least = [9, ""];
            private _near = 0;
            private _feet = [9, 9];
            private _most = 0;
            private _far = 0;
            private _seen = [];
            private _frames = 0;
            private _last = -1;
            private _at = -1;
            private _t = time;
            waitUntil {
                private _room = [_u] call (_k get "bodyRoom");
                if (_room select 0 < _least select 0) then { _least = _room };
                private _off = [_u] call (_k get "feetOff");
                _near = _near max selectMin _off;
                _most = _most max selectMax _off;
                _feet = [(_feet select 0) min (_off select 0), (_feet select 1) min (_off select 1)];
                _far = _far max ([getPosASLVisual _u vectorAdd [0, 0, 1], _a getVariable ["agh_ropeDrawn", []]] call (_rope get "distLine"));
                private _st = animationState _u;
                _seen pushBackUnique _st;
                // The frame in its row of 16, where a loop is 12.
                private _in = (((getUnitMovesInfo _u) select 0) * 399) mod 16;
                if (_last >= 0) then {
                    private _d = (_in - _last + 24) mod 12;
                    if (_d < 6) then { _frames = _frames + _d };
                };
                _last = _in;
                time - _t > _secs
            };
            [(_least select 0) call (_s get "r"), _least select 1, _near call (_s get "r"), _feet apply { _x call (_s get "r") }, _most call (_s get "r"),
                _far call (_s get "r3"), _seen, (_frames / 12 / (time - _t)) call (_s get "r")]
        };
        if !([_u, _w] call (_k get "take")) exitWith { "not taken" };
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u, 10] call (_s get "toLen");
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        "on"
    }, [_p1, _a, _kit select 0], 60] call skd_fnc_on;
    [_r, "==", "on", "p1 is on the rope with the MX"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    _x params ["_name", "_weapon"];
    [format ["with %1, p1 turns to the limit on both sides, its feet on the wall", _name], {
        private _r = ["p1", {
            params ["_u", "_a", "_weapon"];
            private _s = call skd_lib_backend_swing;
            if (_weapon isEqualTo "") then { _u action ["SwitchWeapon", _u, _u, -1] } else { _u selectWeapon _weapon };
            private _t = diag_tickTime;
            waitUntil { currentWeapon _u isEqualTo _weapon || { diag_tickTime - _t > 10 } };
            [1.5] call (_s get "waitGame");
            private _rows = [];
            private _backs = [];
            {
                private _way = _x;
                for "_i" from 0 to 6 do {
                    private _turn = if (_i > 0) then { [_u, 30 * _way] call agh_fnc_ropeTurn } else { agh_climb_hold get "turn" };
                    [0.5] call (_s get "waitGame");
                    _rows pushBack ([_turn call (_s get "r")] + ([_u, _a, 0.3] call bk_watch));
                };
                private _at = agh_climb_hold get "turn";
                _backs pushBack (([_u, -30 * _way] call agh_fnc_ropeTurn) - _at);
                [_u, -(agh_climb_hold get "turn")] call agh_fnc_ropeTurn;
            } forEach [1, -1];
            [currentWeapon _u, _rows, _backs, _u getVariable ["agh_climbState", ""]]
        }, [_p1, _a, _weapon], 90] call skd_fnc_on;
        ["weapon, each turn with the least room and its joint, feet off the face, the rope off the hip, states; the turns back, climb state", _r] call skd_fnc_evidence;
        _r params ["_held", "_rows", "_backs", "_state"];
        [_held, "==", _weapon, format ["p1 holds %1", _name]] call skd_fnc_expect;
        [selectMax (_rows apply { abs (_x select 0) }), "<=", 120, "no turn passes the limit"] call skd_fnc_expect;
        [selectMax (_rows apply { _x select 0 }), ">", 115, "p1 turns to the limit on the right"] call skd_fnc_expect;
        [selectMin (_rows apply { _x select 0 }), "<", -115, "p1 turns to the limit on the left"] call skd_fnc_expect;
        [_backs select 0, "~=", [-30, 0.01], "a turn back from the right limit is taken whole"] call skd_fnc_expect;
        [_backs select 1, "~=", [30, 0.01], "a turn back from the left limit is taken whole"] call skd_fnc_expect;
        [selectMin (_rows apply { _x select 1 }), ">=", -0.02, "no part of the drawn body is in the face at any turn"] call skd_fnc_expect;
        [selectMax (_rows apply { _x select 5 }), "<=", 0.12, "both feet are on the wall at every turn"] call skd_fnc_expect;
        [selectMax (_rows apply { _x select 6 }), "<", 0.05, "the rope is drawn at the hip throughout"] call skd_fnc_expect;
        [_rows findIf { (_x select 7) findIf { "swing" in _x } >= 0 }, "==", -1, "the legs never hang"] call skd_fnc_expect;
        [_state, "in", ["HOLDING", "AT_END"], "p1 still holds on"] call skd_fnc_expect;
    }] call skd_fnc_step;

    [format ["with %1, p1 climbs and walks the wall turned, its feet on it", _name], {
        private _r = ["p1", {
            params ["_u", "_a"];
            private _s = call skd_lib_backend_swing;
            private _out = [];
            {
                [_u, 10] call (_s get "toLen");
                [_u, _x - (agh_climb_hold get "turn")] call agh_fnc_ropeTurn;
                {
                    private _side = _x in ["left", "right"];
                    if (_side) then { [_u, _x] call agh_fnc_setSideInput } else { [_u, _x] call agh_fnc_setClimbInput };
                    [0.6] call (_s get "waitGame");
                    private _row = [_u, _a, 1.2] call bk_watch;
                    private _out2 = agh_climb_hold get "out";
                    private _speed = [abs (agh_climb_hold get "lenRate"), abs ((agh_climb_hold get "vel") vectorDotProduct [-(_out2 select 1), _out2 select 0, 0])] select _side;
                    [_u, "none"] call agh_fnc_setClimbInput;
                    [_u, "none"] call agh_fnc_setSideInput;
                    _out pushBack ([(agh_climb_hold get "turn") call (_s get "r"), _x, _speed call (_s get "r")] + _row);
                } forEach ["up", "down", "left", "right"];
            } forEach [60, 118, -60, -118];
            [_u, -(agh_climb_hold get "turn")] call agh_fnc_ropeTurn;
            _out
        }, [_p1, _a], 150] call skd_fnc_on;
        ["turn, move, speed, the least room and its joint, the nearer foot's most off the face, each foot's least, the most, the rope off the hip, states, loops a second", _r] call skd_fnc_evidence;
        {
            _x params ["_turn", "_move", "_speed", "_room", "_joint", "_near", "_feet", "_most", "_far", "_seen", "_loops"];
            private _what = format ["%1 turned %2", _move, round _turn];
            [_room, ">=", -0.02, format ["%1: no part of the drawn body is in the face", _what]] call skd_fnc_expect;
            [_near, "<=", 0.16, format ["%1: a foot is on the wall throughout", _what]] call skd_fnc_expect;
            [selectMax _feet, "<=", 0.16, format ["%1: both feet step on the wall", _what]] call skd_fnc_expect;
            [_far, "<", 0.05, format ["%1: the rope is drawn at the hip", _what]] call skd_fnc_expect;
            [_seen findIf { "swing" in _x }, "==", -1, format ["%1: the legs never hang", _what]] call skd_fnc_expect;
            if (_move in ["up", "down"]) then {
                [_loops * 0.6, "~=", [_speed, _speed * 0.3], format ["%1: the steps keep the pace of the climb", _what]] call skd_fnc_expect;
            };
        } forEach _r;
    }] call skd_fnc_step;
} forEach [["the MX", _kit select 0], ["the P07", _kit select 1], ["nothing in hand", ""]];

["pushed off and turned to face away, p1 is turned back to the limit as its feet come to the wall", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, 10] call (_s get "toLen");
        [_u] call agh_fnc_pushOff;
        private _t = diag_tickTime;
        waitUntil { (agh_climb_hold get "turnMax") == 180 || { diag_tickTime - _t > 5 } };
        private _turned = [_u, 170] call agh_fnc_ropeTurn;
        private _fast = 0;
        private _last = _turned;
        private _at = diag_frameNo;
        private _hung = false;
        _t = diag_tickTime;
        waitUntil {
            if (diag_frameNo > _at) then {
                private _now = agh_climb_hold get "turn";
                if (diag_frameNo == _at + 1 && { diag_deltaTime > 0 }) then { _fast = _fast max (abs (_now - _last) / diag_deltaTime) };
                _last = _now;
                _at = diag_frameNo;
                _hung = _hung || { "swing" in animationState _u };
            };
            (abs _last <= 120.01 && { (agh_climb_hold get "atRest") } && { agh_climb_hold get "onWall" }) || { diag_tickTime - _t > 40 }
        };
        [_turned call (_s get "r"), _last call (_s get "r"), _fast call (_s get "r"), _hung, agh_climb_hold get "onWall", animationState _u]
    }, [_p1], 90] call skd_fnc_on;
    ["turn off the wall, turn at the end, the fastest it was turned back in degrees a second, legs hung, feet on the wall, state", _r] call skd_fnc_evidence;
    _r params ["_turned", "_end", "_fast", "_hung", "_on", "_state"];
    [_turned, "~=", [170, 0.1], "off the wall p1 turns past the limit"] call skd_fnc_expect;
    [_hung, "==", true, "turned away off the wall the legs hang"] call skd_fnc_expect;
    [_end, "~=", [120, 0.1], "p1 is turned back to the limit, the shorter way"] call skd_fnc_expect;
    [_fast, "<=", 300, "nothing snaps round"] call skd_fnc_expect;
    [_on, "==", true, "p1's feet are on the wall"] call skd_fnc_expect;
    ["swing" in _state, "==", false, "the legs no more hang"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _top, 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
