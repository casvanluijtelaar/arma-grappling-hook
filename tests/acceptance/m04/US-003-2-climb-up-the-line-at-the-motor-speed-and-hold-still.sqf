// @check US-003-2 Holding climb up moves the rider up the line at the motor speed along the straight line, and releasing it holds them still at any point
// @tags acceptance acceptance-m04 US-003 GUN-02 GUN-07
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-003 criterion 2 and GUN-02. p1 is on the line (US-003-1's shot) and holds climb up, its CBA
// key pressed by name, for 2.5 s: its machine has it MOTOR_UP, and its feet move at the motor
// speed, agh_speedMotor, within 10 % ("The grapple gun as a check times it",
// spec/04-functional-requirements.md, section 1), read from 0.3 s after the motor starts to the
// key's release, and along a straight line, every frame within 0.1 m of it. The key released, p1
// is HOLDING, and from 0.5 s after the release it moves no more than 0.05 m over 2 s. Twice, at
// two points of the line.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _motor = ["server", { agh_speedMotor }] call skd_fnc_on;

for "_i" from 1 to 2 do {
    [format ["climb up %1: at the motor speed, then held still", _i], {
        params ["_motor", "_i"];
        private _m4 = call skd_lib_acceptance_m04;
        (["agh_climbUp", 2.5] call (_m4 get "ride")) params ["_t0", "_t1"];
        private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["MOTOR_UP"]]] call skd_fnc_on;
        [format ["climb up %1: [m/s, s, m, rows, farthest off the straight line m, climb states, from, to]; the motor speed", _i], [_r, _motor]] call skd_fnc_evidence;
        ["MOTOR_UP" in (_r select 5), "==", true, "holding climb up has p1 MOTOR_UP"] call skd_fnc_expect;
        [abs ((_r select 0) - _motor), "<=", 0.1 * _motor, format ["p1 moves up the line at the motor speed, %1 m/s, within a tenth", _motor]] call skd_fnc_expect;
        [((_r select 7) select 2) - ((_r select 6) select 2), ">", 0, "p1 moves up"] call skd_fnc_expect;
        [_r select 4, "<=", 0.1, "p1 moves along a straight line, within 0.1 m"] call skd_fnc_expect;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "the key released, p1 is HOLDING", 2] call skd_fnc_expectOn;
        [0.5] call (_m4 get "pass");
        private _h0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        [2] call (_m4 get "pass");
        private _h1 = ["p1", { diag_tickTime }] call skd_fnc_on;
        private _held = ["p1", { _this call ((call skd_lib_acceptance_m04) get "moved") }, [_h0, _h1]] call skd_fnc_on;
        [format ["held %1: [farthest moved m, climb states]", _i], _held] call skd_fnc_evidence;
        [_held select 0, "<=", 0.05, "released, p1 holds still"] call skd_fnc_expect;
        [_held select 1, "==", ["HOLDING"], "released, p1 stays HOLDING"] call skd_fnc_expect;
    }, [_motor, _i]] call skd_fnc_step;
};
