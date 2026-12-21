// @check US-080-1 Walking the wall toward a balcony beside the rope, the swing puts the climber's feet on its floor: they stand on it off the rope, steady and not through the floor, the rope hangs on free where it was, and nothing holds them back as they walk away along it
// @tags acceptance acceptance-m17 US-080 CLB-16 CLB-11 CLB-14 ROPE-01 PR-02 M17-013
// @setups sp-cba
// @timeout 240
//
// US-080 criteria 1 and 3, CLB-16, and section 1 of spec/04, "Ground under the feet". p1 hangs at
// rest on the long placed rope of M00's 18 m face with about 10 m of rope above its hip, its feet
// against the face. Beside it to the east, its right as it faces the face, three 1 m cubes stand
// against the face as a balcony, their near side 0.8 m east of p1, their top 0.02 m under p1's feet:
// walking the wall raises the feet as the swing goes out (CLB-14), so they pass over the floor
// within the 0.1 m of ground under the feet, and never meet the balcony's side. The walk is a force
// on the swing (CLB-11), so walking onto the balcony is the swing of criterion 1
// (tests/acceptance/docs/m17-suite.md, "The balcony beside the rope").
// 1. p1 holds move right (agh_moveRight): within 8 s it is off the rope, OFF.
// 2. Over 2 s from 1 s after: OFF, standing, on no rope, its feet within 0.1 m of the balcony's top
//    and never more than 0.05 m under it, over the balcony, and moving less than 0.05 m (no slide,
//    no jitter).
// 3. The server has the rope free within 2 s, its anchor where it was, its length and bottom as
//    before.
// 4. p1 walks on east along the balcony by the game's movement: it covers 1 m within 5 s, OFF in
//    every frame of it, and its feet stay on the balcony's top.

private _m17 = call skd_lib_acceptance_m17;
private _m0 = call skd_lib_acceptance_m00;
[] call (_m17 get "begin");
private _top = call (_m0 get "scene");
private _g = _top - 18;
private _a = [_top] call (_m0 get "putUp");
private _before = [_a] call (_m17 get "ropeState");
[_top] call (_m0 get "getOnTop");
[_g + 7, "down"] call ((call skd_lib_acceptance_m02) get "holdAt");
private _rest = ["p1", { [getPosASL player, [_this select 0] call ((call skd_lib_acceptance_m17) get "reach"), player getVariable ["agh_climbState", "OFF"]] }, [_a]] call skd_fnc_on;
["p1 at rest beside the balcony: [feet, rope above the hip, climb state]", _rest] call skd_fnc_evidence;
(_rest select 0) params ["_x0", "", "_z0"];
private _floor = _z0 - 0.02;
{ ["Land_VR_Shape_01_cube_1m_F", [_x0 + 1.3 + _x, 124.25, _floor - 1]] call ((call skd_lib_acceptance_m02) get "make") } forEach [0, 1, 2];

["walking the wall onto the balcony takes p1 off the rope", {
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    private _off = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 is off the rope on the balcony", 8] call skd_fnc_tryWaitUntil;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player] }] call skd_fnc_on;
    ["after the walk: [off within 8 s, [climb state, feet]]", [_off, _r]] call skd_fnc_evidence;
    [_off, "==", true, "walking the wall onto the balcony, p1's feet on its floor take it off the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 stands steady on the balcony", {
    params ["_floor", "_x0"];
    private _m17 = call skd_lib_acceptance_m17;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = [2] call (_m17 get "steady");
    ["on the balcony: [climb state, stance, feet, most moved over 2 s, lowest feet, frames, rope]; its top", [_s, _floor]] call skd_fnc_evidence;
    [_s select [0, 2], "==", ["OFF", "STAND"], "p1 stands on the balcony, off the rope"] call skd_fnc_expect;
    [_s select 6, "==", objNull, "p1 holds no rope"] call skd_fnc_expect;
    [abs (((_s select 2) select 2) - _floor), "<=", 0.1, "p1's feet are on the balcony's floor"] call skd_fnc_expect;
    [_s select 4, ">=", _floor - 0.05, "p1 does not sink into the floor"] call skd_fnc_expect;
    [((_s select 2) select 0), ">=", _x0 + 0.8, "p1 stands over the balcony"] call skd_fnc_expect;
    [_s select 3, "<", 0.05, "p1 stands steady: no slide, no jitter"] call skd_fnc_expect;
}, [_floor, _x0]] call skd_fnc_step;

["the rope hangs on free where it was", {
    params ["_a", "_before"];
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 2, [_a]] call skd_fnc_tryWaitUntil;
    private _now = [_a] call ((call skd_lib_acceptance_m17) get "ropeState");
    ["the rope [up, holder, length, bottom, anchor]: before p1 got on, now", [_before, _now]] call skd_fnc_evidence;
    [_now select [0, 3], "==", [true, objNull, _before select 2], "the rope is up, free and as long as before"] call skd_fnc_expect;
    [((_now select 3) distance (_before select 3)) < 0.1 && { ((_now select 4) distance (_before select 4)) < 0.01 }, "==", true, "the rope's anchor and bottom are where they were"] call skd_fnc_expect;
}, [_a, _before]] call skd_fnc_step;

["nothing holds p1 back as it walks along the balcony", {
    params ["_floor"];
    private _m17 = call skd_lib_acceptance_m17;
    private _x1 = ["p1", { (getPosASL player) select 0 }] call skd_fnc_on;
    private _w = [90, { ((getPosASL player) select 0) >= (_this select 0) + 1 }, 5, [_x1]] call (_m17 get "walkUntil");
    _w params ["_ok", "_log"];
    private _states = _log apply { _x select 2 };
    private _low = selectMin (_log apply { (_x select 1) select 2 });
    ["the walk: [covered 1 m, states seen, lowest feet, last row]", [_ok, _states arrayIntersect _states, _low, _log param [count _log - 1, []]]] call skd_fnc_evidence;
    [_ok, "==", true, "p1 walks 1 m along the balcony, nothing holding it back"] call skd_fnc_expect;
    [_states arrayIntersect _states, "==", ["OFF"], "p1 stays off the rope as it walks"] call skd_fnc_expect;
    [_low, ">=", _floor - 0.05, "p1 walks on the balcony's floor"] call skd_fnc_expect;
}, [_floor]] call skd_fnc_step;
