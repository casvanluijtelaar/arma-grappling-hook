// @check US-052-2 With the commanding menu hidden by the mission, every rope action and key still works, and none opens the commanding menu
// @tags acceptance acceptance-m03 US-052 CTL-03 CTL-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300
//
// US-052 criterion 2 and CTL-03 "when the commanding menu is hidden. No action is in the
// commanding menu." A mission script on p1's machine hides the commanding menu every frame
// (showCommandingMenu "") and notes any frame it finds one open. p1 then uses every action and
// key as US-046-1-2 does: get on and retrieve offered at the foot, get on from the menu, climb up,
// climb down, slide, move right and left, push off, let go, and climb over at the top. Each does
// what it does with the menu shown, and no commanding menu opened meanwhile.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
[[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
["p1", {
    acc_m03_menus = [];
    acc_m03_hideEh = addMissionEventHandler ["EachFrame", {
        if (commandingMenu isNotEqualTo "") then { acc_m03_menus pushBackUnique commandingMenu; showCommandingMenu "" };
    }];
    true
}] call skd_fnc_on;
[{ if (!isNil "acc_m03_hideEh") then { removeMissionEventHandler ["EachFrame", acc_m03_hideEh]; acc_m03_hideEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["every action and key with the commanding menu hidden", {
    params ["_top", "_anchor", "_m3"];
    private _r = [_top, _anchor] call (_m3 get "everyKey");
    private _menus = ["p1", { acc_m03_menus }] call skd_fnc_on;
    ["[what, held, reading] for each action and key; commanding menus found open", [_r, _menus]] call skd_fnc_evidence;
    { [_x select 1, "==", true, _x select 0] call skd_fnc_expect } forEach _r;
    [count _r, "==", 11, "every action and key was tried"] call skd_fnc_expect;
    [_menus, "==", [], "no action or key opened a commanding menu"] call skd_fnc_expect;
}, [_top, _anchor, _m3]] call skd_fnc_step;
