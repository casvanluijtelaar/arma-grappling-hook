// @check US-017 A gun's round that finds no edge falls and lies with its rope laid from it, near or at the end of a long flight; p1 retrieves the rope, has the round it fired, loads it and fires it onto an edge, climbs over, and gets the round back again from there
// @tags acceptance acceptance-m17 acceptance-m07 US-017 US-078 US-025 THR-03 GUN-02 GUN-05 ROPE-04 ROPE-05 FB-01 SIG-01
// @setups sp-cba
// @timeout 240
//
// US-017 criteria 1, 2 and 4 and US-078 criteria 1 to 4. The long flight is past the 30 m the server sets for the round's rope in that step.

private _m14 = call skd_lib_acceptance_m14;
private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_long"], ["agh_gun"]] call (_m14 get "begin");
private _g = getTerrainHeightASL [100, 118];
[100, 130, _g] call (_m14 get "block");

// (body) The rope _a retrieved by p1 where _pos is in reach: it is gone, the count one lower, the hook back.
private _back = {
    params ["_a", "_pos"];
    private _n = ["server", { missionNamespace getVariable ["agh_ropeCount", 0] }] call skd_fnc_on;
    [_pos] call ((call skd_lib_acceptance_m17) get "standAt");
    [0.6] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", ["p1"] call skd_fnc_player, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { [isNull (_this select 0), missionNamespace getVariable ["agh_ropeCount", 0]] }, "==", [true, _n - 1], "the rope is gone, and the count one lower", 5, [_a]] call skd_fnc_expectOn;
    ["p1", { { _x isEqualTo "agh_gunhook_long" } count (magazines player) }, "==", 1, "p1 has the round it fired", 5] call skd_fnc_expectOn;
};

{
    [format ["fired %1", _x select 0], {
        params ["_what", "_aim", "_far", "_length", "_g", "_back"];
        private _m14 = call skd_lib_acceptance_m14;
        private _m17 = call skd_lib_acceptance_m17;
        ["agh_ropeLengthRound", _length] call ((call skd_lib_acceptance_m02) get "setting");
        [[100, 112, _g]] call (_m17 get "standAt");
        call (_m17 get "load");
        private _before = call (_m14 get "ropes");
        private _shot = [_aim] call (_m17 get "fire");
        private _a = [_before, 40] call (_m14 get "newRope");
        private _r = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
        [_r select 0, "==", false, "the hook lies on no edge"] call skd_fnc_expect;
        private _hook = (_r select 1) select 0;
        [(_hook select 2) - getTerrainHeightASL _hook, "<", 0.5, "it lies on the ground"] call skd_fnc_expect;
        [_hook distance2D [100, 112], ">", _far, "it lies where the shot took it"] call skd_fnc_expect;
        ["server", { [(allMissionObjects "agh_hook_falling"), (allMissionObjects "agh_loose_end") select { (_x distance2D [100, 112]) < 5 }] }, "==", [[], []], "nothing of it is left where p1 fired from", 10] call skd_fnc_expectOn;
        ["p1", { [(getPosASL player) distance2D [100, 112] < 0.3, isNull (player getVariable ["agh_onRope", objNull])] }, "==", [true, true], "p1 is not moved, and tied to nothing", 1] call skd_fnc_expectOn;
        [_a, [_hook select 0, (_hook select 1) - 0.5, getTerrainHeightASL _hook]] call _back;
    }, _x + [_g, _back]] call skd_fnc_step;
} forEach [["at a bare wall", [100, 124.75, _g + 4], 5, 100], ["away over open ground, past its rope's length", [190, 112, _g + 0.5], 80, 30]];

["loaded and fired again, onto an edge, and back from the top", {
    params ["_g", "_back"];
    ["agh_ropeLengthRound", 100] call ((call skd_lib_acceptance_m02) get "setting");
    private _m14 = call skd_lib_acceptance_m14;
    private _m17 = call skd_lib_acceptance_m17;
    [[100, 112, _g]] call (_m17 get "standAt");
    [call (_m17 get "load"), "==", ["agh_gunhook_long"], "p1 loads the round it took back"] call skd_fnc_expect;
    private _before = call (_m14 get "ropes");
    [[100, 125.05, _g + 8.9]] call (_m17 get "fire");
    private _a = [_before] call (_m14 get "newRope");
    private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
    [_was select 0, "==", true, "it catches"] call skd_fnc_expect;
    private _foot = ((_was select 2) select 0) select 1;
    [_a, [_foot select 0, (_foot select 1) - 0.8, _g], 0] call (_m14 get "getOn");
    ["agh_climbUp", ["AT_TOP"], 40] call (_m14 get "until");
    call (_m14 get "over");
    [_a, _g + 9, _was, "over the top"] call (_m14 get "offOnto");
    [_a, [_foot select 0, 125.6, _g + 9]] call _back;
}, [_g, _back]] call skd_fnc_step;
