// @check PERF-02 With 20 ropes up at one place, a climber's look for a top to step off onto takes under 5 ms, at every edge drop, at the rope's foot and up the face, with and without tops beside it
// @tags backend backend-m06 backend-perf PERF-02 CLB-15 SPK-08 M06-004 M06-012
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's bar for the look (plan/implementation-plan.md), among PERF-05's 20 ropes (docs/climbing.md, "Climbing over and stepping off").
// Each ray of the look costs the engine more the more objects the ropes there are drawn with. 20 long ropes hang 0.25 m
// apart and p1 is on one, at the foot, 0.6 m up and 3 m up, with nothing beside the rope, with a 1 m cube to the right
// whose top is in reach, and with low kerbs on both sides, whose tops have no drop. At each edge drop, over the
// setting's whole range, p1's machine looks on from where its last look stopped, as in a climb, until it has looked every
// way or found a top. Each of those looks is timed over 10 calls in one go, as the game's clock reads 1 ms steps,
// in five rounds over all the drops, and the median of a drop's slowest look counts: the machine runs a third slower for some
// 0.3 s now and then, which falls in one round, where a cost of the look is in all.
// The tops found are the ones a look at every way finds, so no look is short by leaving one out.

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

// [heights above the ground of the feet, what stands beside the rope: [name, cubes [right, ahead, top above the feet's
// lowest place], whether a drop finds a top there]].
private _cases = [
    [0, [["nothing", [], []], ["a cube", [[1.2, -0.5, 1], [1.2, 0.5, 1]], [0.5, 0.8, 1]], ["kerbs", [[1.2, -0.5, 0.3], [1.2, 0.5, 0.3], [-1.2, -0.5, 0.3], [-1.2, 0.5, 0.3]], []]]],
    [0.6, [["nothing", [], []], ["a cube", [[1.2, -0.5, 1], [1.2, 0.5, 1]], [0.5, 0.8, 1]], ["kerbs", [[1.2, -0.5, 0.3], [1.2, 0.5, 0.3], [-1.2, -0.5, 0.3], [-1.2, 0.5, 0.3]], []]]],
    [3, [["nothing", [], []], ["a cube", [[1.2, -0.5, 3.6], [1.2, 0.5, 3.6]], [0.5, 0.8, 1, 1.5, 3]]]]
];
["p1", { bk_drop = agh_edgeDrop; true }] call skd_fnc_on;
[{ if (!isNil "bk_drop") then { agh_edgeDrop = bk_drop; bk_drop = nil } }, [], "p1"] call skd_fnc_cleanup;
{
    _x params ["_up", "_beside"];
    [format ["%1 m up every look takes under 5 ms, whatever the edge drop and whatever stands beside the rope", _up], {
        if (_up > 0) then {
            ["p1", { params ["_up"]; [player, (agh_climb_hold get "lenMax") - _up] call (call skd_lib_backend_swing get "toLen") }, [_up], 40] call skd_fnc_on;
        };
        private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
        {
            _x params ["_name", "_cubes", "_finds"];
            private _made = _cubes apply {
                _x params ["_right", "_ahead", "_top"];
                private _at = [(_feet select 0) + _right, (_feet select 1) + _ahead, (_scene get "ground") + _top - 1];
                private _cube = ["Land_VR_Shape_01_cube_1m_F", _at, 0] call skd_fnc_create;
                _cube enableSimulationGlobal false;
                _cube setPosASL _at;
                [_cube, _at]
            };
            ["p1", {
                params ["_made"];
                _made findIf { _x params ["_cube", "_at"]; isNull _cube || { (getPosASL _cube) distance _at > 0.05 } } == -1
            }, "p1 has what stands beside the rope", 20, [_made]] call skd_fnc_waitUntil;
            private _read = ["p1", {
                private _drops = [0.5, 0.8, 1, 1.5, 3, 5];
                private _slowest = _drops apply { [] };
                private _last = _drops apply { [] };
                for "_sweep" from 1 to 5 do {
                    {
                        private _n = _forEachIndex;
                        isNil {
                            agh_edgeDrop = _x;
                            private _worst = 0;
                            private _from = 0;
                            private _looks = 0;
                            private _found = false;
                            while { _looks == 0 || { !_found && { _from > 0 } && { _looks < 8 } } } do {
                                private _r = [];
                                private _t = diag_tickTime;
                                for "_i" from 1 to 10 do { _r = [player, _from] call agh_fnc_findStepTop };
                                _worst = _worst max (100 * (diag_tickTime - _t));
                                _looks = _looks + 1;
                                _found = _r select 0;
                                _from = _r param [3, 0];
                            };
                            (_slowest select _n) pushBack _worst;
                            _last set [_n, [_looks, _found, ([player] call agh_fnc_findStepTop) select 0]];
                            agh_edgeDrop = bk_drop;
                        };
                        uiSleep 0.03;
                    } forEach _drops;
                };
                _drops apply {
                    private _n = _drops find _x;
                    private _ms = _slowest select _n;
                    _ms sort true;
                    [_x, _ms select 2] + (_last select _n)
                }
            }, [], 60] call skd_fnc_on;
            [format ["%1 beside: the drop, the slowest look's ms, the looks, a top found by them, by a look at every way", _name], _read] call skd_fnc_evidence;
            {
                _x params ["_drop", "_ms", "_looks", "_found", "_whole"];
                private _what = format ["%1 m up, %2 beside, a drop of %3 m", _up, _name, _drop];
                [_ms, "<", 5, _what + ": ms of the slowest look"] call skd_fnc_expect;
                [_looks, "<", 8, _what + ": looks until every way is looked at"] call skd_fnc_expect;
                [_whole, "==", _drop in _finds, _what + ": whether a look at every way finds the top"] call skd_fnc_expect;
                [_found, "==", _whole, _what + ": the looks one after another find the same"] call skd_fnc_expect;
            } forEach _read;
            { deleteVehicle (_x select 0) } forEach _made;
            ["p1", { params ["_made"]; _made findIf { !isNull (_x select 0) } == -1 }, "p1 has them gone", 20, [_made]] call skd_fnc_waitUntil;
        } forEach _beside;
    }] call skd_fnc_step;
} forEach _cases;

["p1 lets go", {
    ["p1", {
        player call (call skd_lib_backend_rope get "keepAlive");
        [player] call agh_fnc_letGo;
        true
    }] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { player call (call skd_lib_backend_rope get "stopKeepAlive"); player call (call skd_lib_backend_rope get "heal") }] call skd_fnc_on;
}] call skd_fnc_step;
