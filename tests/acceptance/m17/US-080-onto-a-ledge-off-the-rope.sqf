// @check US-080 Walking the wall and coming down onto a balcony beside its rope puts p1 on its feet there, off the rope, free to walk away while the rope hangs free for the next climber; from below, p1 stops under the balcony and does not climb through it
// @tags acceptance acceptance-m17 US-080 CLB-16 CLB-14 CLB-13
// @setups sp-cba
// @timeout 150
//
// US-080 criteria 1, 3 and 4; a ledge under the rope is US-005's and US-069's. On M00's face a balcony 1 m
// deep, x 101.5 to 107.5, 8 m up, beside the rope at x 100.

private _m2 = call skd_lib_acceptance_m02;
private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _g = getTerrainHeightASL [100, 122];
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g + 7]] call (_m2 get "make") } forEach [102, 103, 104, 105, 106, 107];
(call (_m2 get "onRope")) params ["_top", "_anchor"];
private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_anchor]] call skd_fnc_on;

["onto the balcony, on its feet and off the rope", {
    params ["_g", "_anchor", "_was"];
    private _m14 = call skd_lib_acceptance_m14;
    [_g + 8.6] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 0) > 102.4 }, "p1 walks the wall until it is over the balcony", 20] call skd_fnc_waitUntil;
    ["agh_climbDown", ["OFF"], 20] call (_m14 get "until");
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    private _now = [_anchor, _g + 8, _was, "on the balcony"] call (_m14 get "offOnto");
    [[_now select 2, _now select 4], "==", ["STAND", 0], "p1 stands, unhurt"] call skd_fnc_expect;
    private _x = (_now select 1) select 0;
    ["p1", { player setDir 90; player playMoveNow "AmovPercMwlkSnonWnonDf"; true }] call skd_fnc_on;
    ["p1", { player playMove "AmovPercMwlkSnonWnonDf"; ((getPosASL player) select 0) > (_this select 0) + 1 }, "p1 walks away along the balcony", 10, [_x]] call skd_fnc_waitUntil;
    ["p1", { player switchMove "AmovPercMstpSnonWnonDnon"; [player getVariable ["agh_climbState", "OFF"], abs (((getPosASL player) select 2) - (_this select 0)) < 0.3] }, "==", ["OFF", true], "nothing holds p1 back", 1, [_g + 8]] call skd_fnc_expectOn;
}, [_g, _anchor, _was]] call skd_fnc_step;

["on again from the ground, p1 stops under the balcony", {
    params ["_g", "_anchor"];
    [_anchor, 100] call ((call skd_lib_acceptance_m06) get "getOn");
    [_g + 4] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 0) > 102.5 }, "p1 walks the wall until it is under the balcony", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    [8] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], selectMax ((acc_m02_log select { ((_x select 2) select 0) > 102 }) apply { (_x select 2) select 2 })] }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    ["climbing up under the balcony 8 s: [feet, state, the highest the feet came there]", _r] call skd_fnc_evidence;
    [(_r select 2) - _g, "<", 6, "p1 stops with its body below the balcony's floor, 7 m up"] call skd_fnc_expect;
    [_t, "under the balcony"] call ((call skd_lib_acceptance_m14) get "stayedOn");
}, [_g, _anchor]] call skd_fnc_step;
