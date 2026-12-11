// @check US-028-1 While the gun's hook is in flight, reeling in or on the line the rider hangs from, pulling the trigger launches nothing, and once it is back it fires
// @tags acceptance acceptance-m04 US-028 ITM-04 GUN-03 GUN-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-028 criterion 1 and ITM-04. p1's machine pulls the gun's trigger with the engine's own fire,
// as the trigger does, four times a second ("trigger"), and notes at each pull the gun's state as
// p1 reads it and the rounds in the gun. The first pull fires: the hook goes up into the open sky
// (aimed by "arm") and past the range. While p1 reads the gun HOOK_OUT and REELING the pulls
// launch nothing: no shot of agh_ammo_gun, the gun empty; at least one pull falls in HOOK_OUT and
// four in REELING. Once p1 reads it LOADED with its round the next pull fires. Then p1 gets on the
// line and the trigger is pulled for 3 s with the gun in hand: nothing launches and p1 stays on
// the line. The dry click each pull plays is the user's in G7.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;

["in flight and reeling the trigger launches nothing, and once back it fires", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    [_unit, _top, _fy, 12, 0, 180] call (_m4 get "standAt");
    ["p1", _unit] call (_m4 get "loaded");
    ["p1", { (currentWeapon player) isEqualTo "agh_gun" || { player selectWeapon "agh_gun"; false } }, "the gun is in hand", 15] call skd_fnc_waitUntil;
    private _sky = ["p1", { (getPosASL player) vectorAdd [0, -25, 46.5] }] call skd_fnc_on;
    ["p1", { [player, _this select 0] call ((call skd_lib_acceptance_m04) get "arm"); [player] call ((call skd_lib_acceptance_m04) get "trigger") }, [_sky]] call skd_fnc_on;
    ["p1", { count acc_m04_shots >= 2 }, "the gun fires a second time once its hook is back", 25] call skd_fnc_tryWaitUntil;
    private _r = ["p1", { call ((call skd_lib_acceptance_m04) get "triggerStop") }] call skd_fnc_on;
    _r params ["_pulls", "_shots"];
    ["pulls [tick, gun state p1 reads, rounds, current weapon, climb state]; shots [tick]", [_pulls, _shots]] call skd_fnc_evidence;
    [count _shots, ">=", 1, "the first pull fires the loaded gun"] call skd_fnc_expect;
    private _t1 = (_shots select 0) select 0;
    private _t2 = if (count _shots > 1) then { (_shots select 1) select 0 } else { 1e12 };
    private _out = _pulls select { (_x select 0) > _t1 + 0.01 && { (_x select 0) < _t2 - 0.01 } };
    private _outShots = _shots select { (_x select 0) > _t1 + 0.01 && { (_x select 0) < _t2 - 0.01 } };
    [count (_out select { (_x select 1) isEqualTo "HOOK_OUT" }), ">=", 1, "the trigger is pulled while the hook is in flight"] call skd_fnc_expect;
    [count (_out select { (_x select 1) isEqualTo "REELING" }), ">=", 4, "the trigger is pulled while the hook reels in"] call skd_fnc_expect;
    [_outShots, "==", [], "while the hook is out nothing launches"] call skd_fnc_expect;
    [(_out select { (_x select 1) in ["HOOK_OUT", "REELING"] && { (_x select 2) != 0 } }), "==", [], "while the hook is out the gun holds no round"] call skd_fnc_expect;
    [count _shots, ">=", 2, "once the hook is back the trigger fires the gun again"] call skd_fnc_expect;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;

["on the line the trigger launches nothing", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
    ["p1", { [player] call ((call skd_lib_acceptance_m04) get "trigger") }] call skd_fnc_on;
    [3] call (_m4 get "pass");
    private _r = ["p1", { call ((call skd_lib_acceptance_m04) get "triggerStop") }] call skd_fnc_on;
    ["on the line: pulls [tick, gun state, rounds, current weapon, climb state]; shots", _r] call skd_fnc_evidence;
    [count (_r select 0), ">=", 8, "the trigger is pulled on the line"] call skd_fnc_expect;
    [_r select 1, "==", [], "on the line nothing launches"] call skd_fnc_expect;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }, "==", ["HOLDING", _line], "p1 stays on the line", 3, [_line]] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_gunState", ""] }, "==", "ON_LINE", "the gun stays ON_LINE", 3, [_unit]] call skd_fnc_expectOn;
}, [_top, _fy, _unit]] call skd_fnc_step;
