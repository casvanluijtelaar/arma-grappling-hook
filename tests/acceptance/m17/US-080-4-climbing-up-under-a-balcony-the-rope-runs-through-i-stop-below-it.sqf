// @check US-080-4 Climbing up a rope that runs straight through a balcony, the climber stops with their head 0.1 m under its floor, does not climb through it, and stays on the rope
// @tags acceptance acceptance-m17 US-080 US-072 CLB-14 ROPE-01 M17-013
// @setups sp-cba
// @timeout 180
//
// US-080 criterion 4 (climbing up), US-072 criterion 5 ("climbing up under one the rope runs
// through I stop below it"), CLB-14 and section 1 of spec/04, "A surface over the head or under the
// feet": "A climb up stops with the top of the climber's head, 0.8 m above the hip, 0.1 m below a
// surface over it ... The posed rope runs on straight through such a surface (ROPE-01); the climber
// does not". Five 1 m cubes against M00's face under the long rope placed from its top, their
// underside 6 m above the ground, a balcony the rope runs straight through. p1, the rifle in hand,
// gets on at the face's foot from the scroll menu and holds climb up (the CBA key) for 16 s, longer
// than a climb to the balcony's top takes:
// 1. Its feet never go higher than 1.9 m under the underside (the head 0.1 m under it, the hip 1 m
//    above the feet), within 0.1 m, and reach that height within 0.15 m: the climb stops there.
// 2. It stays on the rope, on the rope it got on, in every frame.
// How far across the ground its feet went is kept as evidence.

private _m17 = call skd_lib_acceptance_m17;
private _m0 = call skd_lib_acceptance_m00;
[[], true] call (_m17 get "begin");
private _top = call (_m0 get "scene");
private _g = _top - 18;
private _under = _g + 6;
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _under]] call ((call skd_lib_acceptance_m02) get "make") } forEach [98, 99, 100, 101, 102];
private _a = [_top] call (_m0 get "putUp");
["p1", { player selectWeapon (primaryWeapon player); (currentWeapon player) isEqualTo (primaryWeapon player) }, "p1 has the rifle in hand", 10] call skd_fnc_waitUntil;
["p1"] call ((call skd_lib_acceptance_m03) get "getOnFoot");

["p1 climbs up under the balcony and stops below it", {
    params ["_under", "_a"];
    private _p0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); getPosASL player }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    [16, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _r = ["p1", {
        params ["_t0", "_p0", "_a"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _z = _rows apply { (_x select 2) select 2 };
        private _across = _rows apply { ((_x select 2) select [0, 2]) distance2D (_p0 select [0, 2]) };
        private _states = _rows apply { _x select 1 };
        [selectMax _z, (_z param [count _z - 1, -1]), selectMax _across, _states arrayIntersect _states, count (_rows select { !(_x select 5) }), player getVariable ["agh_onRope", objNull], count _rows]
    }, [_t0, _p0, _a]] call skd_fnc_on;
    _r params ["_high", "_last", "_across", "_states", "_offFrames", "_rope"];
    private _stop = _under - 1.9;
    ["the climb up: [highest feet, last feet, farthest across the ground, states, frames off the rope, rope, frames]; feet where the head is 0.1 m under the underside; feet at the start", [_r, _stop, _p0]] call skd_fnc_evidence;
    [_high, "<=", _stop + 0.1, "p1 does not climb up into or through the balcony"] call skd_fnc_expect;
    [_high, ">=", _stop - 0.15, "p1 climbs up until its head is 0.1 m under the balcony"] call skd_fnc_expect;
    [_offFrames, "==", 0, "p1 stays on the rope in every frame"] call skd_fnc_expect;
    [_rope, "==", _a, "p1 is on the rope it got on"] call skd_fnc_expect;
}, [_under, _a]] call skd_fnc_step;
