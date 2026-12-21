// @check US-080-2 A climber who climbs down onto a ledge the rope runs through stands on it off the rope, steady and not through it, the rope hangs on free where it was, nothing holds them back as they walk along it, and "Get on rope" at the face's foot puts them on it again
// @tags acceptance acceptance-m17 US-080 CLB-16 CLB-07 CLB-14 ROPE-01 PR-02 M17-013
// @setups sp-cba
// @timeout 240
//
// US-080 criteria 2 (climbing down onto a ledge) and 3, CLB-16 ("off the rope, OFF, as at the
// rope's foot ... The rope stays where it was, its anchor, length and bottom as before, free for
// anyone to get on (PR-02) ... the climber who left it gets on again as anyone does, from the
// face's foot below it or from the top"). The ledge of US-080 (the M17 library's "ledge": five
// 1 m cubes against M00's face under the long placed rope, their tops 8 m above the ground), p1
// with the gun in hand climbing down onto it from the top:
// 1. It is off the rope, OFF, before its feet are 2 m under the ledge's top.
// 2. Over 2 s from 1 s after: OFF, standing, on no rope, its feet within 0.1 m of the ledge's top
//    and never more than 0.05 m under it, moving less than 0.05 m (no slide, no jitter).
// 3. The server has the rope free within 2 s, its anchor where it was, its length and bottom as
//    before.
// 4. p1 walks east along the ledge by the game's movement: it covers 1.5 m within 6 s, OFF in every
//    frame, its feet on the ledge's top.
// 5. At the foot of the face p1 chooses "Get on rope" in the scroll menu: it is on the rope again.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a", "_r", "_before"];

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

["nothing holds p1 back as it walks along the ledge", {
    params ["_g"];
    private _m17 = call skd_lib_acceptance_m17;
    private _x1 = ["p1", { (getPosASL player) select 0 }] call skd_fnc_on;
    private _w = [90, { ((getPosASL player) select 0) >= (_this select 0) + 1.5 }, 6, [_x1]] call (_m17 get "walkUntil");
    _w params ["_ok", "_log"];
    private _states = _log apply { _x select 2 };
    private _low = selectMin (_log apply { (_x select 1) select 2 });
    ["the walk: [covered 1.5 m, states seen, lowest feet, last row]", [_ok, _states arrayIntersect _states, _low, _log param [count _log - 1, []]]] call skd_fnc_evidence;
    [_ok, "==", true, "p1 walks 1.5 m along the ledge, nothing holding it back"] call skd_fnc_expect;
    [_states arrayIntersect _states, "==", ["OFF"], "p1 stays off the rope as it walks"] call skd_fnc_expect;
    [_low, ">=", _g + 8 - 0.05, "p1 walks on the ledge's top"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;

["Get on rope at the face's foot puts p1 on the rope again", {
    params ["_a"];
    ["p1"] call ((call skd_lib_acceptance_m03) get "getOnFoot");
    private _on = ["p1", { player getVariable ["agh_onRope", objNull] }] call skd_fnc_on;
    [_on, "==", _a, "p1 is on the rope it left"] call skd_fnc_expect;
}, [_a]] call skd_fnc_step;
