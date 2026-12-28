// @check US-071 p1 walks the wall to a ledge beside its rope, is refused climb over under an overhang, and with room steps off onto the ledge, crouched, the rope free behind it; away from any top climb over is not offered
// @tags acceptance acceptance-m02 US-071 CLB-15 CLB-08 CLB-09 CTL-02 FB-03
// @setups sp-cba
// @timeout 150
//
// US-071 criteria 1 to 4 and 6. On M00's face a ledge 1 m deep, x 102 to 104, 10 m up beside the rope, at
// first with a cube 0.5 m above it.

private _m2 = call skd_lib_acceptance_m02;
[] call ((call skd_lib_acceptance_m14) get "begin");
private _g = getTerrainHeightASL [100, 122];
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g + 9]] call (_m2 get "make") } forEach [102.5, 103.5];
private _lids = [102.5, 103.5] apply { ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g + 10.5]] call (_m2 get "make") };
(call (_m2 get "onRope")) params ["_top", "_anchor"];
private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_anchor]] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[_g + 10.2] call (_m2 get "holdAt");

["away from the ledge, climb over is not offered and its key does nothing", {
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "==", false, "climb over is not offered", 2] call skd_fnc_expectOn;
    call ((call skd_lib_acceptance_m14) get "over");
    [1] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { [player getVariable ["agh_climbState", "OFF"], acc_m02_refused] }, "==", ["HOLDING", []], "the climb over key does nothing", 1] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 walks to the ledge; with no room on it, climb over is refused", {
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered at the ledge", 20] call skd_fnc_waitUntil;
    call ((call skd_lib_acceptance_m14) get "over");
    ["p1", { acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "noRoom" } >= 0 }, "climb over is refused for no room", 5] call skd_fnc_waitUntil;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["MOVING_SIDEWAYS", "HOLDING"] }, "==", true, "p1 stays on the rope", 2] call skd_fnc_expectOn;
}] call skd_fnc_step;

["with room, climb over steps p1 off onto the ledge", {
    params ["_lids", "_g", "_anchor", "_was"];
    { deleteVehicle _x } forEach _lids;
    ["p1", { (_this findIf { !isNull _x }) < 0 }, "the overhang is gone", 10, _lids] call skd_fnc_waitUntil;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered at the ledge", 10] call skd_fnc_waitUntil;
    call ((call skd_lib_acceptance_m14) get "over");
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is off the rope", 10] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    private _now = [_anchor, _g + 10, _was, "on the ledge"] call ((call skd_lib_acceptance_m14) get "offOnto");
    [_now select 2, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [(_now select 1) select 0, ">", 101.7, "p1 is on the ledge beside the rope"] call skd_fnc_expect;
}, [_lids, _g, _anchor, _was]] call skd_fnc_step;
