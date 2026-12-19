// @check US-003-3 With the gun in hand, climbing up and down by motor changes the stamina by nothing, a heavy load climbs as fast as none, and a climber with no stamina left still goes up
// @tags acceptance acceptance-m17 US-003 GUN-07 CLB-04
// @setups sp-cba
// @timeout 240
//
// US-003 criterion 3, GUN-07 and CLB-04's "climbing by the grapple gun's motor neither drains
// nor recovers it". Without ACE's fatigue, the game's stamina (docs/climbing.md, "Stamina and
// load"). p1 hangs on the long placed rope of M00's 18 m face with the gun in hand, its stamina
// set to 30 of 60, so a drain or a recovery shows either way.
// 1. It climbs down by motor for 3 s and up for 2 s: each at agh_speedMotor within 10 %, and its
//    stamina over the climbing rows moves by no more than 0.5 (a drain of half the sprint's rate
//    would take 1.5 in 3 s, standing still's recovery 3).
// 2. Loaded to load 0.8, which slows a hand climb to the load factor floor, it climbs down for
//    3 s by motor, at agh_speedMotor within 10 %, as fast as with no load.
// 3. Its stamina set to 0, it climbs up for 2 s: it goes up, at agh_speedMotor within 10 %, and
//    no agh_refused "noStamina" comes.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "placed")) params ["_top", "_a"];
private _speed = ["p1", { agh_speedMotor }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;

["by motor the stamina stays where it is", {
    params ["_speed"];
    ["p1", { player setStamina 30; true }] call skd_fnc_on;
    private _down = ["agh_climbDown", 3, ["CLIMBING_DOWN"]] call ((call skd_lib_acceptance_m17) get "climb");
    private _up = ["agh_climbUp", 2, ["CLIMBING_UP"]] call ((call skd_lib_acceptance_m17) get "climb");
    ["down and up by motor: [rate, states, stamina first, last, least, most]", [_down, _up]] call skd_fnc_evidence;
    {
        _x params ["_r", "_label"];
        [abs (((_r select 0) select 0) - _speed), "<=", 0.1 * _speed, format ["p1 climbs %1 at the motor speed, %2 m/s, within 10 %%", _label, _speed]] call skd_fnc_expect;
        [count (_r select 2), "==", 4, format ["the log holds p1 climbing %1", _label]] call skd_fnc_expect;
        [((_r select 2) select 3) - ((_r select 2) select 2), "<=", 0.5, format ["p1's stamina moves by no more than 0.5 climbing %1 by motor", _label]] call skd_fnc_expect;
    } forEach [[_down, "down"], [_up, "up"]];
}, [_speed]] call skd_fnc_step;

["a heavy load climbs as fast as none", {
    params ["_speed"];
    private _load = ["p1", { [0.8] call ((call skd_lib_acceptance_m02) get "load") }] call skd_fnc_on;
    ["the load", _load] call skd_fnc_evidence;
    [_load, ">=", 0.7, "p1 carries a heavy load (the check's staging)"] call skd_fnc_expect;
    private _down = ["agh_climbDown", 3, ["CLIMBING_DOWN"]] call ((call skd_lib_acceptance_m17) get "climb");
    ["down by motor loaded: [rate, states, stamina]", _down] call skd_fnc_evidence;
    [abs (((_down select 0) select 0) - _speed), "<=", 0.1 * _speed, format ["p1 loaded %1 climbs down at the motor speed, %2 m/s, within 10 %%", _load, _speed]] call skd_fnc_expect;
    ["p1", { [0] call ((call skd_lib_acceptance_m02) get "load") }] call skd_fnc_on;
}, [_speed]] call skd_fnc_step;

["with no stamina left p1 still goes up by motor", {
    params ["_speed"];
    ["p1", { acc_m02_refused = []; player setStamina 0; true }] call skd_fnc_on;
    private _up = ["agh_climbUp", 2, ["CLIMBING_UP"]] call ((call skd_lib_acceptance_m17) get "climb");
    private _ref = ["p1", { acc_m02_refused }] call skd_fnc_on;
    ["up by motor at no stamina: [rate, states, stamina]; refusals", [_up, _ref]] call skd_fnc_evidence;
    [abs (((_up select 0) select 0) - _speed), "<=", 0.1 * _speed, format ["p1 with no stamina climbs up at the motor speed, %1 m/s, within 10 %%", _speed]] call skd_fnc_expect;
    [_ref select { ((_x select 1) select 1) isEqualTo "noStamina" }, "==", [], "no out of stamina refusal comes"] call skd_fnc_expect;
}, [_speed]] call skd_fnc_step;
