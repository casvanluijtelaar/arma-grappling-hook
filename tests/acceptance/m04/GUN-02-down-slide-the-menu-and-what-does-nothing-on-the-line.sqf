// @check GUN-02 On the line climb down and slide move the rider down at the motor speed, the menu moves 1 m, the motor speed is the setting's, and walking the wall, push off and climb over below the top do nothing
// @tags acceptance acceptance-m04 GUN-02 GUN-07 CLB-11 CLB-12 CLB-14 US-003
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// GUN-02 and docs/grapple-gun.md, "Riding the line". p1 is on the line and rides up 5 s. Then:
// climb down held 1.5 s moves it down at the motor speed within 10 %, MOTOR_DOWN; slide held
// 1.5 s moves it down at the motor speed too, never faster than a tenth over it; each along the
// straight line, within 0.1 m. Held for 2 s each, move left and move right, and push off pressed,
// leave it HOLDING and within 0.05 m of where it hung (no wall walk, no push off, no swing: CLB-11,
// CLB-12, CLB-14), and climb over pressed below the top leaves it on the line, within 0.05 m. The
// scroll menu's "Climb up the rope" and "Climb down the rope" move it 1 m along the line, within
// 0.2 m. With agh_speedMotor set to 2 m/s on the server, climb up moves it at 2 m/s within 10 %.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;
private _motor = ["server", { agh_speedMotor }] call skd_fnc_on;
["agh_climbUp", 5] call (_m4 get "ride");

{
    _x params ["_key", "_state"];
    [format ["%1 moves p1 down the line at the motor speed", _key], {
        params ["_key", "_state", "_motor"];
        private _m4 = call skd_lib_acceptance_m04;
        ([_key, 1.5] call (_m4 get "ride")) params ["_t0", "_t1"];
        private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["MOTOR_DOWN", "MOTOR_UP", "HOLDING", "AT_TOP"]]] call skd_fnc_on;
        private _rd = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, [_state]]] call skd_fnc_on;
        [format ["%1: [m/s, s, m, rows, off the line m, states, from, to] over the key's hold, and over its %2 frames; the motor speed", _key, _state], [_r, _rd, _motor]] call skd_fnc_evidence;
        [_state in (_r select 5), "==", true, format ["%1 has p1 %2", _key, _state]] call skd_fnc_expect;
        [((_rd select 6) select 2) - ((_rd select 7) select 2), ">", 0.5, format ["%1 moves p1 down", _key]] call skd_fnc_expect;
        [abs ((_rd select 0) - _motor), "<=", 0.1 * _motor, format ["%1 moves p1 at the motor speed, %2 m/s, within a tenth", _key, _motor]] call skd_fnc_expect;
        [_rd select 4, "<=", 0.1, format ["%1 moves p1 along the straight line", _key]] call skd_fnc_expect;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "released, p1 holds", 2] call skd_fnc_expectOn;
    }, [_key, _state, _motor]] call skd_fnc_step;
} forEach [["agh_climbDown", "MOTOR_DOWN"], ["agh_slide", "MOTOR_DOWN"]];

["walking the wall, push off and climb over below the top do nothing on the line", {
    params ["_line", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    [0.5] call (_m4 get "pass");
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    {
        ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
        [2] call (_m4 get "pass");
        ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
    } forEach ["agh_moveLeft", "agh_moveRight"];
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    [2] call (_m4 get "pass");
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    [3] call (_m4 get "pass");
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "moved") }, [_t0, _t1]] call skd_fnc_on;
    private _srv = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 1) getVariable ["agh_gunState", ""]] }, [_line, _unit]] call skd_fnc_on;
    ["move left, move right, push off, climb over: [farthest moved m, climb states]; the server's [holder, gun state]", [_r, _srv]] call skd_fnc_evidence;
    [_r select 0, "<=", 0.05, "p1 does not move: no wall walk, push off or swing on the line"] call skd_fnc_expect;
    [_r select 1, "==", ["HOLDING"], "p1 stays HOLDING on the line"] call skd_fnc_expect;
    [_srv, "==", [_unit, "ON_LINE"], "the server keeps p1 on the line, ON_LINE"] call skd_fnc_expect;
}, [_line, _unit]] call skd_fnc_step;

{
    _x params ["_title", "_sign"];
    [format ["the scroll menu's %1 moves p1 1 m along the line", _title], {
        params ["_title", "_sign", "_unit"];
        private _m4 = call skd_lib_acceptance_m04;
        private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
        ["p1", _unit, _title, 10] call skd_fnc_useAction;
        ["p1", { ((getPosASL player) distance (_this select 0)) > 0.3 }, format ["%1 moves p1", _title], 5, [_p0]] call skd_fnc_tryWaitUntil;
        ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" && { call ((call skd_lib_acceptance_m02) get "still") } }, format ["p1 holds still after %1", _title], 10] call skd_fnc_waitUntil;
        private _p1 = ["p1", { getPosASL player }] call skd_fnc_on;
        [format ["%1: feet before and after", _title], [_p0, _p1]] call skd_fnc_evidence;
        [abs ((_p1 distance _p0) - 1), "<=", 0.2, format ["%1 moves p1 1 m along the line", _title]] call skd_fnc_expect;
        [_sign * ((_p1 select 2) - (_p0 select 2)), ">", 0, format ["%1 moves p1 the way it says", _title]] call skd_fnc_expect;
    }, [_title, _sign, _unit]] call skd_fnc_step;
} forEach [["Climb up the rope", 1], ["Climb down the rope", -1]];

["with the motor speed set to 2 m/s, climb up rides at 2 m/s", {
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_speedMotor", 2] call ((call skd_lib_acceptance_m02) get "setting");
    (["agh_climbUp", 1.5] call (_m4 get "ride")) params ["_t0", "_t1"];
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["MOTOR_UP"]]] call skd_fnc_on;
    ["climb up at agh_speedMotor 2: [m/s, s, m, rows, off the line m, states, from, to]", _r] call skd_fnc_evidence;
    [abs ((_r select 0) - 2), "<=", 0.2, "climb up rides at the motor speed setting, 2 m/s, within a tenth"] call skd_fnc_expect;
}] call skd_fnc_step;
