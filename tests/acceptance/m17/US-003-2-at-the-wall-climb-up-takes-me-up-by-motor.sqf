// @check US-003-2 Tied on foot, the climb keys walk the shooter away from the wall and do nothing to the rope; at the wall climb up takes them up the rope at the motor speed while held, and releasing it holds them still
// @tags acceptance acceptance-m17 US-003 US-077 GUN-02 GUN-07 CTL-01
// @setups sp-cba
// @timeout 180
//
// US-003 criterion 2 and US-077 criterion 2, with GUN-02's "Going up" and GUN-07's motor. p1 is
// tied on foot to the short hook's rope, 10 m south of the 9 m face (the "wall" scene).
// 1. Away from the wall p1 holds the climb up key (agh_climbUp) for 1.5 s: p1 stays ON_FOOT,
//    off the rope's hang, its feet on the ground, as the key only walks it there (GUN-02).
// 2. p1 walks to the wall by the game's own movement (tests/acceptance/docs/m17-suite.md,
//    "Walking") until its feet are within 1 m of the face, still ON_FOOT, and stops.
// 3. It holds climb up 4 s: it is on the rope, CLIMBING_UP, the length above its hip shortening
//    at agh_speedMotor within 10 %, read from 0.3 s after the climb starts to the release
//    (spec/04, section 1, "The grapple gun as a check times it"), in the motor's climbing state
//    agh_rope_up_gun_<pace> (docs/climbing.md, "Weapons on the rope").
// 4. Released, p1 holds still: HOLDING, its feet within 0.05 m of where they were over the next
//    second.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "tied")) params ["_top", "_fy", "_g", "_a"];

["away from the wall the climb up key does nothing to the rope", {
    params ["_a", "_g"];
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    [1.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player, isTouchingGround player] }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["away from the wall with climb up held: [climb state, rope, feet, on the ground]; feet before", [_r, _p0]] call skd_fnc_evidence;
    [_r select [0, 2], "==", ["ON_FOOT", _a], "p1 stays tied on foot"] call skd_fnc_expect;
    [abs (((_r select 2) select 2) - (_p0 select 2)), "<", 0.1, "p1's feet stay on the ground"] call skd_fnc_expect;
}, [_a, _g]] call skd_fnc_step;

["p1 walks to the wall", {
    params ["_fy"];
    private _w = [0, { ((getPosASL player) select 1) >= (_this select 0) - 1.0 }, 20, [_fy]] call ((call skd_lib_acceptance_m17) get "walkUntil");
    private _r = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    ["at the wall: [feet, climb state]", _r] call skd_fnc_evidence;
    [_w select 0, "==", true, "p1 walks to within 1 m of the face tied on foot"] call skd_fnc_expect;
    [_r select 1, "==", "ON_FOOT", "p1 is still tied on foot at the wall"] call skd_fnc_expect;
    ["p1", { vectorMagnitude velocity player < 0.05 }, "p1 stands still at the wall", 5] call skd_fnc_waitUntil;
}, [_fy]] call skd_fnc_step;

["at the wall climb up takes p1 up at the motor speed", {
    private _speed = ["p1", { agh_speedMotor }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log"); call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    (["agh_climbUp", 4] call ((call skd_lib_acceptance_m04) get "ride")) params ["_t0", "_t1"];
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["CLIMBING_UP"]]] call skd_fnc_on;
    private _states = ["p1", { call ((call skd_lib_acceptance_m05) get "statesStop") }] call skd_fnc_on;
    ["the climb: [m/s, s, m, rows, off the line, climb states, first, last]; the states [tick, state, weapon, climb state]", [_r, _states]] call skd_fnc_evidence;
    [count (_r select 5) > 0 && { "CLIMBING_UP" in (_r select 5) }, "==", true, "p1 is on the rope climbing up"] call skd_fnc_expect;
    [abs ((_r select 0) - _speed), "<=", 0.1 * _speed, format ["p1 climbs at the motor speed, %1 m/s, within 10 %%", _speed]] call skd_fnc_expect;
    [_states findIf { ((_x select 1) select [0, 15]) isEqualTo "agh_rope_up_gun" }, ">=", 0, "p1 climbs in the motor's climbing state agh_rope_up_gun_<pace>"] call skd_fnc_expect;
}] call skd_fnc_step;

["released, p1 holds still", {
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 holds on", 3] call skd_fnc_waitUntil;
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _p1 = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    ["held: feet at the release and 1 s on, climb state", [_p0, _p1]] call skd_fnc_evidence;
    [(_p1 select 0) distance _p0, "<", 0.05, "p1 holds still where it released the key"] call skd_fnc_expect;
    [_p1 select 1, "==", "HOLDING", "p1 is HOLDING"] call skd_fnc_expect;
}] call skd_fnc_step;
