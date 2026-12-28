// @check US-067 Push off swings p1 out from the wall and back onto it, to the side with a move key held and lower down with slide held, never into the wall and never off the rope; let go mid-swing it jumps clear; and with no wall at its feet push off and the move keys do nothing
// @tags acceptance acceptance-m02 US-067 US-066 CLB-12 CLB-14 CLB-11 CLB-02 M02-002
// @setups sp-cba
// @timeout 240
//
// US-067 criteria 1 to 5 and 7, US-066 criterion 6. How far and how fast is the backend's to test; the
// check holds that the swing goes well out, comes back within a few seconds and stops there.

private _m2 = call skd_lib_acceptance_m02;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m2 get "onRope")) params ["_top"];

["straight out and back", {
    params ["_top"];
    private _m14 = call skd_lib_acceptance_m14;
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", { [player] call ((call skd_lib_acceptance_m14) get "joints") }] call skd_fnc_on;
    ([[], 6] call ((call skd_lib_acceptance_m02) get "push")) params ["_t", "_s"];
    ["the swing [out at rest, farthest out, s to it, s back, nearest, side, z0, z1, away after back, rows]", _s] call skd_fnc_evidence;
    [_s select 1, ">", 1, "p1 swings well out from the wall"] call skd_fnc_expect;
    [_s select 3, ">", 0, "p1 swings back onto the wall"] call skd_fnc_expect;
    [_s select 8, "<", 0.2, "p1 stops against the wall and does not bounce"] call skd_fnc_expect;
    [_t, "straight out"] call (_m14 get "stayedOn");
    [124.75, "straight out"] call (_m14 get "jointsOut");
}, [_top]] call skd_fnc_step;

["with move right held, out and to the right", {
    params ["_top"];
    private _m14 = call skd_lib_acceptance_m14;
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    ([["agh_moveRight"], 4] call ((call skd_lib_acceptance_m02) get "push")) params ["_t", "_s"];
    [(_s select 1) > 0.5 && { (_s select 5) > 0.5 }, "==", true, "p1 swings out and along the wall to its right"] call skd_fnc_expect;
    [_t, "to the side"] call (_m14 get "stayedOn");
    call (_m14 get "rest");
}, [_top]] call skd_fnc_step;

["with slide held, down the wall in a bound", {
    params ["_top"];
    private _m14 = call skd_lib_acceptance_m14;
    [_top - 7] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_slide", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 1.5 }, "p1 slides as it swings", 5, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_slide", "up"] call skd_fnc_pressKey;
    call (_m14 get "rest");
    ["p1", { 124.75 - ((getPosASL player) select 1) }, "<", 1, "p1 is back on the wall, lower down", 3] call skd_fnc_expectOn;
    [_t, "bounding down"] call (_m14 get "stayedOn");
}, [_top]] call skd_fnc_step;

["let go swinging out, p1 jumps clear of the wall", {
    params ["_top"];
    [_top - 14] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    private _y = ["p1", { (getPosASL player) select 1 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    // Let go in the frame p1 is 0.6 m out, on its own machine.
    ["p1", { if (((getPosASL player) select 1) > (_this select 0) - 0.6) exitWith { false }; [player] call agh_fnc_letGo; true }, "p1 swings out and lets go", 5, [_y]] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 10] call skd_fnc_waitUntil;
    private _out = _y - (["p1", { (getPosASL player) select 1 }] call skd_fnc_on);
    [_out, ">", 1.5, "p1 flies on out from the wall, m"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;

["with no wall at its feet, push off and the move keys do nothing", {
    call ((call skd_lib_acceptance_m14) get "clean");
    (call ((call skd_lib_acceptance_m02) get "freeHang")) params ["_top", "", "_g"];
    {
        _x params ["_what", "_state"];
        if (_state isEqualTo "HOLDING") then { [_g + 5, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt") };
        private _p = ["p1", { getPosASL player }] call skd_fnc_on;
        {
            ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
            [1] call ((call skd_lib_acceptance_m03) get "pass");
            ["p1", { [player getVariable ["agh_climbState", "OFF"], (getPosASL player) distance (_this select 0) < 0.1] }, "==", [_state, true], format ["%1: %2 does nothing", _what, _x], 0.5, [_p]] call skd_fnc_expectOn;
            ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
        } forEach ["agh_pushOff", "agh_moveRight", "agh_moveLeft"];
    } forEach [["at the top", "AT_TOP"], ["hanging clear of the wall", "HOLDING"]];
}] call skd_fnc_step;
