// @check PERF-02 With 20 ropes up at one place, a climber's look for a top to step off onto takes under 5 ms, at the rope's foot and up the face
// @tags backend backend-m06 backend-perf PERF-02 CLB-15 SPK-08
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's bar for the look (plan/implementation-plan.md), among PERF-05's 20 ropes (docs/climbing.md, "Climbing over and stepping off").
// Each ray of the look costs the engine more the more objects the ropes there are drawn with, and most at the rope's
// foot, where a look with a walk out from the floor beside the feet in each direction casts some 280 of them. 20 long
// ropes hang 0.25 m apart and p1 is on one. The look is timed over 20 calls in one go, as the game's clock reads 1 ms
// steps, at the foot and 4 m up; neither place has a top to find.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
private _scene = call (bk_rope get "scene");

private _ropes = [];
["20 long ropes go up along the lip, 0.25 m apart, and p1 gets on one of them", {
    _ropes = ["server", {
        params ["_topZ"];
        private _out = [];
        for "_i" from 0 to 19 do {
            _out pushBack ([[997.6 + _i * 0.25, 1038.76, _topZ], 180, agh_ropeLengthLong, "agh_placed_long", "placed"] call agh_fnc_ropeCreate);
        };
        _out
    }, [_scene get "topZ"]] call skd_fnc_on;
    ["p1", { count (agh_rope_list select { !isNull _x }) == 20 }, "p1 lists the 20 ropes", 30] call skd_fnc_waitUntil;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _on = ["p1", { params ["_a"]; [player, _a] call (call skd_lib_backend_swing get "getOn") }, [_ropes select 2], 30] call skd_fnc_on;
    [_on, "==", true, "p1 is on its rope"] call skd_fnc_expect;
}] call skd_fnc_step;

private _look = {
    private _found = [];
    private _ms = 0;
    isNil {
        private _t = diag_tickTime;
        for "_i" from 1 to 20 do { _found = [player] call agh_fnc_findStepTop };
        _ms = 1000 * (diag_tickTime - _t) / 20;
    };
    [_ms, _found select 0, ((getPosASL player) select 2) - (getTerrainHeightASL (getPosASL player))]
};

["at the rope's foot a look takes under 5 ms", {
    private _r = ["p1", _look] call skd_fnc_on;
    ["ms a look, whether it found a top, the feet above the ground", _r] call skd_fnc_evidence;
    [_r select 2, "<", 0.5, "p1 hangs at the rope's foot"] call skd_fnc_expect;
    [_r select 0, "<", 5, "ms a look at the foot, on average over 20"] call skd_fnc_expect;
    [_r select 1, "==", false, "open ground is no top to step off onto"] call skd_fnc_expect;
}] call skd_fnc_step;

["4 m up a look takes under 5 ms", {
    ["p1", { [player, (agh_climb_hold get "len") - 4] call (call skd_lib_backend_swing get "toLen") }, [], 40] call skd_fnc_on;
    private _r = ["p1", _look] call skd_fnc_on;
    ["ms a look, whether it found a top, the feet above the ground", _r] call skd_fnc_evidence;
    [_r select 2, ">", 3, "p1 hangs up the face"] call skd_fnc_expect;
    [_r select 0, "<", 5, "ms a look up the face, on average over 20"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go", {
    ["p1", {
        player call (call skd_lib_backend_rope get "keepAlive");
        [player] call agh_fnc_letGo;
        true
    }] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { player call (call skd_lib_backend_rope get "stopKeepAlive"); player call (call skd_lib_backend_rope get "heal") }] call skd_fnc_on;
}] call skd_fnc_step;
