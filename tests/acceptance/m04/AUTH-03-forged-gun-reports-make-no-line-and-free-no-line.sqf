// @check AUTH-03 A modified client's gun reports with no shot to answer, or malformed, put up no line, end no line and change no gun state
// @tags acceptance acceptance-m04 AUTH-03 GUN-04 GUN-06 ITM-04 GUN-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// docs/grapple-gun.md, "Firing and the decision": the server counts a report of the gun's hook only
// while it has the gun HOOK_OUT, and drops a report while the gun is not out, or a miss beyond the
// range with no shot to answer, with one AGH|refused line. p1's machine, a modified client, sends
// the server functions itself (spec/07-tech-stack.md, 6.5):
// 1. with the gun LOADED and no shot, agh_fnc_srvLanding with agh_gun_hook and a true touch on
//    the block's lip, and agh_fnc_srvGunMiss [p1]: within 4 s no decision, no line and the gun
//    still LOADED, with its round on p1's machine;
// 2. on the line (a real catch), agh_fnc_srvGunMiss [p1] and the same landing report: within 4 s
//    no decision, the line still up with p1 its holder, the gun ON_LINE and p1 on the line;
// 3. agh_fnc_srvGunMiss malformed: [], [objNull], ["p1"], [p1, 1], [1]: no script error on any
//    machine, no decision, no change to the line.
// Each dropped report's log line, AGH|refused|agh_fnc_srvLanding|<sender> or
// AGH|refused|agh_fnc_srvGunMiss|<sender>, is read after the run with shakedown logs and written
// in the coverage. Singleplayer is not named: no client is left to forge from.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
private _block = ["server", { (allMissionObjects "Land_VR_Block_04_F") select 0 }] call skd_fnc_on;
["p1", { acc_m04_forgeObj = objectFromNetId (_this select 0); !isNull acc_m04_forgeObj }, "==", true, "p1 has the block", 10, [netId _block]] call skd_fnc_expectOn;
private _touch = [_top, _fy] call (_m4 get "aimFace");

// (body) What the server holds: [decisions recorded, line anchors, the gun's state, the line's
// holder or "none"].
private _held = {
    params ["_unit"];
    [count (["server", "agh_decided"] call skd_fnc_events)] + (["server", {
        params ["_u"];
        private _l = allMissionObjects "agh_line_anchor";
        [count _l, _u getVariable ["agh_gunState", ""], if (_l isEqualTo []) then { "none" } else { (_l select 0) getVariable ["agh_holder", objNull] }]
    }, [_unit]] call skd_fnc_on)
};
private _send = "params ['_touch']; private _o = eyePos player; [player, 'agh_gun_hook', _o, _touch, [0, -1, 0], acc_m04_forgeObj, (vectorNormalized (_touch vectorDiff _o)) vectorMultiply 80] remoteExecCall ['agh_fnc_srvLanding', 2]; [player] remoteExecCall ['agh_fnc_srvGunMiss', 2]; true";

["with the gun loaded and no shot, a forged landing and a forged miss do nothing", {
    params ["_unit", "_touch", "_held", "_send", "_top", "_fy"];
    private _m4 = call skd_lib_acceptance_m04;
    [_unit, _top, _fy, 6, 0] call (_m4 get "standAt");
    ["p1", _unit] call (_m4 get "loaded");
    private _before = [_unit] call _held;
    ["p1", compile _send, [_touch]] call skd_fnc_on;
    [4] call (_m4 get "pass");
    private _after = [_unit] call _held;
    ["[decisions, lines, gun state, holder] before and 4 s after", [_before, _after]] call skd_fnc_evidence;
    [_after, "==", _before, "nothing changes: no decision, no line, the gun LOADED"] call skd_fnc_expect;
    [_after select 2, "==", "LOADED", "the gun stays LOADED"] call skd_fnc_expect;
    ["p1", { player ammo "agh_gun" }, "==", 1, "the gun still holds its hook", 3] call skd_fnc_expectOn;
}, [_unit, _touch, _held, _send, _top, _fy]] call skd_fnc_step;

["on the line, a forged miss and a forged landing do nothing", {
    params ["_unit", "_touch", "_held", "_send", "_top", "_fy"];
    private _m4 = call skd_lib_acceptance_m04;
    ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
    ["agh_climbUp", 1.5] call (_m4 get "ride");
    private _before = [_unit] call _held;
    ["p1", compile _send, [_touch]] call skd_fnc_on;
    [4] call (_m4 get "pass");
    private _after = [_unit] call _held;
    ["[decisions, lines, gun state, holder] before and 4 s after", [_before, _after]] call skd_fnc_evidence;
    [_after, "==", _before, "nothing changes on the line"] call skd_fnc_expect;
    [_after select [1, 3], "==", [1, "ON_LINE", _unit], "the line stays up with p1 its holder, the gun ON_LINE"] call skd_fnc_expect;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }, "==", ["HOLDING", _line], "p1 stays on the line", 3, [_line]] call skd_fnc_expectOn;
}, [_unit, _touch, _held, _send, _top, _fy]] call skd_fnc_step;

["malformed gun misses are dropped with no error", {
    params ["_unit", "_held"];
    private _m4 = call skd_lib_acceptance_m04;
    private _before = [_unit] call _held;
    ["p1", {
        { _x remoteExecCall ["agh_fnc_srvGunMiss", 2] } forEach [[], [objNull], ["p1"], [player, 1], [1]];
        true
    }] call skd_fnc_on;
    [4] call (_m4 get "pass");
    private _after = [_unit] call _held;
    ["[decisions, lines, gun state, holder] before and 4 s after the malformed misses", [_before, _after]] call skd_fnc_evidence;
    [_after, "==", _before, "malformed misses change nothing"] call skd_fnc_expect;
}, [_unit, _held]] call skd_fnc_step;
