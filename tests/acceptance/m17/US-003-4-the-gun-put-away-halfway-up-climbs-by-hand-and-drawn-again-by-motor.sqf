// @check US-003-4 Climbing up by motor, the climber who takes the rifle in hand halfway climbs on by hand, at the hand speed and at the cost of stamina, and the motor takes them on again when they draw the gun
// @tags acceptance acceptance-m17 US-003 GUN-07 CLB-04
// @setups sp-cba
// @timeout 240
//
// US-003 criterion 4 and GUN-07's "the motor starts and stops with the gun coming into and
// leaving the hand, also halfway up". p1, with the MX and the gun, hangs on the long placed rope
// of M00's 18 m face with the gun in hand, climbs down by motor to 9 m below the top, its stamina
// set to 40, and holds the climb up key all the way:
// 1. 2.5 s by motor: at agh_speedMotor within 10 %, its stamina moving by no more than 0.5.
// 2. It takes the rifle in hand, as its primary-weapon key does (selectWeapon), key still held;
//    from 1.5 s after the switch, 3 s by hand: at agh_speedUp times (1 - load), never below
//    agh_loadFloor, within 10 % (CLB-04), its stamina falling.
// 3. It takes the gun in hand again; from 1.5 s on, 2.5 s by motor again at agh_speedMotor within
//    10 %.

private _m17 = call skd_lib_acceptance_m17;
([[], true] call (_m17 get "placed")) params ["_top", "_a"];

["p1 climbs down by motor to 9 m below the top", {
    params ["_top"];
    [_top - 9 - 1] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", { player setStamina 40; true }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;

["by motor, by hand with the rifle, by motor again", {
    private _v = ["p1", { [agh_speedMotor, agh_speedUp, agh_loadFloor, load player] }] call skd_fnc_on;
    _v params ["_motor", "_hand", "_floor", "_load"];
    private _handSpeed = _hand * ((1 - _load) max _floor);
    ["p1", { call ((call skd_lib_acceptance_m02) get "log"); call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    [2.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _t1 = ["p1", { player selectWeapon (primaryWeapon player); diag_tickTime }] call skd_fnc_on;
    [4.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _t2 = ["p1", { player selectWeapon "agh_gun"; diag_tickTime }] call skd_fnc_on;
    [4, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _t3 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _r = ["p1", {
        params ["_t0", "_t1", "_t2", "_t3"];
        private _rate = (call skd_lib_acceptance_m04) get "rate";
        private _st = {
            params ["_a", "_b"];
            private _rows = acc_m02_log select { (_x select 0) >= _a && { (_x select 0) <= _b } };
            if (count _rows < 2) exitWith { [] };
            [(_rows select 0) select 3, (_rows select (count _rows - 1)) select 3, [currentWeapon player]]
        };
        private _out = [
            [_t0, _t1, ["CLIMBING_UP"]] call _rate,
            [_t1 + 1.5, _t2, ["CLIMBING_UP"]] call _rate,
            [_t2 + 1.5, _t3, ["CLIMBING_UP"]] call _rate,
            [_t0 + 0.3, _t1] call _st,
            [_t1 + 1.5, _t2] call _st
        ];
        private _seen = call ((call skd_lib_acceptance_m05) get "statesStop");
        call ((call skd_lib_acceptance_m02) get "logStop");
        _out + [_seen apply { [_x select 0, _x select 1, _x select 2] }]
    }, [_t0, _t1, _t2, _t3]] call skd_fnc_on;
    ["[motor rate, hand rate, motor rate again, stamina by motor [first, last], stamina by hand [first, last], states]; [motor, hand, floor, load]", [_r, _v]] call skd_fnc_evidence;
    [abs (((_r select 0) select 0) - _motor), "<=", 0.1 * _motor, format ["with the gun in hand p1 climbs at the motor speed, %1 m/s, within 10 %%", _motor]] call skd_fnc_expect;
    [abs (((_r select 1) select 0) - _handSpeed), "<=", 0.1 * _handSpeed, format ["with the rifle in hand p1 climbs at the hand speed, %1 m/s, within 10 %%", _handSpeed]] call skd_fnc_expect;
    [abs (((_r select 2) select 0) - _motor), "<=", 0.1 * _motor, format ["with the gun in hand again p1 climbs at the motor speed, %1 m/s, within 10 %%", _motor]] call skd_fnc_expect;
    [count (_r select 3) == 3 && { abs (((_r select 3) select 1) - ((_r select 3) select 0)) <= 0.5 }, "==", true, "by motor p1's stamina moves by no more than 0.5"] call skd_fnc_expect;
    [count (_r select 4) == 3 && { ((_r select 4) select 1) < ((_r select 4) select 0) - 0.5 }, "==", true, "by hand p1's stamina falls"] call skd_fnc_expect;
}] call skd_fnc_step;
