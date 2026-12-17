// @check US-008-1 Getting on with the rifle or the sidearm in hand, p1 holds it up on the rope, keeps it up while it climbs, and holds it up when it holds still
// @tags acceptance acceptance-m05 US-008 CLB-03 CLB-09
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-008 criterion 1, CLB-09: getting on keeps the weapon in hand. docs/climbing.md, "Weapons on
// the rope": holding still with the feet on the wall the weapon is up in agh_rope_rfl or agh_rope_pst,
// and climbing it stays up, in the climbing states of that weapon, agh_rope_down_<kind>_<pace>
// (docs/animations.md, "The states").
// p1 gets on from the top with its rifle in hand, climbs down 3 m and holds still; then climbs
// back up, climbs over, and gets on again with its pistol in hand and does the same.

private _acc = call skd_lib_acceptance_m05;
private _m2 = call skd_lib_acceptance_m02;
(call (_acc get "begin")) params ["_top", "_anchor"];

private _case = {
    params ["_kind", "_top"];
    private _acc = call skd_lib_acceptance_m05;
    private _m2 = call skd_lib_acceptance_m02;
    [_kind] call (_acc get "takeOff");
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    [_kind, "on getting on at the top"] call (_acc get "expectUp");
    ["p1", { call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    [_top - 3, "down"] call (_m2 get "holdAt");
    private _log = ["p1", { call ((call skd_lib_acceptance_m05) get "statesStop") }] call skd_fnc_on;
    [format ["climbing down with the %1: [tick, state, weapon, climb state] at each change", _kind], _log] call skd_fnc_evidence;
    private _w = ["p1", { [player, _this select 0] call ((call skd_lib_acceptance_m05) get "weaponOf") }, [_kind]] call skd_fnc_on;
    private _climb = _log select { (_x select 3) isEqualTo "CLIMBING_DOWN" };
    [count _climb, ">", 0, format ["p1 climbs down with its %1", _kind]] call skd_fnc_expect;
    [_log findIf { (_x select 2) isNotEqualTo _w }, "==", -1, format ["the %1 stays the weapon in hand all the way down", _kind]] call skd_fnc_expect;
    [_log findIf { (_x select 3) isEqualTo "OFF" }, "==", -1, "p1 stays on the rope"] call skd_fnc_expect;
    [_climb findIf { ((_x select 1) select [0, 9]) isNotEqualTo "agh_rope_" }, "==", -1, "climbing, p1 is in the mod's own rope states"] call skd_fnc_expect;
    [_climb findIf { !(("_" + _kind) in (_x select 1)) }, "==", -1, format ["climbing, p1 is in states with the %1 up", _kind]] call skd_fnc_expect;
    [_climb findIf { (("agh_rope_down_" + _kind) in (_x select 1)) }, ">=", 0, format ["p1 walks down the wall in the climbing state of its %1, agh_rope_down_%1", _kind]] call skd_fnc_expect;
    [_kind, "holding still after the climb"] call (_acc get "expectUp");
    // Back up to the top and over it, so the next case starts on the top.
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 climbs back up to the top", 30] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    [_kind, "at the top after climbing up"] call (_acc get "expectUp");
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 climbs over onto the top", 10] call skd_fnc_expectOn;
};

["get on with the rifle in hand", { _this call (_this select 2) }, ["rfl", _top, _case]] call skd_fnc_step;
["get on with the pistol in hand", { _this call (_this select 2) }, ["pst", _top, _case]] call skd_fnc_step;
