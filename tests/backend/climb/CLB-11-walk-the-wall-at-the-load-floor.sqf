// @check CLB-11 With a load past the floor, walking the wall runs no faster than the sideways speed slowed to agh_loadFloor
// @tags backend backend-m03 backend-climb CLB-11 CLB-04 US-066 M02-004
// @setups sp-cba sp-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-11 and CLB-04, US-066 1, finding M02-004. With the load slowdown multiplier at 1, which a soldier's load can take
// past the floor (at the default 0.5 it takes a load of 1.4), p1 gets on the long rope A from the foot of the stack's
// face, climbs to 8 m of rope above the hip and is loaded past the floor (1 - load below agh_loadFloor). p1
// walks the wall to the right for 3.5 s; over the last 3 s, its hip's speed along the face, each 0.5 s
// apart, is never more than agh_speedSide times agh_loadFloor and 10 %, and on average within 25 % of it.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
[{ if (!isNull player) then { clearAllItemsFromBackpack player; removeVest player } }, [], "p1"] call skd_fnc_cleanup;
// The climber's own machine reads the setting, as CLB-01's test sets the climb speeds.
private _slowdown = ["p1", { agh_loadSlowdown }] call skd_fnc_on;
["p1", { agh_loadSlowdown = 1; true }] call skd_fnc_on;
[{ agh_loadSlowdown = _this select 0 }, [_slowdown], "p1"] call skd_fnc_cleanup;

["p1 gets on from the foot of the face, climbs to 8 m of rope above the hip and is loaded past the floor", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [-1, 0] };
        private _len = [_u, 8] call (_s get "toLen");
        _u addBackpack "B_Carryall_khk";
        for "_i" from 1 to 60 do { _u addItemToBackpack "30Rnd_65x39_caseless_mag" };
        _u addVest "V_PlateCarrierGL_rgr";
        [_len, load _u]
    }, [_p1, _a], 60] call skd_fnc_on;
    ["length above the hip, load", _r] call skd_fnc_evidence;
    [_r select 0, "~=", [8, 0.1], "p1 hangs with 8 m of rope above the hip"] call skd_fnc_expect;
    [1 - (_r select 1), "<", agh_loadFloor, "p1's load puts it past the floor"] call skd_fnc_expect;
}] call skd_fnc_step;

["walking the wall runs no faster than the floor's speed", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        _u setStamina 60;
        private _right = agh_climb_hold get "out";
        _right = [-(_right select 1), _right select 0, 0];
        [_u, "right"] call agh_fnc_setSideInput;
        [0.5] call (_s get "waitGame");
        private _at = [[time, agh_climb_hold get "hang"]];
        for "_i" from 1 to 6 do {
            [0.5] call (_s get "waitGame");
            _at pushBack [time, agh_climb_hold get "hang"];
        };
        [_u, "none"] call agh_fnc_setSideInput;
        private _speeds = [];
        for "_i" from 1 to 6 do {
            (_at select (_i - 1)) params ["_t0", "_h0"];
            (_at select _i) params ["_t1", "_h1"];
            _speeds pushBack ((((_h1 vectorDiff _h0) vectorDotProduct _right) / ((_t1 - _t0) max 0.01)) call (_s get "r3"));
        };
        (_at select 0) params ["_tA", "_hA"];
        (_at select 6) params ["_tB", "_hB"];
        [_speeds, ((((_hB vectorDiff _hA) vectorDotProduct _right) / ((_tB - _tA) max 0.01)) call (_s get "r3")), _u getVariable ["agh_climbState", ""]]
    }, [_p1], 60] call skd_fnc_on;
    private _floor = agh_speedSide * agh_loadFloor;
    ["speeds along the face each 0.5 s, the average, the state after", _r] call skd_fnc_evidence;
    [selectMax (_r select 0), "<=", _floor * 1.1, "walking the wall runs no faster than the floor's speed"] call skd_fnc_expect;
    [_r select 1, "~=", [_floor, _floor * 0.25], "walking the wall runs at about the floor's speed"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { clearAllItemsFromBackpack player; removeVest player; _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
