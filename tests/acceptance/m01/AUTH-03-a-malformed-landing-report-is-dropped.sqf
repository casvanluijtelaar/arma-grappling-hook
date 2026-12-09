// @check AUTH-03 A malformed landing report is dropped without a script error and leaves nothing, while the throw it raced is still decided
// @tags acceptance acceptance-m01 AUTH-03 US-061
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// AUTH-03's checks of types and counts, as a modified client does them from its debug console.
// p1 throws the short hook at open ground. At the apex, before the hook touches anything, p1's
// machine sends agh_fnc_srvLanding six reports the server must drop: too few arguments, an
// origin that is text, a touched point with a NaN, a normal of two numbers, an item that is no
// hook (a hand grenade), and a unit that is not p1's (an AI the server made). None makes a rope,
// a missed hook or a decision, and none raises a script error (the run fails on any). The mod's
// own report then answers the throw, which is decided once, a miss, with one missed hook.
// That each dropped report is logged once, "AGH|refused|agh_fnc_srvLanding|<sender>", is read
// from the server's log after the run (tests/acceptance/docs/m01-suite.md, "Logs").

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
private _ai = ["server", {
    private _u = (createGroup west) createUnit ["B_Soldier_F", [(_this select 0) + 20, _this select 1, 0], [], 0, "CAN_COLLIDE"];
    _u disableAI "ALL";
    _u
}, [_acc get "X", _acc get "Y"]] call skd_fnc_on;
[{ deleteVehicle (_this select 0) }, [_ai], "server"] call skd_fnc_cleanup;

private _x0 = _acc get "X";
private _y0 = _acc get "Y";
["p1", [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 0] call skd_fnc_place;
["p1", { [["agh_hook_short"]] call ((call skd_lib_acceptance_m01) get "kit"); acc_m01_ai = _this select 0; true }, [_ai]] call skd_fnc_on;
private _forge = "params ['_p', '_o']; private _t = _o vectorAdd [0, 6, -1]; private _nan = sqrt -1; private _bad = [[player, 'agh_hook_short', _o], [player, 'agh_hook_short', 'origin', _t, [0,0,1], objNull, [0,0,-5]], [player, 'agh_hook_short', _o, [_t select 0, _nan, _t select 2], [0,0,1], objNull, [0,0,-5]], [player, 'agh_hook_short', _o, _t, [0,1], objNull, [0,0,-5]], [player, 'HandGrenade', _o, _t, [0,0,1], objNull, [0,0,-5]], [acc_m01_ai, 'agh_hook_short', _o, _t, [0,0,1], objNull, [0,0,-5]]]; { _x remoteExecCall ['agh_fnc_srvLanding', 2] } forEach _bad; acc_m01_shot set ['forged', diag_tickTime]";
private _shot = ["p1", "agh_hook_short", [], _forge] call (_acc get "throw");
private _forged = ["p1", { acc_m01_shot getOrDefault ["forged", -1] }] call skd_fnc_on;
private _dec = [0] call (_acc get "decided");
["server", { count (allMissionObjects "agh_hook_holder") > 0 }, "the miss leaves a missed hook", 5] call skd_fnc_tryWaitUntil;
private _now = [["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on] call (_acc get "nothingComes");
["the throw, the malformed reports' tick, the decision, [ropes, missed hooks, decisions] after", [_shot, _forged, _dec, _now]] call skd_fnc_evidence;

["the malformed reports leave nothing and the throw is decided once by its own report", {
    params ["_shot", "_forged", "_dec", "_now"];
    [_forged > 0 && { _forged < ((_shot select 1) select 0) }, "==", true, "p1's machine sends the malformed reports before the hook touches anything"] call skd_fnc_expect;
    [_dec select [1, 2], "==", ["agh_hook_short", "miss"], "the throw at open ground is decided a miss"] call skd_fnc_expect;
    [_now, "==", [0, 1, 1], "no rope, one missed hook and one decision: the malformed reports make nothing"] call skd_fnc_expect;
}, [_shot, _forged, _dec, _now]] call skd_fnc_step;
