// @check US-057 On a dedicated server the server and the headless client draw a climber who turns on the wall where they hang, and stopped where they stop
// @tags backend backend-m06 backend-climb US-057 MP-06 CLB-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-057 2 and MP-06 for a climber whose pose the climber's own machine puts as they turn on the wall (CLB-03;
// docs/animations.md, "What other machines see of a put"): each put reaches the other machines with the engine's next
// update, from which they draw the climber falling until the update after, and at rest that update never comes
// unless the put sends for it. p1 climbs 3 m up the long rope A and comes to rest; turns 60 degrees to the right and
// back, 3 degrees a frame; turns 60 degrees right again and climbs 1 m up so turned, which puts its walk back a loop
// each loop; and comes to rest. The server and the headless client record every frame where they draw p1's unit:
// turning at rest it never goes more than 0.12 m below where it rests, climbing turned it never goes back down more
// than 0.12 m from the highest it reached, and each time p1 is at rest each draws it within 0.1 m of where p1's own
// machine has it within 3 s, and still within 0.1 m a second on.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
{ [{ call (call skd_lib_backend_rope get "watchStop") }, [], _x] call skd_fnc_cleanup } forEach ["server", "hc1"];

// [what] call _rest: each of the server and the headless client draws p1 within 0.1 m of where p1's machine has it
// within 3 s, and a second on.
private _rest = {
    params ["_what"];
    private _own = ["p1", { getPosASL player }] call skd_fnc_on;
    {
        private _m = _x;
        [_m, { ((getPosASLVisual (_this select 0)) distance (_this select 1)) < 0.1 }, format ["%1 draws p1 where p1 is, %2", _m, _what], 3, [_p1, _own]] call skd_fnc_waitUntil;
        private _far = [_m, {
            params ["_u", "_own"];
            private _t = diag_tickTime;
            private _far = 0;
            waitUntil { _far = _far max ((getPosASLVisual _u) distance _own); diag_tickTime - _t > 1 };
            _far
        }, [_p1, _own], 10] call skd_fnc_on;
        [_far, "<", 0.1, format ["%1 still draws p1 where p1 is a second on, %2", _m, _what]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
};
// [what] call _seen: how each watcher drew p1 since watchStart: no more than 0.12 m back down from the highest.
private _seen = {
    params ["_what"];
    {
        private _log = [_x, { call (call skd_lib_backend_rope get "watchStop") }] call skd_fnc_on;
        private _j = [_log, true] call (bk_rope get "watchJumps");
        [format ["%1, %2 sees: longest frame step, back down, frames", _what, _x], _j] call skd_fnc_evidence;
        [_j select 1, "<=", 0.12, format ["%1, %2 never draws p1 more than 0.12 m back down", _what, _x]] call skd_fnc_expect;
        [_j select 2, ">=", 30, format ["%1, %2 recorded it", _what, _x]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
};
private _watch = {
    { [_x, { _this call (call skd_lib_backend_rope get "watchStart") }, [_p1]] call skd_fnc_on } forEach ["server", "hc1"];
};
["p1 gets on from the foot of the face and climbs 3 m up", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", {
        // [unit, turn] call bk_turnTo: turns p1 on the rope to the turn, 3 degrees a frame; returns the turn reached.
        bk_turnTo = {
            params ["_u", "_to"];
            private _t = diag_tickTime;
            waitUntil {
                private _now = agh_climb_hold getOrDefault ["turn", 0];
                if (abs (_to - _now) > 1) then { [_u, (3 min abs (_to - _now)) * ([-1, 1] select (_to > _now))] call agh_fnc_ropeTurn };
                abs (_to - (agh_climb_hold getOrDefault ["turn", 0])) <= 1 || { diag_tickTime - _t > 20 }
            };
            agh_climb_hold getOrDefault ["turn", 0]
        };
        _this call agh_fnc_getOn;
        true
    }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" && { agh_climb_hold get "atRest" } }, "p1 hangs at rest", 15] call skd_fnc_waitUntil;
    ["p1", { [player, "up", 3, 25] call (call skd_lib_backend_rope get "climb") }, [], 30] call skd_fnc_on;
    ["p1", { agh_climb_hold get "atRest" }, "p1 is at rest after the climb", 15] call skd_fnc_waitUntil;
    ["at rest after the climb"] call _rest;
}] call skd_fnc_step;

["p1 turns 60 degrees to the right and back at rest", {
    call _watch;
    private _r = ["p1", {
        params ["_u"];
        [[_u, 60] call bk_turnTo, [_u, 0] call bk_turnTo]
    }, [_p1], 30] call skd_fnc_on;
    ["p1's turn at the right and back", _r] call skd_fnc_evidence;
    [_r select 0, ">=", 59, "p1 turned 60 degrees to the right"] call skd_fnc_expect;
    ["p1", { agh_climb_hold get "atRest" }, "p1 is at rest after the turn", 15] call skd_fnc_waitUntil;
    ["at rest after the turn"] call _rest;
    ["turning at rest"] call _seen;
}] call skd_fnc_step;

["p1 turns 60 degrees to the right and climbs 1 m up so turned", {
    ["p1", { [_this select 0, 60] call bk_turnTo }, [_p1], 30] call skd_fnc_on;
    ["p1", { agh_climb_hold get "atRest" }, "p1 is at rest turned", 15] call skd_fnc_waitUntil;
    ["at rest turned"] call _rest;
    call _watch;
    private _climb = ["p1", {
        private _seen = [];
        private _eh = addMissionEventHandler ["EachFrame", { (missionNamespace getVariable ["bk_turnStates", []]) pushBackUnique animationState player }];
        bk_turnStates = [];
        private _r = [player, "up", 1, 25] call (call skd_lib_backend_rope get "climb");
        removeMissionEventHandler ["EachFrame", _eh];
        [_r, bk_turnStates]
    }, [], 30] call skd_fnc_on;
    ["the climb turned and the states it played", _climb] call skd_fnc_evidence;
    [((_climb select 1) findIf { "_turned_" in _x }) >= 0, "==", true, "p1 climbed in a walk turned from the wall"] call skd_fnc_expect;
    ["p1", { agh_climb_hold get "atRest" }, "p1 is at rest after the climb turned", 15] call skd_fnc_waitUntil;
    ["at rest after the climb turned"] call _rest;
    ["climbing turned"] call _seen;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
