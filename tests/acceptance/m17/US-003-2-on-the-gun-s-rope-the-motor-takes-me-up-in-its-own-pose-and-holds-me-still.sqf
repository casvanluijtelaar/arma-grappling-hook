// @check US-003-2 The shooter walks to the gun's rope and gets on with the gun in hand; climb up takes them up at the motor speed while held, in the motor's own pose and never a hand climb's, and releasing it holds them still with no bob
// @tags acceptance acceptance-m17 US-003 GUN-02 GUN-07 CTL-01 CTL-02 M17-011 M17-012
// @setups sp-cba
// @timeout 180
//
// US-003 criterion 2, GUN-02 (the shooter walks to the rope and gets on as on any rope) and
// GUN-07's motor and pose, read by spec/04, section 1, "The grapple gun as a check times it".
// p1 fires the short gun hook at the 9 m face from 10 m south of it (the "wall" scene), and the
// rope hangs free.
// 1. p1 walks to the rope by the game's own movement (tests/acceptance/docs/m17-suite.md,
//    "Walking") and chooses "Get on rope" with the gun in hand: it is on the rope, HOLDING or
//    AT_END.
// 2. It holds climb up (agh_climbUp) 4 s: CLIMBING_UP, the length above its hip shortening at
//    agh_speedMotor within 10 %, read from 0.3 s after the climb starts to the release; from
//    0.5 s after it went CLIMBING_UP, in every state it is in while CLIMBING_UP it is in the
//    motor's pose, agh_rope_motor on the wall or agh_rope_swing_climb_gun off it, and never in a
//    hand climb's (docs/grapple-gun.md, "The motor"; docs/climbing.md, "Weapons on the rope").
// 3. Released, p1 holds still: HOLDING, its feet within 0.05 m of where they were when it went
//    HOLDING over the next second (M17-011: "no bob").

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "shotUp")) params ["_top", "_fy", "_g", "_a"];

["p1 walks to the rope and gets on with the gun in hand", {
    params ["_a", "_fy"];
    private _s = [_a, _fy] call ((call skd_lib_acceptance_m17) get "walkOn");
    private _r = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], currentWeapon player] }] call skd_fnc_on;
    ["on the rope: [feet, climb state, weapon in hand]", _r] call skd_fnc_evidence;
    [_r select 2, "==", "agh_gun", "p1 has the gun in hand on the rope"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log"); true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest on the rope", 10] call skd_fnc_tryWaitUntil;
    ["p1", { call ((call skd_lib_acceptance_m02) get "logStop"); true }] call skd_fnc_on;
}, [_a, _fy]] call skd_fnc_step;

["climb up takes p1 up at the motor speed in the motor's pose", {
    private _m17 = call skd_lib_acceptance_m17;
    private _speed = ["p1", { agh_speedMotor }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log"); call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    (["agh_climbUp", 4] call ((call skd_lib_acceptance_m04) get "ride")) params ["_t0", "_t1"];
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["CLIMBING_UP"]]] call skd_fnc_on;
    private _log = ["p1", { call ((call skd_lib_acceptance_m05) get "statesStop") }] call skd_fnc_on;
    private _poses = [_log, "CLIMBING_UP", _t1] call (_m17 get "climbPoses");
    ["the climb: [m/s, s, m, rows, off the line, climb states, first, last]; the states [tick, state, weapon, climb state]; [first CLIMBING_UP tick, states from 0.5 s on]", [_r, _log, _poses]] call skd_fnc_evidence;
    [count (_r select 5) > 0 && { "CLIMBING_UP" in (_r select 5) }, "==", true, "p1 is on the rope climbing up"] call skd_fnc_expect;
    [abs ((_r select 0) - _speed), "<=", 0.1 * _speed, format ["p1 climbs at the motor speed, %1 m/s, within 10 %%", _speed]] call skd_fnc_expect;
    private _motor = _m17 get "MOTOR";
    [(_poses select 1) isNotEqualTo [] && { ((_poses select 1) findIf { !((toLower _x) in _motor) }) < 0 }, "==", true, format ["from 0.5 s on p1 climbs in the motor's pose, %1, alone", _motor]] call skd_fnc_expect;
    [_log findIf { ((_x select 3) isEqualTo "CLIMBING_UP") && { [_x select 1] call (_m17 get "handClimb") } }, "==", -1, "p1 is never in a hand climb's state while the motor climbs"] call skd_fnc_expect;
}] call skd_fnc_step;

["released, p1 holds still", {
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 holds on", 3] call skd_fnc_waitUntil;
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _p1 = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], animationState player] }] call skd_fnc_on;
    ["held: feet when HOLDING and 1 s on, climb state, state", [_p0, _p1]] call skd_fnc_evidence;
    [(_p1 select 0) distance _p0, "<", 0.05, "p1 holds still where it stopped, with no bob"] call skd_fnc_expect;
    [_p1 select 1, "==", "HOLDING", "p1 is HOLDING"] call skd_fnc_expect;
}] call skd_fnc_step;
