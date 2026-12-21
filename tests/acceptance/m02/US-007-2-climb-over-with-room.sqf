// @check US-007-2 With room above the lip, climb over at the top ends with p1 crouched on the top, holding the weapon it held on the rope, and the rope free
// @tags acceptance acceptance-m02 US-007 CLB-06 CLB-08 CLB-09 CTL-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-007 criterion 2, CLB-08. p1 climbs from mid-rope to the top, AT_TOP, and presses the climb
// over key, Ctrl+C by default (agh_climbOver). It goes through CLIMBING_OVER, and ends off the
// rope, OFF, crouched on the top behind the lip, with the weapon it held on the rope in its hands;
// the server has the rope free, and it hangs from the hook's eye at the lip as before (ROPE-05,
// M17-019 round). Then, as a second case,
// p1 holds its pistol on the rope and keeps it over the top.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

private _over = {
    params ["_top", "_anchor"];
    private _w = ["p1", { currentWeapon player }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 climbs over and is off the rope", 10] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest after the climb over", 10] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_a"];
        private _states = [];
        { if !((_x select 1) in _states) then { _states pushBack (_x select 1) } } forEach acc_m02_log;
        [_states, stance player, currentWeapon player, getPosASL player, isNull (player getVariable ["agh_onRope", objNull])]
    }, [_anchor]] call skd_fnc_on;
    ["the climb over: states it went through, stance, weapon in hand, feet ASL, off the rope", [_w, _r]] call skd_fnc_evidence;
    [("CLIMBING_OVER" in (_r select 0)), "==", true, "p1 goes through CLIMBING_OVER"] call skd_fnc_expect;
    [_r select 1, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [_r select 2, "==", _w, "p1 holds the weapon it held on the rope"] call skd_fnc_expect;
    [abs (((_r select 3) select 2) - _top) < 0.3 && { ((_r select 3) select 1) > 124.75 }, "==", true, "p1 is on the top, behind the lip"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope free", 5, [_anchor]] call skd_fnc_expectOn;
    // The rope's first drawn point is the bare hook's eye, 0.05 m above the lip to 0.6 m below it
    // (ROPE-05; tests/acceptance/docs/m01-suite.md, "hangs"), and the rope runs down from there.
    ["p1", { private _p = (_this select 0) getVariable ["agh_ropeDrawn", []]; count _p > 2 && { ((_p select 0) select 2) > (_this select 1) - 0.6 } && { ((_p select 0) select 2) < (_this select 1) + 0.05 } && { ((_p select 2) select 2) < ((_p select 0) select 2) } }, "==", true, "the rope hangs from the hook's eye at the lip down the face", 5, [_anchor, _top]] call skd_fnc_expectOn;
};

["climb up to the top and climb over with the rifle", {
    params ["_top", "_anchor", "_over"];
    [_top - 3.5] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 reaches the top", 30] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    [_top, _anchor] call _over;
}, [_top, _anchor, _over]] call skd_fnc_step;

["climb over with the pistol", {
    params ["_top", "_anchor", "_over"];
    ["p1", { if (handgunWeapon player isEqualTo "") then { player addWeapon "hgun_P07_F" }; player selectWeapon (handgunWeapon player); true }] call skd_fnc_on;
    ["p1", { currentWeapon player isEqualTo handgunWeapon player }, "p1 holds its pistol", 10] call skd_fnc_waitUntil;
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    ["p1", { currentWeapon player isEqualTo handgunWeapon player }, "p1 still holds its pistol on the rope", 5] call skd_fnc_waitUntil;
    [_top, _anchor] call _over;
}, [_top, _anchor, _over]] call skd_fnc_step;
