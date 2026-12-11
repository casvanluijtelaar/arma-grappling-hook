// @check US-004-3 Once the line has reeled in after getting off, the gun fires again, catches and puts the shooter on a new line
// @tags acceptance acceptance-m04 US-004 GUN-03 ITM-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-004 criterion 3. p1 gets on the line, rides up 1 s and rides down to the ground, which reels
// the line in (US-004-2-2). Once the server has the gun LOADED, p1's gun holds one round, from
// nothing in p1's inventory (the kit carries no spare hook), and p1 fires again from the same
// place at the same lip: the server decides a catch and p1 is on a new line, the old one gone.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;

["p1 gets off the line and the hook comes back", {
    params ["_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_climbUp", 1] call (_m4 get "ride");
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 rides down to the ground and off the line", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", _unit] call (_m4 get "loaded");
    ["p1", { [player ammo "agh_gun", "agh_gun_hook" in magazines player] }, "==", [1, false], "the gun holds its hook, and p1 carries no spare", 5] call skd_fnc_expectOn;
}, [_unit]] call skd_fnc_step;

["the gun fires again and catches", {
    params ["_line", "_unit", "_top", "_fy"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { isNull (_this select 0) }, "the first line is gone", 5, [_line]] call skd_fnc_waitUntil;
    ([_top, _fy] call (_m4 get "onLine")) params ["_line2", "", "_dec"];
    [_dec select [0, 3], "==", [_unit, "agh_gun_hook", "catch"], "the second shot catches"] call skd_fnc_expect;
    [_line2 isNotEqualTo _line, "==", true, "p1 is on a new line"] call skd_fnc_expect;
    ["server", { [count (allMissionObjects "agh_line_anchor"), (_this select 0) getVariable ["agh_gunState", ""]] }, "==", [1, "ON_LINE"], "the server has one line out and the gun ON_LINE", 5, [_unit]] call skd_fnc_expectOn;
}, [_line, _unit, _top, _fy]] call skd_fnc_step;
