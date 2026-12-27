// @check PERF-06 Over 20 placements side by side, the server takes under 5 ms on average to put up a placed hook's rope
// @tags acceptance acceptance-m06 US-065 PERF-06 PLC-01
// @setups sp-cba dedicated-hc-cba
// @timeout 90
//
// PERF-06: "a placement under 5 ms on average". On M17's scene "wall", a face 9 m high, p1 puts
// up 20 long ropes along the lip, 0.5 m apart, one after the other (acceptance_m06, "ropes"), so
// the last are placed among 19. The server's agh_fnc_srvPlace (spec/07-tech-stack.md, section
// 6.5) is timed where it runs, the whole of it, the rope put up among it (acceptance_m06, "time").
// The mean is held, PERF-06's target; the single readings are in the evidence.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
private _top = (call ((call skd_lib_acceptance_m17) get "wall")) select 0;
private _mean = { private _s = 0; { _s = _s + _x } forEach _this; _s / ((count _this) max 1) };

["placements", {
    params ["_top", "_mean"];
    ["server", { ["agh_fnc_srvPlace"] call ((call skd_lib_acceptance_m06) get "time") }] call skd_fnc_on;
    [_top] call ((call skd_lib_acceptance_m06) get "ropes");
    private _ms = ["server", { acc_m06_times apply { _x select 1 } }] call skd_fnc_on;
    ["placements, in order: ms; the mean ms", [_ms, _ms call _mean]] call skd_fnc_evidence;
    [count _ms, ">=", 20, "20 placements were timed"] call skd_fnc_expect;
    [_ms call _mean, "<", 5, "a placement takes the server under 5 ms on average"] call skd_fnc_expect;
}, [_top, _mean]] call skd_fnc_step;
