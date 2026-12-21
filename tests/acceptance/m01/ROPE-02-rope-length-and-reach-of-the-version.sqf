// @check ROPE-02 A rope is as long as its hook's version, and a hook that touches further from its origin than that is a miss
// @tags acceptance acceptance-m01 ROPE-02 THR-02 US-061 M17-019
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// ROPE-02 and THR-02's reach. p1 throws onto a container's top from 6 m ("catchAt"): the short
// hook leaves a rope of agh_ropeLengthShort, 15 m, and the item agh_hook_short; the long hook
// one of agh_ropeLengthLong, 30 m, and agh_hook_long. With the short rope's length set to 4 m on
// the server (section 1 of spec/04 allows 2 m to 100 m), the same throw touches about 5 m from
// where the hook left the hand, 4.93 m in run r-20261221-161156-5: the short hook misses, out of
// reach, and leaves no rope; the long hook, whose rope is still 30 m, catches. The check holds
// the touch more than 4.5 m away, so it is past the 4 m rope by a margin.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;

{
    _x params ["_item", "_len"];
    [format ["%1 leaves a rope %2 m long that gives back %1", _item, _len], {
        params ["_item", "_len"];
        private _acc = call skd_lib_acceptance_m01;
        ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
        private _r = [_item] call (_acc get "catchAt");
        _r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
        [_dec select [1, 2], "==", [_item, "catch"], format ["%1 catches", _item]] call skd_fnc_expect;
        ["server", { [(_this select 0) getVariable "agh_length", (_this select 0) getVariable "agh_item"] }, "==", [_len, _item], format ["the rope is %1 m long and gives back %2", _len, _item], 5, [_anchor]] call skd_fnc_expectOn;
        ["p1", { [(_this select 0) getVariable "agh_length", (_this select 0) getVariable "agh_item"] }, "==", [_len, _item], "p1 reads the same length and item", 5, [_anchor]] call skd_fnc_expectOn;
        call (_acc get "takeDown");
        deleteVehicle _obj;
        ["server", { isNull (_this select 0) }, "the container is gone", 5, [_obj]] call skd_fnc_waitUntil;
    }, [_item, _len]] call skd_fnc_step;
} forEach [["agh_hook_short", 15], ["agh_hook_long", 30]];

["with the short rope 4 m long, a touch about 5 m away is out of the short hook's reach, and within the long hook's", {
    private _acc = call skd_lib_acceptance_m01;
    ["server", { ["agh_ropeLengthShort", 4, 1, "server"] call CBA_settings_fnc_set; true }] call skd_fnc_on;
    ["p1", { agh_ropeLengthShort }, "==", 4, "p1 has the server's short rope length", 5] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    private _r = ["agh_hook_short"] call (_acc get "catchAt");
    _r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
    private _dist = ((_shot select 0) select 1) distance ((_shot select 1) select 2);
    ["the short hook: from the hand to the touch, m; the decision", [_dist, _dec]] call skd_fnc_evidence;
    [_dist, ">", 4.5, "the hook touches more than 4.5 m from where it left the hand, past the short rope of 4 m"] call skd_fnc_expect;
    [((_shot select 1) select 4) isEqualTo _obj, "==", true, "the hook touches the container"] call skd_fnc_expect;
    [_dec select [1, 3], "==", ["agh_hook_short", "miss", "outOfReach"], "the short hook misses, out of reach"] call skd_fnc_expect;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "no rope is up", 3] call skd_fnc_expectOn;
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    deleteVehicle _obj;
    ["server", { isNull (_this select 0) }, "the container is gone", 5, [_obj]] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    private _r2 = ["agh_hook_long"] call (_acc get "catchAt");
    [(_r2 select 4) select [1, 2], "==", ["agh_hook_long", "catch"], "the long hook catches from the same place"] call skd_fnc_expect;
}] call skd_fnc_step;
