// @check US-048 Climbing past a sill, through a game that stutters and with every call to the server blocked, p1 is on the rope in every frame and the server keeps it as the holder; a mission that puts p1 into a vehicle takes it off, and the rope is free
// @tags acceptance acceptance-m06 US-048 CLB-10 CLB-14 MP-02 MP-05
// @setups sp-cba
// @timeout 180
//
// US-048 criteria 1, 2 and 4. A row of cubes sticks 0.3 m out of M00's face, less than a player stands on, with
// its top 7 m up. A stutter is one frame held 0.3 s in every second (acceptance_m06, "stall"); a blocked call is
// the server's function doing nothing (acceptance_m06, "block"). Another player's rope beside it (criterion 3)
// is m03/US-011-US-019-US-026's, and a blocked call on a dedicated server m06/US-054's.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
[] call ((call skd_lib_acceptance_m14) get "begin");
call (_m6 get "cleanup");
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _g = _top - 18;
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.95, _g + 6]] call ((call skd_lib_acceptance_m02) get "make") } forEach [98, 99, 100, 101, 102];
[] call (_m3 get "getOnFoot");

// (body) p1 was on the rope in every frame since _t0, and the server has it as the holder.
acc_m06_held = {
    params ["_what", "_r", "_anchor"];
    private _h = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on;
    [format ["%1: [frames, frames off the rope, states, feet at the start, lowest, highest, last, long frames]; the holder", _what], [_r, _h]] call skd_fnc_evidence;
    [_r select 1, "==", 0, format ["p1 is on the rope in every frame (%1)", _what]] call skd_fnc_expect;
    [_h, "==", ["p1"] call skd_fnc_player, format ["the server has p1 as the holder (%1)", _what]] call skd_fnc_expect;
};
[{ acc_m06_held = nil }, [], "server"] call skd_fnc_cleanup;

["up, down and sliding past a sill", {
    params ["_g", "_anchor"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    {
        _x params ["_h", "_how"];
        ["p1", { player setStamina 60; _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_g + _h, _how]] call skd_fnc_on;
        ["p1", { isNil "acc_m02_goEh" }, format ["p1 comes past the sill (%1)", _how], 30] call skd_fnc_waitUntil;
        ["p1", { abs (((getPosASL player) select 2) - (_this select 0)) }, "<", 0.6, format ["p1's feet pass the sill (%1)", _how], 2, [_g + _h]] call skd_fnc_expectOn;
    } forEach [[8.5, "up"], [5.5, "down"], [8.5, "up"], [4, "slide"]];
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
    ["the sill", _r, _anchor] call acc_m06_held;
}, [_g, _anchor]] call skd_fnc_step;

["the game stutters", {
    params ["_anchor"];
    ["p1", { [0.3, 1] call ((call skd_lib_acceptance_m06) get "stall") }] call skd_fnc_on;
    private _r = [5, 2.5] call ((call skd_lib_acceptance_m06) get "upAndDown");
    ["p1", { call ((call skd_lib_acceptance_m06) get "stallStop") }] call skd_fnc_on;
    [_r select 7, ">=", 5, "at least 5 frames took 0.25 s or longer"] call skd_fnc_expect;
    [(_r select 5) - (_r select 3), ">", 1, "p1 climbs through them"] call skd_fnc_expect;
    ["the stutter", _r, _anchor] call acc_m06_held;
}, [_anchor]] call skd_fnc_step;

["every call is blocked", {
    params ["_anchor"];
    ["server", { [["agh_fnc_srvHeight", "agh_fnc_srvAnim", "agh_fnc_srvGetOn", "agh_fnc_srvRetrieve", "agh_fnc_srvPlace", "agh_fnc_srvClimbOver"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server runs none of the functions", 2] call skd_fnc_expectOn;
    private _r = [4, 2] call ((call skd_lib_acceptance_m06) get "upAndDown");
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
    [(_r select 5) - (_r select 3), ">", 1, "p1 climbs with its reports blocked"] call skd_fnc_expect;
    ["the blocked calls", _r, _anchor] call acc_m06_held;
}, [_anchor]] call skd_fnc_step;

["the mission puts p1 into a vehicle", {
    params ["_anchor", "_g"];
    private _v = ["B_Quadbike_01_F", [104, 119, _g]] call ((call skd_lib_acceptance_m02) get "make");
    [{ if (vehicle player isNotEqualTo player) then { moveOut player } }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { player moveInDriver (_this select 0); true }, [_v]] call skd_fnc_on;
    ["server", { !isNull (_this select 0) && { isNull ((_this select 0) getVariable ["agh_holder", objNull]) } }, "==", true, "the rope is up and free", 2, [_anchor]] call skd_fnc_expectOn;
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { [player getVariable ["agh_climbState", "OFF"], (vehicle player) isEqualTo (_this select 0)] }, "==", ["OFF", true], "p1 stays in the vehicle, off the rope", 1, [_v]] call skd_fnc_expectOn;
    ["p1", { moveOut player; true }] call skd_fnc_on;
}, [_anchor, _g]] call skd_fnc_step;
