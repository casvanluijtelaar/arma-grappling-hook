// @check US-061-2 A forged landing whose origin is more than 5 m from where the server has the player puts no rope up
// @tags acceptance acceptance-m01 US-061 AUTH-03 THR-02
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// US-061 criterion 2, as a modified client does it from its debug console. p1 stands 22 m from
// a container's south lip and throws the short hook. At the apex, before the hook touches
// anything, p1's machine reports a landing on the lip's top thrown from 4 m in front of the lip,
// 18 m from p1, where the server never had p1 ("forgeCode"): a landing well within the hook's
// reach of that origin. No rope goes up, and the throw is decided once.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
([22] call (_acc get "forgeScene")) params ["_obj", "_lip", "_top", "_block"];
private _fake = _lip vectorAdd [0, -4, 0.5];
["p1", { acc_m01_forgeArgs = ["agh_hook_short", _this select 1, _this select 0, [0, 0, 1], acc_m01_forgeObj]; true }, [_top, _fake]] call skd_fnc_on;
private _shot = ["p1", "agh_hook_short", [], _acc get "forgeCode"] call (_acc get "throw");
private _forged = ["p1", { acc_m01_shot getOrDefault ["forged", -1] }] call skd_fnc_on;
private _dec = [0] call (_acc get "decided");
["server", { count (allMissionObjects "agh_hook_holder") > 0 }, "a miss leaves a missed hook", 5] call skd_fnc_tryWaitUntil;
private _seen = [["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on] call (_acc get "nothingComes");
["the throw, the forged origin, the forged report's tick, the decision, [ropes, missed hooks, decisions] after", [_shot, _fake, _forged, _dec, _seen]] call skd_fnc_evidence;

["a landing from an origin the server never had p1 at puts no rope up", {
    params ["_shot", "_fake", "_forged", "_dec", "_seen"];
    [_forged > 0 && { _forged < ((_shot select 1) select 0) }, "==", true, "p1's machine sends the forged report before the hook touches anything"] call skd_fnc_expect;
    [((_shot select 0) select 1) distance _fake, ">", 10, "the forged origin is more than 5 m from where the hook left p1's hand"] call skd_fnc_expect;
    [(_dec select 1), "==", "agh_hook_short", "the server decides the throw"] call skd_fnc_expect;
    [(_dec select 2), "==", "miss", "the server does not decide a catch"] call skd_fnc_expect;
    [_seen select 0, "==", 0, "no rope goes up"] call skd_fnc_expect;
    [_seen select 2, "==", 1, "the throw is decided once"] call skd_fnc_expect;
}, [_shot, _fake, _forged, _dec, _seen]] call skd_fnc_step;

deleteVehicle _obj;
if (!isNull _block) then { deleteVehicle _block };
