// @check US-061-1 A forged landing on a real lip further from the origin than the hook's reach is a miss
// @tags acceptance acceptance-m01 US-061 AUTH-03 THR-02 ROPE-02
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// US-061 criterion 1, as a modified client does it from its debug console. p1 stands 20 m from
// a container's south lip and throws the short hook, 15 m of rope. At the apex, before the hook
// touches anything, p1's machine sends the server its own report of a landing on the lip's top
// from where the hook really left the hand ("forgeCode"). The server decides a miss, out of
// reach, and puts no rope up; the mod's own report that follows is dropped, so there is one
// decision.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
(([20] call (_acc get "forgeScene"))) params ["_obj", "_lip", "_top", "_block"];
["p1", { acc_m01_forgeArgs = ["agh_hook_short", [], _this select 0, [0, 0, 1], acc_m01_forgeObj]; true }, [_top]] call skd_fnc_on;
private _shot = ["p1", "agh_hook_short", [], _acc get "forgeCode"] call (_acc get "throw");
private _forged = ["p1", { acc_m01_shot getOrDefault ["forged", -1] }] call skd_fnc_on;
private _dec = [0] call (_acc get "decided");
["server", { count (allMissionObjects "agh_hook_holder") > 0 }, "the miss leaves a missed hook", 5] call skd_fnc_tryWaitUntil;
private _seen = [["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on] call (_acc get "nothingComes");
["the throw, the forged report's tick, the decision, [ropes, missed hooks, decisions] after", [_shot, _forged, _dec, _seen]] call skd_fnc_evidence;

["the forged landing beyond reach is a miss and no rope goes up", {
    params ["_shot", "_forged", "_dec", "_seen", "_top"];
    [_forged > 0 && { _forged < ((_shot select 1) select 0) }, "==", true, "p1's machine sends the forged report before the hook touches anything"] call skd_fnc_expect;
    [((_shot select 0) select 1) distance _top, ">", 16, "the forged landing is more than the short hook's 15 m from where it left the hand"] call skd_fnc_expect;
    [_dec select [1, 3], "==", ["agh_hook_short", "miss", "outOfReach"], "the server decides a miss, out of reach"] call skd_fnc_expect;
    [_seen select 0, "==", 0, "no rope goes up"] call skd_fnc_expect;
    [_seen select 2, "==", 1, "the throw is decided once: the mod's own report after the forged one is dropped"] call skd_fnc_expect;
}, [_shot, _forged, _dec, _seen, _top]] call skd_fnc_step;

deleteVehicle _obj;
if (!isNull _block) then { deleteVehicle _block };
