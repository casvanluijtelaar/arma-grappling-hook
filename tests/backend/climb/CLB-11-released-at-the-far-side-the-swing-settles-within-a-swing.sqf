// @check CLB-11 Released at the far side of a walk along the face, the climber swings back under the top, past it by no more than a little and once at most, and holds still within 10 s
// @tags backend backend-m17 backend-climb CLB-11 CLB-14 US-066
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-11 and the feet's brake on the face (spec/04-functional-requirements.md, section 1), the user's look at US-076 of
// 2026-12-21: "if I move all the way to the side, and then let go of my keyboard, I just end up in the side to side
// occilation that does not seem to end ... A little swingback might be realistic but it should stop relatively quick".
// p1 hangs at rest on the long rope A with 8 m of rope above its hip, walks the wall right until gravity holds it, and
// releases the key. The walk keeps its reach: p1 stands at least 27 degrees off below the top. From the release on,
// each frame's hip across the face is recorded: p1 swings back under the top and past it by no more than 0.25 m, comes
// back over to the side it was walked to no more than once by more than 0.05 m, and slows to under 0.05 m/s for 1 s
// within 10 s, within 0.15 m of straight below the top.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face and hangs at rest with 8 m of rope above its hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 8] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [8, 0.1], "p1 hangs with 8 m of rope above its hip"] call skd_fnc_expect;
}] call skd_fnc_step;

["walked to the far side and released, p1 swings back and holds still within a swing", {
    private _r = ["p1", {
        params ["_u"];
        _u setStamina 60;
        private _out = agh_climb_hold get "out";
        private _across = vectorNormalized [-(_out select 1), _out select 0, 0];
        private _top = agh_climb_hold get "top";
        [_u, "right"] call agh_fnc_setSideInput;
        private _t = time;
        waitUntil { (time - _t > 4 && { abs ((agh_climb_hold get "vel") vectorDotProduct _across) < 0.02 }) || { time - _t > 25 } };
        private _hang = agh_climb_hold get "hang";
        private _side0 = (_hang vectorDiff _top) vectorDotProduct _across;
        private _ang = acos (((_hang vectorDiff _top) vectorDotProduct [0, 0, -1]) / ((_hang distance _top) max 0.01));
        [_u, "none"] call agh_fnc_setSideInput;
        bk_settleLog = [];
        bk_settleEh = addMissionEventHandler ["EachFrame", { bk_settleLog pushBack [time, agh_climb_hold get "hang"] }];
        private _t3 = time;
        private _slow = -1;
        waitUntil {
            private _v = vectorMagnitude (agh_climb_hold get "vel");
            if (_v < 0.05) then { if (_slow < 0) then { _slow = time } } else { _slow = -1 };
            (_slow >= 0 && { time - _slow >= 1 }) || { time - _t3 > 30 }
        };
        removeMissionEventHandler ["EachFrame", bk_settleEh];
        private _sides = bk_settleLog apply { ((_x select 1) vectorDiff _top) vectorDotProduct _across };
        // How far past below the top it swings, and how often it comes back over to the walked side after passing it.
        private _past = 0;
        { _past = _past max (-_x) } forEach _sides;
        private _backs = 0;
        private _wasPast = false;
        {
            if (_x < -0.05) then { _wasPast = true };
            if (_wasPast && { _x > 0.05 }) then { _backs = _backs + 1; _wasPast = false };
        } forEach _sides;
        private _side = ((agh_climb_hold get "hang") vectorDiff _top) vectorDotProduct _across;
        [round (_side0 * 100) / 100, round (_ang * 10) / 10, round (_past * 100) / 100, _backs, [time - _t3, _slow - _t3] select (_slow >= 0), round (_side * 100) / 100, count bk_settleLog]
    }, [_p1], 90] call skd_fnc_on;
    ["across the face when released, the angle off below the top then, the farthest past below the top, the swings back over to the walked side, s until it stays slow, across the face at rest, frames", _r] call skd_fnc_evidence;
    _r params ["_side0", "_ang", "_past", "_backs", "_rest", "_side"];
    [_ang, ">=", 27, "the walk keeps its reach, held by gravity at least 27 degrees off below the top"] call skd_fnc_expect;
    [_past, "<=", 0.25, "p1 swings past below the top by no more than 0.25 m"] call skd_fnc_expect;
    [_backs, "<=", 1, "p1 swings back over to the walked side no more than once"] call skd_fnc_expect;
    [_rest, "<=", 10, "within 10 s p1 slows to under 0.05 m/s and stays so for 1 s"] call skd_fnc_expect;
    [abs _side, "<=", 0.15, "p1 holds still within 0.15 m of straight below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
