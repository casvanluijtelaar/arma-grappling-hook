// @check PERF-02 With 20 ropes up, what the climb runs in every frame on p1's machine, its swing with its keep-out and the look for what the body is in, takes under 0.3 ms a frame, and the swing with its keep-out alone too
// @tags acceptance acceptance-m06 PERF-02 PERF-05 CLB-14 US-065 M06-010
// @setups sp-cba
// @timeout 180
//
// PERF-02: a rope someone is on costs "per-frame script on the climber's machine for the climb, its
// swing and its keep-out (CLB-14) and its look for a top to step off onto at most twice a second
// (CLB-15), within the cost SPK-08 allows". SPK-08 (plan/implementation-plan.md) allows "the swing
// with its keep-out [...] under 0.3 ms a frame on the machine the checks run on" and the look 5 ms a
// look, and nothing else of the climb. PERF-05 has 20 ropes up. docs/climbing.md names what runs in
// each frame of a climb: agh_fnc_swingStep, the swing with its keep-out, and agh_fnc_bodyPass, which
// finds the objects the body is in.
// On the middle one of 20 ropes 0.5 m apart, first alone, then with the 19 others, p1 climbs up 6 s
// and down 5 s for each of the two functions, timed on p1's machine in each run of it
// (acceptance_m06, "time"). The clock moves in steps of about 1 ms, so only the mean over some 330
// frames is read, its error about 0.03 ms.
// 1. Each ran in every frame of the climb.
// 2. With 20 ropes the swing with its keep-out takes under 0.3 ms a frame.
// 3. With 20 ropes the two together take under 0.3 ms a frame. With one rope is in the evidence.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
[{ call ((call skd_lib_acceptance_m06) get "giveBack") }, [], "p1"] call skd_fnc_cleanup;

// (body) p1 on the rope _a at _x: for each function [ms a frame, runs a frame, frames].
private _read = {
    params ["_a", "_x"];
    [_a, _x] call ((call skd_lib_acceptance_m06) get "getOn");
    private _out = ["agh_fnc_swingStep", "agh_fnc_bodyPass"] apply {
        private _name = _x;
        private _ms = 0; private _runs = 0; private _frames = 0;
        {
            _x params ["_in", "_secs"];
            ["p1", { params ["_name", "_in"]; [_name] call ((call skd_lib_acceptance_m06) get "time"); acc_m06_times = []; acc_m06_from = [diag_frameNo, diag_tickTime]; [player, _in] call agh_fnc_setClimbInput; true }, [_name, _in]] call skd_fnc_on;
            ["p1", { diag_tickTime > (acc_m06_from select 1) + (_this select 0) }, format ["p1 climbs %1 for %2 s", _in, _secs], _secs + 15, [_secs]] call skd_fnc_waitUntil;
            private _r = ["p1", {
                private _f = diag_frameNo - (acc_m06_from select 0);
                private _s = 0;
                { _s = _s + (_x select 1) } forEach acc_m06_times;
                private _n = count acc_m06_times;
                call ((call skd_lib_acceptance_m06) get "giveBack");
                [player, "none"] call agh_fnc_setClimbInput;
                [_s, _n, _f]
            }] call skd_fnc_on;
            _ms = _ms + (_r select 0); _runs = _runs + (_r select 1); _frames = _frames + (_r select 2);
        } forEach [["up", 6], ["down", 5]];
        [_ms / _frames, _runs / _frames, _frames]
    };
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    _out
};

private _xs = _m6 get "XS";
private _x = _xs select 9;
private _a = ([_top, [_x]] call (_m6 get "ropes")) select 0;
private _one = [_a, _x] call _read;
[_top, _xs - [_x]] call (_m6 get "ropes");
[["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on, "==", 20, "20 ropes are up"] call skd_fnc_expect;
private _all = [_a, _x] call _read;
["one rope up, then 20: the swing with its keep-out, the look for what the body is in: [ms a frame, runs a frame, frames]", [_one, _all]] call skd_fnc_evidence;
{ [_x select 1, ">", 0.95, "it runs in every frame of the climb"] call skd_fnc_expect } forEach (_one + _all);
[(_all select 0) select 0, "<", 0.3, "the swing with its keep-out takes under 0.3 ms a frame among 20 ropes"] call skd_fnc_expect;
[((_all select 0) select 0) + ((_all select 1) select 0), "<", 0.3, "what the climb runs in every frame takes under 0.3 ms among 20 ropes"] call skd_fnc_expect;
