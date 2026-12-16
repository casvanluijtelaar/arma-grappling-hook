// @check CLB-09 Climbing and sliding with the rifle or the sidearm in hand, the rifle stays slung on the climber's back
// @tags backend backend-m05 backend-anims CLB-09 CLB-03 US-008
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M05's G7 result "when climbing up the weapon moves from your chest to about a meter away floating besides
// you" (plan/milestones/m05.md). The game draws the rifle at the man's weapon proxy, which follows the
// weapon bone of the state played, whether the rifle is in hand or not; the sidearm the rope's moving states
// draw in its holster (showHandGun 0, docs/animations.md). p1 hangs on the long rope, first with the MX in
// hand, then with the P07, and climbs up, climbs down and slides in turn. From the hold through each move the
// rifle's proxy stays within 0.6 m of the chest (spine3); the measured greatest distances are the evidence.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;

// [unit, proxy, body point] call bk_moves, on p1: plays each move 2 s and returns, for each, the states seen
// and the greatest distance of the proxy from the body point.
["p1", { bk_moves = {
    params ["_u", "_proxy", "_point"];
    private _s = call skd_lib_backend_swing;
    private _out = [];
    {
        _x params ["_input", "_len"];
        [_u, _len] call (_s get "toLen");
        [_u, _input] call agh_fnc_setClimbInput;
        private _t = time;
        private _far = 0;
        private _seen = [];
        waitUntil {
            private _st = animationState _u;
            if !(_st in _seen) then { _seen pushBack _st };
            _far = _far max ((_u selectionPosition _proxy) distance (_u selectionPosition _point));
            time - _t > 2
        };
        [_u, "none"] call agh_fnc_setClimbInput;
        _out pushBack [_input, _seen, _far call (_s get "r")];
    } forEach [["up", 12], ["down", 8], ["slide", 8]];
    _out
}; true }] call skd_fnc_on;

["p1 gets on with the MX in hand", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_w"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _w] call (_k get "take")) exitWith { "not taken" };
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        "on"
    }, [_p1, _a, _kit select 0], 60] call skd_fnc_on;
    [_r, "==", "on", "p1 is on the rope with the MX"] call skd_fnc_expect;
}] call skd_fnc_step;

["with the MX in hand, climbing up, climbing down and sliding keep the rifle slung on the back", {
    private _r = ["p1", { [_this select 0, "proxy:\a3\characters_f\proxies\weapon.001", "spine3"] call bk_moves }, [_p1], 60] call skd_fnc_on;
    ["move, states, greatest metres from the chest", _r] call skd_fnc_evidence;
    { [_x select 2, "<=", 0.6, format ["%1: the rifle stays on the back", _x select 0]] call skd_fnc_expect } forEach _r;
}] call skd_fnc_step;

["with the P07 in hand, climbing up, climbing down and sliding keep the rifle slung on the back", {
    private _r = ["p1", {
        params ["_u", "_w"];
        private _k = call skd_lib_backend_weapons;
        if !([_u, _w] call (_k get "take")) exitWith { [] };
        [_u, "proxy:\a3\characters_f\proxies\weapon.001", "spine3"] call bk_moves
    }, [_p1, _kit select 1], 60] call skd_fnc_on;
    ["move, states, greatest metres from the chest", _r] call skd_fnc_evidence;
    [count _r, "==", 3, "the P07 is in hand and each move played"] call skd_fnc_expect;
    { [_x select 2, "<=", 0.6, format ["%1: the rifle stays on the back", _x select 0]] call skd_fnc_expect } forEach _r;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
