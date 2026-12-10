// @check US-057 On a dedicated server the server and the headless client see a climber climb up without jumps and stop where the climber stops
// @tags backend backend-m03 backend-climb US-057 MP-06 PERF-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-057 1 and 2 and MP-06 for the machines this machine runs (docs/multiplayer.md, "What a watcher
// sees"). p1 gets on the long rope A from the foot of the face and climbs 2 m up at the climb-up speed,
// then holds. The server and the headless client each record, every frame, where they draw p1's unit: no
// move from one frame to the next is longer than 0.25 m, and the unit never goes back down more than
// 0.05 m on the way up; once p1 is at rest, each draws p1 within 0.1 m of where p1's own machine has it.
// The same seen by a second player, and by one who joined late, is backend/climb/US-057-late-joiner-sees-
// a-smooth-climb (DEF-07); how it looks is the user's, in G7.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
{ [{ call (call skd_lib_backend_rope get "watchStop") }, [], _x] call skd_fnc_cleanup } forEach ["server", "hc1"];

["p1 gets on from the foot of the face", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" && { agh_climb_hold get "atRest" } }, "p1 hangs at rest", 15] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 climbs 2 m up and holds; the server and the headless client see it smoothly and stop where p1 stops", {
    { [_x, { _this call (call skd_lib_backend_rope get "watchStart") }, [_p1]] call skd_fnc_on } forEach ["server", "hc1"];
    private _climb = ["p1", { [player, "up", 2, 25] call (call skd_lib_backend_rope get "climb") }, [], 30] call skd_fnc_on;
    ["climb", _climb] call skd_fnc_evidence;
    ["p1", { agh_climb_hold get "atRest" }, "p1 is at rest after the climb", 15] call skd_fnc_waitUntil;
    private _own = ["p1", { getPosASL player }] call skd_fnc_on;
    {
        private _m = _x;
        [_m, { ((getPosASLVisual (_this select 0)) distance (_this select 1)) < 0.1 }, format ["%1 draws p1 where p1 stops", _m], 5, [_p1, _own]] call skd_fnc_waitUntil;
        private _log = [_m, { call (call skd_lib_backend_rope get "watchStop") }] call skd_fnc_on;
        private _j = [_log, true] call (bk_rope get "watchJumps");
        [format ["%1 sees: longest frame step, back down, frames", _m], _j] call skd_fnc_evidence;
        [_j select 0, "<=", 0.25, format ["%1 sees no jump", _m]] call skd_fnc_expect;
        [_j select 1, "<=", 0.05, format ["%1 sees no move back down", _m]] call skd_fnc_expect;
        [_j select 2, ">=", 50, format ["%1 recorded the climb", _m]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
