// @check US-003-1 Fired loaded at an edge within range, the gun's hook catches and puts the shooter on its line where they fired from
// @tags acceptance acceptance-m04 US-003 GUN-01 GUN-02 GUN-06
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-003 criterion 1. p1, with the gun loaded, stands on the ground 6 m south of the face of a
// 9 m block and fires at the face 0.3 m below its lip, some 9.5 m away, within the gun's 40 m.
// The server decides a catch, agh_decided [p1, agh_gun_hook, "catch", ""], puts a line anchor on
// the lip and has the gun ON_LINE. The line anchor carries (spec/07-tech-stack.md, 6.4) holder
// and shooter p1, item agh_gun_hook, source "gun", its bottom where p1's hands were at the shot
// (within 0.6 m of p1's drawn right hand then) and its length the line from there to where a rider
// hangs at the top, 0.31 m out from the lip and 0.2 m below it (docs/grapple-gun.md, "Riding the
// line"), within 0.5 m; p1's machine reads the same. p1 is on the line where it fired from: its
// machine has it HOLDING with agh_onRope the line anchor, as the server does, its feet within
// 0.5 m across and 0.6 m up or down of where they were at the shot. The line is no rope: the rope
// count does not change. The key hint is the user's in G7 (hints are not readable from SQF,
// tests/acceptance/docs/m02-suite.md).

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
private _count = ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }] call skd_fnc_on;
([_top, _fy] call (_m4 get "onLine")) params ["_line", "_shot", "_dec", "_feet"];

["the server decides a catch and puts the line up from the lip", {
    params ["_line", "_shot", "_dec", "_unit", "_top", "_fy", "_count"];
    private _m4 = call skd_lib_acceptance_m04;
    [_dec, "==", [_unit, "agh_gun_hook", "catch", ""], "agh_decided [p1, agh_gun_hook, catch, no reason]"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) }, "==", "ON_LINE", "the server has the gun ON_LINE", 5, [_unit]] call skd_fnc_expectOn;
    private _s = ["server", { _this call ((call skd_lib_acceptance_m04) get "lineState") }, [_line]] call skd_fnc_on;
    private _fire = _shot select 0;
    private _topHang = [100, _fy - 0.31, _top - 0.2];
    ["the line on the server: [up, holder, shooter, length, bottom, item, source, facing, position]; p1's hand at the shot; where a rider hangs at the top", [_s, _fire select 4, _topHang]] call skd_fnc_evidence;
    [_s select [0, 3], "==", [true, _unit, _unit], "the line is up with p1 as its holder and shooter"] call skd_fnc_expect;
    [_s select [5, 2], "==", ["agh_gun_hook", "gun"], "the line's item is agh_gun_hook and its source gun"] call skd_fnc_expect;
    [(_s select 4) distance (_fire select 4), "<", 0.6, "the line's bottom is where p1's hands were when it fired"] call skd_fnc_expect;
    _topHang set [0, (_s select 8) select 0];
    private _len = (_s select 4) distance _topHang;
    [abs ((_s select 3) - _len), "<", 0.5, format ["the line's length is from its bottom to the top, %1 m", _len]] call skd_fnc_expect;
    [abs (((_s select 8) select 1) - _fy) < 0.5 && { abs (((_s select 8) select 2) - _top) < 0.5 }, "==", true, "the line anchor is on the lip"] call skd_fnc_expect;
    ["p1", { _this call ((call skd_lib_acceptance_m04) get "sameLine") }, "==", [], "p1 reads the line's state as the server has it (what differs, if anything)", 5, [_line, _s]] call skd_fnc_expectOn;
    ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", _count, "the line is not counted as a rope", 3] call skd_fnc_expectOn;
}, [_line, _shot, _dec, _unit, _top, _fy, _count]] call skd_fnc_step;

["p1 is on the line where it fired from", {
    params ["_line", "_feet", "_unit"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }, "==", ["HOLDING", _line], "p1's machine has it HOLDING on the line", 5, [_line]] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_onRope", objNull] }, "==", _line, "the server has p1 on the line", 5, [_unit]] call skd_fnc_expectOn;
    ["p1", { (player getVariable ["agh_gunState", ""]) }, "==", "ON_LINE", "p1 reads its gun ON_LINE", 5] call skd_fnc_expectOn;
    private _now = ["p1", { getPosASL player }] call skd_fnc_on;
    ["p1's feet at the shot and on the line", [_feet, _now]] call skd_fnc_evidence;
    [(_now select [0, 2]) distance2D (_feet select [0, 2]), "<", 0.5, "p1 is on the line where it stood when it fired, across"] call skd_fnc_expect;
    [abs ((_now select 2) - (_feet select 2)), "<", 0.6, "p1 is on the line where it stood when it fired, in height"] call skd_fnc_expect;
}, [_line, _feet, _unit]] call skd_fnc_step;
