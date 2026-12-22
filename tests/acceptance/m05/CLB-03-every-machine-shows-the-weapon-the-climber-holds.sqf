// @check CLB-03 Every other machine shows p1 on the rope in the state of the weapon it holds up, through a switch, and in the game's state of that weapon once it climbs over
// @tags acceptance acceptance-m05 CLB-03 CLB-09 PLAT-04 US-008
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba
// @timeout 180
//
// CLB-03 and US-008 as other machines see them. docs/animations.md, "Every machine shows the
// climber's state": the climber's machine sends each rope state it reaches, and the game state it
// leaves the rope in, through the server to every other machine. So every other machine, the
// server and the headless client in dedicated-hc-*, the server and the second player p2 in
// dedicated-two-cba (DEF-07), shows p1 in the state p1's own machine has it in: agh_rope_rfl with
// the rifle up at rest with the feet on the wall, agh_rope_pst after the switch to the pistol, and
// the game's crouching state of the pistol after the climb over (CLB-09).

private _acc = call skd_lib_acceptance_m05;
private _m2 = call skd_lib_acceptance_m02;
(call (_acc get "begin")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;

private _seen = {
    params ["_unit", "_what"];
    private _own = ["p1", { animationState player }] call skd_fnc_on;
    private _others = ["server"] + ((call skd_fnc_machines) - ["server", "p1"]);
    [_others, { animationState (_this select 0) }, "==", _own, format ["%1 show p1 in %2, as p1's machine (%3)", _others joinString " and ", _own, _what], 5, [_unit]] call skd_fnc_expectEach;
};

["rifle up on the rope", {
    params ["_top", "_unit", "_seen"];
    private _acc = call skd_lib_acceptance_m05;
    ["rfl"] call (_acc get "takeOff");
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    [_top - 3, "down"] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["rfl", "at rest 3 m below the top"] call (_acc get "expectUp");
    [_unit, "the rifle up"] call _seen;
}, [_top, _unit, _seen]] call skd_fnc_step;

["switch to the pistol", {
    params ["_top", "_unit", "_seen"];
    ["pst"] call ((call skd_lib_acceptance_m05) get "switchOn");
    [_unit, "the pistol up after the switch"] call _seen;
}, [_top, _unit, _seen]] call skd_fnc_step;

["climb over holding the pistol", {
    params ["_top", "_unit", "_seen"];
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 climbs up to the top", 30] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["pst", "at the top"] call ((call skd_lib_acceptance_m05) get "expectUp");
    [_unit, "the pistol up at the top"] call _seen;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 climbs over", 10] call skd_fnc_expectOn;
    ["p1", { (getPosASL player) select 1 > 124.75 && { vectorMagnitude velocity player < 0.05 } && { ((animationState player) select [0, 4]) isEqualTo "amov" } }, "p1 is crouched on the top, still", 10] call skd_fnc_waitUntil;
    [_unit, "crouched on the top after the climb over"] call _seen;
}, [_top, _unit, _seen]] call skd_fnc_step;
