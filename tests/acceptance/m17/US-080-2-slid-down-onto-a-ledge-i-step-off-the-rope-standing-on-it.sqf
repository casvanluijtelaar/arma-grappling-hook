// @check US-080-2 A climber who slides down onto a ledge the rope runs through stands on it off the rope, steady and not through it, and the rope hangs on free where it was
// @tags acceptance acceptance-m17 US-080 CLB-16 CLB-14 CLB-05 ROPE-01 M17-013
// @setups sp-cba
// @timeout 180
//
// US-080 criteria 2 (sliding onto a ledge) and 3, CLB-16. The ledge of US-080 (the M17 library's
// "ledge"), p1 sliding down from the top (agh_fnc_setClimbInput "slide", at the slide speed):
// 1. It is off the rope, OFF, before its feet are 2 m under the ledge's top.
// 2. Over 2 s from 1 s after: OFF, standing, on no rope, its feet within 0.1 m of the ledge's top
//    and never more than 0.05 m under it, moving less than 0.05 m.
// 3. The server has the rope free within 2 s, its anchor where it was, its length and bottom as
//    before.

private _m17 = call skd_lib_acceptance_m17;
([[], false, "slide"] call (_m17 get "ledge")) params ["_top", "_g", "_a", "_r", "_before"];

["p1 stands steady on the ledge, off the rope", {
    params ["_g"];
    private _m17 = call skd_lib_acceptance_m17;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = [2] call (_m17 get "steady");
    ["on the ledge: [climb state, stance, feet, most moved over 2 s, lowest feet, frames, rope]", _s] call skd_fnc_evidence;
    [_s select [0, 2], "==", ["OFF", "STAND"], "p1 stands on the ledge, off the rope"] call skd_fnc_expect;
    [_s select 6, "==", objNull, "p1 holds no rope"] call skd_fnc_expect;
    [abs (((_s select 2) select 2) - (_g + 8)), "<=", 0.1, "p1's feet are on the ledge's top"] call skd_fnc_expect;
    [_s select 4, ">=", _g + 8 - 0.05, "p1 does not sink into the ledge"] call skd_fnc_expect;
    [_s select 3, "<", 0.05, "p1 stands steady: no slide, no jitter"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;

["the rope hangs on free where it was", {
    params ["_a", "_before"];
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 2, [_a]] call skd_fnc_tryWaitUntil;
    private _now = [_a] call ((call skd_lib_acceptance_m17) get "ropeState");
    ["the rope [up, holder, length, bottom, anchor]: before p1 got on, now", [_before, _now]] call skd_fnc_evidence;
    [_now select [0, 3], "==", [true, objNull, _before select 2], "the rope is up, free and as long as before"] call skd_fnc_expect;
    [((_now select 3) distance (_before select 3)) < 0.1 && { ((_now select 4) distance (_before select 4)) < 0.01 }, "==", true, "the rope's anchor and bottom are where they were"] call skd_fnc_expect;
}, [_a, _before]] call skd_fnc_step;
