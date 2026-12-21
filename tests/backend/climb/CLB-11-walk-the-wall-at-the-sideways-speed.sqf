// @check CLB-11 With a soldier's load, walking the wall runs at the sideways speed slowed by load, on average and at most
// @tags backend backend-m04 backend-climb CLB-11 CLB-04 US-066 M02-005
// @setups sp-cba sp-cba-ace dedicated-hc-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-11 and CLB-04, US-066 1, finding M02-005. p1, with the load it starts with, gets on the long rope A from
// the foot of the stack's face and hangs at rest with 6 m of rope above its hip. It walks the wall to the
// right. Its hip's speed along the face, from the start of the walk until it is 80 % of the way to where
// gravity holds it, 30 degrees off below the top, is within 10 % of agh_speedSide slowed by load on average,
// and over any 1 s no more than that and 5 %. Once at rest, its sideways speed under 0.02 m/s for 1.5 s, past any swing
// beyond the rest and back, it hangs within 3 degrees of 30.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face and hangs at rest with 6 m of rope above its hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above its hip"] call skd_fnc_expect;
}] call skd_fnc_step;

["walking the wall runs at the sideways speed slowed by load", {
    private _r = ["p1", {
        params ["_u"];
        _u setStamina 60;
        private _out = agh_climb_hold get "out";
        private _right = [-(_out select 1), _out select 0, 0];
        private _top = agh_climb_hold get "top";
        private _h0 = agh_climb_hold get "hang";
        private _want = agh_speedSide * (((1 - agh_loadSlowdown * load _u) max agh_loadFloor) min 1);
        bk_walkLog = [];
        bk_walkEh = addMissionEventHandler ["EachFrame", { bk_walkLog pushBack [time, agh_climb_hold get "hang"] }];
        [_u, "right"] call agh_fnc_setSideInput;
        private _t = time;
        // At rest: the speed to the side stays under 0.02 m/s for 1.5 s, past any swing beyond the rest and back.
        private _quiet = time;
        waitUntil {
            if (abs ((agh_climb_hold get "vel") vectorDotProduct _right) >= 0.02) then { _quiet = time };
            (time - _t > 4 && { time - _quiet > 1.5 }) || { time - _t > 25 }
        };
        removeMissionEventHandler ["EachFrame", bk_walkEh];
        [_u, "none"] call agh_fnc_setSideInput;
        private _end = (bk_walkLog select -1) select 1;
        private _far = (_end vectorDiff _h0) vectorDotProduct _right;
        private _ang = acos ((((_end vectorDiff _top) vectorDotProduct [0, 0, -1])) / ((_end distance _top) max 0.01));
        // The average from the start of the walk to 80 % of the way.
        private _i80 = bk_walkLog findIf { (((_x select 1) vectorDiff _h0) vectorDotProduct _right) >= 0.8 * _far };
        (bk_walkLog select _i80) params ["_t80", "_h80"];
        private _avg = (((_h80 vectorDiff _h0) vectorDotProduct _right) / ((_t80 - ((bk_walkLog select 0) select 0)) max 0.01));
        // The fastest over any 1 s.
        private _fast = 0;
        private _j = 0;
        {
            _x params ["_ti", "_hi"];
            while { _j < count bk_walkLog - 1 && { ((bk_walkLog select (_j + 1)) select 0) <= _ti - 1 } } do { _j = _j + 1 };
            (bk_walkLog select _j) params ["_tj", "_hj"];
            if (_ti - _tj >= 0.9) then { _fast = _fast max ((((_hi vectorDiff _hj) vectorDotProduct _right)) / (_ti - _tj)) };
        } forEach bk_walkLog;
        [_want, round (_avg * 1000) / 1000, round (_fast * 1000) / 1000, round (_far * 100) / 100, round (_ang * 10) / 10, load _u, count bk_walkLog]
    }, [_p1], 60] call skd_fnc_on;
    ["the sideways speed slowed by load, the average to 80 % of the way, the fastest over 1 s, the way to the side, the angle off below the top, the load, frames", _r] call skd_fnc_evidence;
    _r params ["_want", "_avg", "_fast", "_far", "_ang"];
    [_avg, "~=", [_want, _want * 0.1], "p1 walks at the sideways speed slowed by load on average"] call skd_fnc_expect;
    [_fast, "<=", _want * 1.05, "p1 walks no faster than the sideways speed slowed by load over any 1 s"] call skd_fnc_expect;
    [_ang, "~=", [30, 3], "p1 stops about 30 degrees off below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
