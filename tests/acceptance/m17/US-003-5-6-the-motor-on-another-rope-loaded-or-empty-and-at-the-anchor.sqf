// @check US-003-5 With the gun in hand, empty or loaded, the motor climbs a rope placed by hand as it climbs the gun's own, and at the anchor the climber hangs until they climb down or climb over
// @tags acceptance acceptance-m17 US-003 GUN-07 CLB-06
// @setups sp-cba
// @timeout 240
//
// US-003 criteria 5 and 6 and GUN-07's "on every rope, whatever put it up". p1 hangs on the long
// rope placed by hand on M00's 18 m face, the gun in hand:
// 1. The gun empty, it climbs down by motor 2.5 s: at agh_speedMotor within 10 %.
// 2. It loads a hook into the gun on the rope with the reload key (agh_fnc_gunReload) and climbs
//    down 2.5 s: at agh_speedMotor within 10 %.
// 3. It climbs up by motor until it stops at the anchor, AT_TOP (CLB-06); it is AT_TOP still 4 s
//    later, its feet within 0.05 m of where they stopped.
// 4. Climb down takes it down off the top (CLIMBING_DOWN); climbed back up, AT_TOP again, climb
//    over steps it over onto the top, OFF and crouched there.

private _m17 = call skd_lib_acceptance_m17;
([["agh_hook_short"]] call (_m17 get "placed")) params ["_top", "_a"];
private _speed = ["p1", { agh_speedMotor }] call skd_fnc_on;
// The hook waits out of the inventory until the gun is to be loaded.
["p1", { player removeMagazine "agh_hook_short"; true }] call skd_fnc_on;

["the gun empty, the motor climbs the placed rope", {
    params ["_speed"];
    ["p1", { [handgunMagazine player, player ammo "agh_gun"] }, "==", [[], 0], "the gun is empty", 3] call skd_fnc_expectOn;
    private _r = ["agh_climbDown", 2.5, ["CLIMBING_DOWN"]] call ((call skd_lib_acceptance_m17) get "climb");
    ["down with the gun empty: [rate, states, stamina]", _r] call skd_fnc_evidence;
    [abs (((_r select 0) select 0) - _speed), "<=", 0.1 * _speed, format ["with the gun empty p1 climbs down at the motor speed, %1 m/s, within 10 %%", _speed]] call skd_fnc_expect;
}, [_speed]] call skd_fnc_step;

["the gun loaded on the rope, the motor climbs the placed rope", {
    params ["_speed"];
    ["p1", { player addMagazine "agh_hook_short"; true }] call skd_fnc_on;
    private _in = call ((call skd_lib_acceptance_m17) get "load");
    [_in, "==", ["agh_hook_short"], "p1 loads the gun on the rope"] call skd_fnc_expect;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1 is still on the rope", 2] call skd_fnc_expectOn;
    private _r = ["agh_climbDown", 2.5, ["CLIMBING_DOWN"]] call ((call skd_lib_acceptance_m17) get "climb");
    ["down with the gun loaded: [rate, states, stamina]", _r] call skd_fnc_evidence;
    [abs (((_r select 0) select 0) - _speed), "<=", 0.1 * _speed, format ["with the gun loaded p1 climbs down at the motor speed, %1 m/s, within 10 %%", _speed]] call skd_fnc_expect;
}, [_speed]] call skd_fnc_step;

["at the anchor p1 hangs until it chooses", {
    params ["_top"];
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 climbs up to the anchor and stops AT_TOP", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    [4, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player] }] call skd_fnc_on;
    ["at the top: [climb state, feet] 4 s on; feet when it stopped", [_r, _p0]] call skd_fnc_evidence;
    [_r select 0, "==", "AT_TOP", "p1 is AT_TOP 4 s later"] call skd_fnc_expect;
    [(_r select 1) distance _p0, "<", 0.05, "p1 hangs still at the top"] call skd_fnc_expect;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "CLIMBING_DOWN" }, "climb down takes p1 down from the top", 3] call skd_fnc_waitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 climbs back up to the top", 10] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "climb over takes p1 off the rope", 10] call skd_fnc_waitUntil;
    ["p1", { vectorMagnitude velocity player < 0.05 }, "p1 comes to rest over the lip", 5] call skd_fnc_waitUntil;
    private _o = ["p1", { [getPosASL player, stance player] }] call skd_fnc_on;
    ["over: [feet, stance]", _o] call skd_fnc_evidence;
    [((_o select 0) select 1) > 124.75 && { abs (((_o select 0) select 2) - _top) < 0.3 }, "==", true, "p1 is over the lip on the top"] call skd_fnc_expect;
    [_o select 1, "==", "CROUCH", "p1 ends crouched on the top"] call skd_fnc_expect;
}, [_top]] call skd_fnc_step;
