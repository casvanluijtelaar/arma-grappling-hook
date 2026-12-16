// @check US-008-3 Leaving the rope by letting go, by reaching the ground or by climbing over, p1 holds the weapon it last held on the rope, in the game's own state of it, and can fire it
// @tags acceptance acceptance-m05 US-008 CLB-09 CLB-07 CLB-08
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300
//
// US-008 criterion 3, CLB-09: leaving the rope, by climbing over, reaching the ground or letting
// go, keeps the weapon held last on the rope. In each case p1 gets on with one weapon and switches
// to the other on the rope, so the weapon it leaves with is the one it last held, not the one it
// got on with. Leaving puts it in the game's standing state of that weapon, or for a climb over
// the crouching one (docs/climbing.md, "Weapons on the rope"); a round of it then fires.
//
// 1. Let go 2 m above the ground: got on with the rifle, last held the pistol.
// 2. Reaching the ground climbing down: got on with the pistol, last held the rifle.
// 3. Climbing over at the top: got on with the rifle, last held the pistol; then got on with the
//    pistol, last held the rifle.

private _acc = call skd_lib_acceptance_m05;
private _m0 = call skd_lib_acceptance_m00;
(call (_acc get "begin")) params ["_top", "_anchor"];

["let go holding the pistol", {
    private _acc = call skd_lib_acceptance_m05;
    private _m0 = call skd_lib_acceptance_m00;
    ["rfl"] call (_acc get "takeOff");
    call (_m0 get "getOnBelow");
    [2] call (_m0 get "climbTo");
    ["rfl", "got on below"] call (_acc get "expectUp");
    ["pst"] call (_acc get "switchOn");
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 lets go", 3] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["pst", "a let go"] call (_acc get "expectHolds");
}] call skd_fnc_step;

["reach the ground holding the rifle", {
    private _acc = call skd_lib_acceptance_m05;
    private _m0 = call skd_lib_acceptance_m00;
    ["pst"] call (_acc get "takeOff");
    call (_m0 get "getOnBelow");
    [2] call (_m0 get "climbTo");
    ["pst", "got on below"] call (_acc get "expectUp");
    ["rfl"] call (_acc get "switchOn");
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 climbs down to the ground and is off the rope", 20] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 stands on the ground", 10] call skd_fnc_waitUntil;
    ["rfl", "reaching the ground"] call (_acc get "expectHolds");
}] call skd_fnc_step;

private _over = {
    params ["_on", "_last", "_top"];
    private _acc = call skd_lib_acceptance_m05;
    [_on] call (_acc get "takeOff");
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    [_on, "at the top"] call (_acc get "expectUp");
    [_last] call (_acc get "switchOn");
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 climbs over and is off the rope", 10] call skd_fnc_expectOn;
    ["p1", { (getPosASL player) select 1 > 124.75 && { vectorMagnitude velocity player < 0.05 } }, "p1 is on the top behind the lip, still", 10] call skd_fnc_waitUntil;
    [_last, "a climb over", true] call (_acc get "expectHolds");
};

// The rope's foot is out of reach after a climb over only from the ground; p1 goes back up by
// the top. M00's getOnTop puts p1 at the top.
["climb over holding the pistol", { _this call (_this select 3) }, ["rfl", "pst", _top, _over]] call skd_fnc_step;
["climb over holding the rifle", { _this call (_this select 3) }, ["pst", "rfl", _top, _over]] call skd_fnc_step;
