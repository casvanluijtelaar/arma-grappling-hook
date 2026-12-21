// @check US-072-5 Sliding down onto a ledge the rope runs through, p1 goes onto its feet on it off the rope and is not pushed out of it sideways; climbing up under it from below, p1 stops with its head under it and does not climb through it
// @tags acceptance acceptance-m02 US-072 CLB-14 CLB-10 CLB-16 M02-003 M02-014 M17-006 M17-013
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-072 criterion 5: "A ledge or a lower roof with room for a crouch above it is not passed:
// climbing down or sliding onto it I go onto my feet on it, off the rope (CLB-16, US-080); climbing
// up under one the rope runs through I stop below it and do not climb through it (CLB-14,
// US-080)"; tests/acceptance/docs/m17-suite.md, "The earlier checks M17 brought in step". A 1 m VR
// cube sticks out of M00's face 10 m above the ground, a ledge with room above it that the rope
// from the anchor runs straight through (ROPE-01).
// 1. p1 slides from the top: it goes onto its feet on the ledge, OFF, above the cube, its feet
//    within 0.1 m across the ground of the rope's line as it was on the rope at the top.
// 2. p1 gets on at the face's foot and holds climb up for 30 s, longer than the climb to the ledge takes: its feet never go higher than
//    1.9 m under the cube's underside (the head, 0.8 m above the hip, 0.1 m under it), within
//    0.1 m, they reach that height within 0.15 m, and p1 stays on the rope in every frame.

private _acc = call skd_lib_acceptance_m02;
private _g = getTerrainHeightASL [100, 122];
["Land_VR_Shape_01_cube_1m_F", [100, 124.25, _g + 10]] call (_acc get "make");
(call (_acc get "onRope")) params ["_top", "_anchor"];

["slide down onto the ledge, p1 stands on it off the rope", {
    params ["_g"];
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); [player, "slide"] call agh_fnc_setClimbInput; diag_tickTime }] call skd_fnc_on;
    private _ok = ["p1", { ((player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") || { ((getPosASL player) select 2) < (_this select 0) + 9 } }, "p1 stops on the ledge or passes it", 40, [_g]] call skd_fnc_tryWaitUntil;
    ["p1", { if ((player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [player, "none"] call agh_fnc_setClimbInput }; true }] call skd_fnc_on;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _end = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    private _r = ["p1", {
        params ["_t0", "_p0"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        call ((call skd_lib_acceptance_m02) get "logStop");
        selectMax (_rows apply { ((_x select 2) select [0, 2]) distance2D (_p0 select [0, 2]) })
    }, [_t0, _p0]] call skd_fnc_on;
    ["slide: [start, end [feet, state], farthest across the ground from the start]", [_p0, _end, _r]] call skd_fnc_evidence;
    [_end select 1, "==", "OFF", "sliding down onto the ledge, p1 goes onto its feet on it, off the rope (CLB-16)"] call skd_fnc_expect;
    [((_end select 0) select 2), ">", _g + 11 - 0.05, "p1 stands on the cube, not in it"] call skd_fnc_expect;
    [_r, "<=", 0.1, "p1 is not pushed out of the ledge sideways"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;

["climbing up under the ledge, p1 stops below it", {
    params ["_g", "_anchor"];
    ["p1"] call ((call skd_lib_acceptance_m03) get "getOnFoot");
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    [30, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _r = ["p1", {
        params ["_t0"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _states = _rows apply { _x select 1 };
        private _z = _rows apply { (_x select 2) select 2 }; private _i = _z find (selectMax _z); [selectMax _z, count (_rows select { !(_x select 5) }), _states arrayIntersect _states, player getVariable ["agh_onRope", objNull], _z param [count _z - 1, -1], ((_rows select _i) select 0) - _t0]
    }, [_t0]] call skd_fnc_on;
    private _stop = _g + 10 - 1.9;
    ["up: [highest feet, frames off the rope, states, rope, last feet, s from the press to the highest]; feet where the head is 0.1 m under the underside", [_r, _stop]] call skd_fnc_evidence;
    [_r select 0, "<=", _stop + 0.1, "p1 does not climb up into or through the ledge"] call skd_fnc_expect;
    [_r select 0, ">=", _stop - 0.15, "p1 climbs up until its head is 0.1 m under the ledge"] call skd_fnc_expect;
    [_r select 1, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
    [_r select 3, "==", _anchor, "p1 is on the rope it got on"] call skd_fnc_expect;
}, [_g, _anchor]] call skd_fnc_step;
