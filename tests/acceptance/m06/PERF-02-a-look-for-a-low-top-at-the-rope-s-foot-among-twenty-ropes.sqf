// @check PERF-02 With 20 ropes up and the edge drop set to 0.5 m, the look for a top to step off onto takes under 5 ms a look at the rope's foot, with a low top in reach and with none
// @tags acceptance acceptance-m06 PERF-02 PERF-05 CLB-15 CFG-01 US-065 M06-004 M06-011
// @setups sp-cba
// @timeout 180
//
// PERF-02 allows the climber's machine its look for a top "within the cost SPK-08 allows", which is
// "under 5 ms a look, the budget of a placement scan (PERF-06)", at any value an admin may set. At
// the default drop of 1.5 m no top is in reach from the foot and the look ends at once
// (docs/climbing.md, "Climbing over and stepping off"); at 0.5 m it goes on across the floor.
// PERF-02-a-climb-among-twenty-ropes-costs-what-it-costs-beside-none holds the default.
// p1 holds still at the foot of the middle one of 20 ropes 0.5 m apart at M00's face. In 8 s its
// machine times agh_fnc_findStepTop, 10 times in each look for a finer reading than the clock's
// steps of about 1 ms (acceptance_m06, "time"; the function answers and changes nothing):
// 1. at the default drop, for the evidence and held to the same 5 ms;
// 2. at 0.5 m, nothing beside the rope: the look finds nothing;
// 3. at 0.5 m, with 1 m cubes 0.7 m to p1's right: climb over is offered.
// In each the mean is under 5 ms a look, and the look ran, at most twice a second.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
private _old = ["server", { agh_edgeDrop }] call skd_fnc_on;
[{ ["agh_edgeDrop", _this select 0, 0, "server", false] call CBA_settings_fnc_set }, [_old], "server"] call skd_fnc_cleanup;
[{ call ((call skd_lib_acceptance_m06) get "giveBack") }, [], "p1"] call skd_fnc_cleanup;
private _top = call ((call skd_lib_acceptance_m00) get "scene");
private _xs = _m6 get "XS";
private _x = _xs select 9;
private _a = ([_top, [_x]] call (_m6 get "ropes")) select 0;
[_top, _xs - [_x]] call (_m6 get "ropes");
[["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on, "==", 20, "20 ropes are up"] call skd_fnc_expect;

// (body) p1 holds at the foot 8 s with the drop _drop: [the looks, ms each; climb over offered].
private _read = {
    params ["_a", "_x", "_drop"];
    ["server", { ["agh_edgeDrop", _this select 0, 0, "server", false] call CBA_settings_fnc_set; true }, [_drop]] call skd_fnc_on;
    ["p1", { agh_edgeDrop }, "==", _drop, format ["p1 has the edge drop of %1 m", _drop], 5] call skd_fnc_expectOn;
    [_a, _x] call ((call skd_lib_acceptance_m06) get "getOn");
    private _t = ["p1", { ["agh_fnc_findStepTop", 10] call ((call skd_lib_acceptance_m06) get "time"); acc_m06_times = []; diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 8 }, "8 s of looks pass", 20, [_t]] call skd_fnc_waitUntil;
    private _out = ["p1", {
        private _l = acc_m06_times apply { _x select 1 };
        call ((call skd_lib_acceptance_m06) get "giveBack");
        [_l, ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered")]
    }] call skd_fnc_on;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    _out
};
private _default = [_a, _x, 1.5] call _read;
private _bare = [_a, _x, 0.5] call _read;
private _ground = ["p1", { getTerrainHeightASL [100, 124] }] call skd_fnc_on;
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _ground]] call ((call skd_lib_acceptance_m02) get "make") } forEach [_x + 1.2, _x + 2.2];
private _low = [_a, _x, 0.5] call _read;

private _all = [["at the default drop", _default, false], ["at 0.5 m with nothing beside the rope", _bare, false], ["at 0.5 m with a low top beside the rope", _low, true]];
private _mean = { private _s = 0; { _s = _s + _x } forEach _this; _s / ((count _this) max 1) };
["[where, mean ms a look, [looks, ms each], climb over offered]", _all apply { [_x select 0, ((_x select 1) select 0) call _mean, (_x select 1) select 0, (_x select 1) select 1] }] call skd_fnc_evidence;
{
    _x params ["_where", "_r", "_offered"];
    [_r select 1, "==", _offered, format ["%1: climb over is offered only beside the low top", _where]] call skd_fnc_expect;
    [count (_r select 0), "in", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18], format ["%1: the look ran, at most twice a second", _where]] call skd_fnc_expect;
} forEach _all;
{ [((_x select 1) select 0) call _mean, "<", 5, format ["%1: the look for a top takes under 5 ms among 20 ropes", _x select 0]] call skd_fnc_expect } forEach _all;
