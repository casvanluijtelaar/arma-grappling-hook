// @check PERF-02 With 20 ropes up, a climb adds to p1's every frame no more over the same climb beside no other rope than one held rope's 1.30 ms, and its look for a top to step off onto takes under 5 ms a look
// @tags acceptance acceptance-m06 PERF-02 PERF-05 CLB-15 US-065 M06-004
// @setups sp-cba
// @timeout 240
//
// PERF-02 allows the climber's machine, "within the cost SPK-08 allows", the climb, its swing and
// its keep-out each frame and a look for a top to step off onto at most twice a second, and a held
// rope's drawing 1.30 ms a frame, a "cost [that] holds however many ropes hang beside it". SPK-08
// (plan/implementation-plan.md) allows "the look for a top to step off under 5 ms a look, the
// budget of a placement scan (PERF-06)".
// Every frame is held 18 ms (acceptance_m06, "meter"). At the foot of a rope in the middle of M00's
// face p1 stands 8 s, gets on and climbs up 8 s; first with that rope alone up, then with 19 more
// beside it, 0.5 m apart. A frame's own work shows in the mean of the middle three quarters of the
// frames, which leaves out the frames of the looks; what runs twice a second shows in the 16 longest
// frames of the 8 s (acceptance_m06, "spread").
// 1. That mean of the climb, less that mean standing: with 20 ropes at most 1.30 ms more than with
//    one. The medians are in the evidence and are not held: each is a whole step of the clock, about
//    1 ms, and four of them read a difference of 1.1 ms as 0, 1 or 2.
// 2. The look itself, agh_fnc_findStepTop (docs/climbing.md, "Step off"), timed on p1's machine in
//    each run of it while p1 climbs (acceptance_m06, "time"): it ran at most twice a second, and
//    its mean among 20 ropes is under 5 ms. The climb's longest frames are in the evidence.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");

[{ call ((call skd_lib_acceptance_m06) get "giveBack") }, [], "p1"] call skd_fnc_cleanup;

// (body) p1 at the foot of the rope _a, at _x: [the frames standing, climbing ("spread"), m climbed,
// the looks for a top, ms each].
private _read = {
    params ["_a", "_x"];
    private _m6 = call skd_lib_acceptance_m06;
    private _span = {
        params ["_secs"];
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 s of frames pass", _secs], _secs + 15, [_t, _secs]] call skd_fnc_waitUntil;
        ["p1", { _this call ((call skd_lib_acceptance_m06) get "spread") }, [_t, _t + _secs, 2 * _secs]] call skd_fnc_on
    };
    ["p1", [_x, 123.5, getTerrainHeightASL [_x, 123.5]], 0] call skd_fnc_place;
    ["p1", { [0.018] call ((call skd_lib_acceptance_m06) get "meter") }] call skd_fnc_on;
    private _stand = [8] call _span;
    [_a, _x] call (_m6 get "getOn");
    private _z0 = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", { ["agh_fnc_findStepTop"] call ((call skd_lib_acceptance_m06) get "time"); acc_m06_times = []; [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _climb = [8] call _span;
    private _z1 = ["p1", { [player, "none"] call agh_fnc_setClimbInput; (getPosASL player) select 2 }] call skd_fnc_on;
    private _looks = ["p1", { private _l = acc_m06_times apply { _x select 1 }; call ((call skd_lib_acceptance_m06) get "giveBack"); _l }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m06) get "meterStop"); [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    [_stand, _climb, _z1 - _z0, _looks]
};

private _xs = _m6 get "XS";
private _x = _xs select 9;
private _a = ([_top, [_x]] call (_m6 get "ropes")) select 0;
private _one = [_a, _x] call _read;
[_top, _xs - [_x]] call (_m6 get "ropes");
[["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on, "==", 20, "20 ropes are up"] call skd_fnc_expect;
private _all = [_a, _x] call _read;
private _add = { ((_this select 1) select 5) - ((_this select 0) select 5) };
private _median = { ((_this select 1) select 0) - ((_this select 0) select 0) };
private _look = { private _s = 0; { _s = _s + _x } forEach (_this select 3); _s / ((count (_this select 3)) max 1) };
["one rope up, then 20: [standing, climbing: [median ms, mean of the 16 longest ms, longest ms, frames, the 12 longest ms, mean of the middle frames ms]], m climbed, the looks for a top in the climb, ms", [_one, _all]] call skd_fnc_evidence;
["with one rope, with 20: what the climb adds to the mean of the middle frames, ms, to the median, ms; the mean look for a top, ms", [[_one call _add, _one call _median, _one call _look], [_all call _add, _all call _median, _all call _look]]] call skd_fnc_evidence;
[_one select 2, ">", 1, "p1 climbs with one rope up"] call skd_fnc_expect;
[abs ((_all select 2) - (_one select 2)), "<", 0.3 * (_one select 2), "p1 climbs as far in the same time among 20 ropes"] call skd_fnc_expect;
[(_all call _add) - (_one call _add), "<", 1.3, "19 ropes beside it add under 1.30 ms to each frame of a climb"] call skd_fnc_expect;
{ [count (_x select 3), "in", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18], "the look ran, at most twice a second"] call skd_fnc_expect } forEach [_one, _all];
[_one call _look, "<", 5, "the look for a top to step off onto takes under 5 ms with one rope up"] call skd_fnc_expect;
[_all call _look, "<", 5, "the look for a top to step off onto takes under 5 ms among 20 ropes"] call skd_fnc_expect;
