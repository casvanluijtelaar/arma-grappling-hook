// @check US-018-1-2 A short hook that touches an edge further from where it left the hand than its rope's length misses, out of reach, and the long hook catches the same edge from the same place
// @tags acceptance acceptance-m04 US-018 ROPE-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-018 criteria 1 and 2, ROPE-02. A default throw carries about 20 m (THR-01), further than the
// short rope's 15 m only on open ground, so the check sets the short rope's length to 4 m on the
// server, as an admin may (2 to 100 m), and throws at a container's lip from 6 m across the ground
// (M01's "catchAt"): the hook left the hand some way toward the container, so the touch lies
// about 4.9 m from where it left (r-20261221-172528-1), more than 4 m in a straight line, as
// acceptance/m01/ROPE-02 sets it (tests/acceptance/docs/m01-suite.md), and the
// server decides agh_decided [p1, agh_hook_short, "miss", "outOfReach"], with no rope up. From the
// same place the long hook, whose rope is still 30 m, catches the same lip and leaves a rope
// agh_ropeLengthLong long.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
private _unit = ["p1"] call skd_fnc_player;
["agh_ropeLengthShort", 4] call ((call skd_lib_acceptance_m02) get "setting");

["the short hook misses the edge beyond its 4 m rope", {
    params ["_unit"];
    private _acc = call skd_lib_acceptance_m01;
    ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    (["agh_hook_short"] call (_acc get "catchAt")) params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
    private _dist = ((_shot select 0) select 1) distance ((_shot select 1) select 2);
    ["the short hook: from the hand to the touch, m; the touch; the decision", [_dist, _shot select 1, _dec]] call skd_fnc_evidence;
    [_dist, ">", 4, "the hook touches more than the short rope's 4 m from where it left the hand"] call skd_fnc_expect;
    [((_shot select 1) select 2) distance _lip, "<", 1, "the hook touches the container by its lip"] call skd_fnc_expect;
    [_dec, "==", [_unit, "agh_hook_short", "miss", "outOfReach"], "the short hook misses, out of reach"] call skd_fnc_expect;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "no rope is up", 3] call skd_fnc_expectOn;
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    deleteVehicle _obj;
    ["server", { isNull (_this select 0) }, "the container is gone", 5, [_obj]] call skd_fnc_waitUntil;
}, [_unit]] call skd_fnc_step;

["the long hook catches the same edge from the same place", {
    params ["_unit"];
    private _acc = call skd_lib_acceptance_m01;
    ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    (["agh_hook_long"] call (_acc get "catchAt")) params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
    ["the long hook: the touch; the decision", [_shot select 1, _dec]] call skd_fnc_evidence;
    [_dec, "==", [_unit, "agh_hook_long", "catch", ""], "the long hook catches"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_length", -1] }, "==", ["server", { agh_ropeLengthLong }] call skd_fnc_on, "its rope is the long length", 5, [_anchor]] call skd_fnc_expectOn;
    call (_acc get "takeDown");
}, [_unit]] call skd_fnc_step;
