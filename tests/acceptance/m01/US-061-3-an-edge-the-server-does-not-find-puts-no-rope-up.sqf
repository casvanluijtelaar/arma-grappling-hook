// @check US-061-3 A forged landing on an edge where the server's own edge check finds none puts no rope up
// @tags acceptance acceptance-m01 US-061 AUTH-03 ROPE-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-061 criterion 3, as a modified client does it from its debug console. p1 stands 6 m from
// a container's south lip and throws the short hook. At the apex, before the hook touches
// anything, p1's machine sends the server its own landing report ("forgeCode").
//
// First, as the check's control, a true report: the lip's top, 0.3 m behind the lip. The
// server's edge check finds the lip and the rope goes up: a report sent this way is the one the
// server decides. Then the same throw reports a landing on open ground 4 m in front of p1, a
// level surface with no top or drop, as if it were an edge. No rope goes up, and the throw is
// decided once.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
([6] call (_acc get "forgeScene")) params ["_obj", "_lip", "_top", "_block"];

["the control: a true report sent at the apex puts the rope up", {
    params ["_top"];
    private _acc = call skd_lib_acceptance_m01;
    ["p1", { acc_m01_forgeArgs = ["agh_hook_short", [], _this select 0, [0, 0, 1], acc_m01_forgeObj]; true }, [_top]] call skd_fnc_on;
    private _shot = ["p1", "agh_hook_short", [], _acc get "forgeCode"] call (_acc get "throw");
    private _forged = ["p1", { acc_m01_shot getOrDefault ["forged", -1] }] call skd_fnc_on;
    private _dec = [0] call (_acc get "decided");
    ["the control: throw, forged tick, decision", [_shot, _forged, _dec]] call skd_fnc_evidence;
    [_forged > 0 && { _forged < ((_shot select 1) select 0) }, "==", true, "p1's machine sends the report before the hook touches anything"] call skd_fnc_expect;
    [_dec select [1, 2], "==", ["agh_hook_short", "catch"], "the server decides the reported lip a catch"] call skd_fnc_expect;
    call (_acc get "takeDown");
}, [_top]] call skd_fnc_step;

["a reported edge on open ground puts no rope up", {
    private _acc = call skd_lib_acceptance_m01;
    ["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    private _seen0 = count (["server", "agh_decided"] call skd_fnc_events);
    // Out on open ground, facing away from the container, so the hook flies free to its apex.
    private _at = [(_acc get "X"), (_acc get "Y") - 25];
    ["p1", _at + [getTerrainHeightASL _at], 180] call skd_fnc_place;
    private _p = ["p1", { getPosASL player }] call skd_fnc_on;
    private _ground = [_p select 0, (_p select 1) - 4];
    _ground pushBack (getTerrainHeightASL _ground);
    ["p1", { acc_m01_forgeArgs = ["agh_hook_short", [], _this select 0, [0, 0, 1], objNull]; [["agh_hook_short"]] call ((call skd_lib_acceptance_m01) get "kit"); true }, [_ground]] call skd_fnc_on;
    private _shot = ["p1", "agh_hook_short", [], _acc get "forgeCode"] call (_acc get "throw");
    private _forged = ["p1", { acc_m01_shot getOrDefault ["forged", -1] }] call skd_fnc_on;
    private _dec = [_seen0] call (_acc get "decided");
    ["server", { count (allMissionObjects "agh_hook_holder") > 0 }, "a miss leaves a missed hook", 5] call skd_fnc_tryWaitUntil;
    private _seen = [["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on] call (_acc get "nothingComes");
    ["open ground: the point, throw, forged tick, decision, [ropes, missed hooks, decisions] after", [_ground, _shot, _forged, _dec, _seen]] call skd_fnc_evidence;
    [_forged > 0 && { _forged < ((_shot select 1) select 0) }, "==", true, "p1's machine sends the forged report before the hook touches anything"] call skd_fnc_expect;
    [_dec select 2, "==", "miss", "the server does not decide a catch"] call skd_fnc_expect;
    [_seen select 0, "==", 0, "no rope goes up"] call skd_fnc_expect;
    [_seen select 2, "==", 1, "the throw is decided once"] call skd_fnc_expect;
}] call skd_fnc_step;

deleteVehicle _obj;
if (!isNull _block) then { deleteVehicle _block };
