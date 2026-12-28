// @check PERF-02 With 20 ropes up at one place, a frame of a climb's swing, its keep-out and its look for what the body is in takes under 0.3 ms
// @tags backend backend-m06 backend-perf PERF-02 CLB-14 SPK-08 M06-010
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's bar covers the swing with its keep-out and the look for what the body is in together (PERF-02,
// plan/implementation-plan.md; docs/climbing.md, "What a climb costs in a frame"). 20 long ropes hang 0.25 m apart and p1 holds still on
// one. The frames of a climb 5 m up and down again at the climb speed, 60 a second, are run in one go on a copy of the
// hold, as the game's clock reads in steps of up to 1 ms, with the two functions timed apart.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
private _scene = call (bk_rope get "scene");

private _ropes = [];
["20 long ropes go up along the lip, 0.25 m apart, and p1 gets on one of them and holds still 7 m up", {
    _ropes = ["server", {
        params ["_topZ"];
        private _out = [];
        for "_i" from 0 to 19 do {
            _out pushBack ([[997.6 + _i * 0.25, 1038.76, _topZ], 180, agh_ropeLengthLong, "agh_placed_long", "placed"] call (call skd_lib_backend_rope get "put"));
        };
        _out
    }, [_scene get "topZ"]] call skd_fnc_on;
    ["p1", { count (agh_rope_list select { !isNull _x }) == 20 }, "p1 lists the 20 ropes", 30] call skd_fnc_waitUntil;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _on = ["p1", { params ["_a"]; [player, _a] call (call skd_lib_backend_swing get "getOn") }, [_ropes select 2], 30] call skd_fnc_on;
    [_on, "==", true, "p1 is on its rope"] call skd_fnc_expect;
    ["p1", { [player, (agh_climb_hold get "len") - 7] call (call skd_lib_backend_swing get "toLen") }, [], 40] call skd_fnc_on;
}] call skd_fnc_step;

["a frame of the climb's swing, keep-out and look for what the body is in takes under 0.3 ms", {
    private _r = ["p1", {
        private _swing = 0;
        private _pass = 0;
        private _frames = 0;
        private _went = 0;
        isNil {
            // A copy of the hold: the climber stays where they hang.
            private _m = createHashMap;
            { _m set [_x, _y] } forEach agh_climb_hold;
            _m set ["passed", []];
            _m deleteAt "passLook";
            private _dt = 1 / 60;
            private _from = _m get "len";
            {
                _m set ["lenRate", _x * agh_speedUp];
                for "_i" from 1 to round (5 / (agh_speedUp * _dt)) do {
                    private _t = diag_tickTime;
                    [_m, _dt] call agh_fnc_swingStep;
                    private _u = diag_tickTime;
                    [_m, (_m get "hang") vectorAdd [0, 0, -1]] call agh_fnc_bodyPass;
                    _pass = _pass + diag_tickTime - _u;
                    _swing = _swing + _u - _t;
                    _frames = _frames + 1;
                };
                _went = _went max abs ((_m get "len") - _from);
            } forEach [-1, 1];
        };
        [1000 * _swing / _frames, 1000 * _pass / _frames, _frames, _went]
    }] call skd_fnc_on;
    ["ms a frame the swing with its keep-out, ms a frame the look for what the body is in, frames, metres climbed", _r] call skd_fnc_evidence;
    [_r select 3, ">", 4.5, "the frames climb 5 m of the rope"] call skd_fnc_expect;
    [(_r select 0) + (_r select 1), "<", 0.3, "ms a frame of the climb, on average"] call skd_fnc_expect;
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
