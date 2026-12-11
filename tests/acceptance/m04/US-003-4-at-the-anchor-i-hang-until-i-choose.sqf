// @check US-003-4 Ridden to the anchor, the rider hangs at the top, 0.31 m out from the lip and 0.2 m below it, until they go down, and goes no higher
// @tags acceptance acceptance-m04 US-003 GUN-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-003 criterion 4 and GUN-02's "they reach AT_TOP at the anchor". p1 holds climb up until its
// machine has it AT_TOP, and holds the key 2 s more: it goes no higher (feet within 0.05 m). With
// the key released it hangs there 5 s, AT_TOP, moving no more than 0.05 m; the server has its hands
// (agh_fnc_ropeHands, spec/07-tech-stack.md, 6.5) 0.31 m out from the lip and 0.2 m below it,
// within 0.1 m (docs/grapple-gun.md, "Riding the line"), and p1 still on the line. Climb down
// then takes it down the line, MOTOR_DOWN, and climb up back to the top. Climbing over at the top
// is US-004-1 and letting go US-004-2-1.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;

["p1 rides to the top and goes no higher", {
    private _m4 = call skd_lib_acceptance_m04;
    ["p1", { if (isNil "acc_m02_logEh") then { call ((call skd_lib_acceptance_m02) get "log") }; true }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 rides up the line to the top", 30] call skd_fnc_waitUntil;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    [2] call (_m4 get "pass");
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _held = ["p1", { _this call ((call skd_lib_acceptance_m04) get "moved") }, [_t0, _t1]] call skd_fnc_on;
    ["with climb up held at the top: [farthest moved m, climb states]", _held] call skd_fnc_evidence;
    [_held select 0, "<=", 0.05, "held at the top, climb up takes p1 no higher"] call skd_fnc_expect;
    [_held select 1, "==", ["AT_TOP"], "p1 stays AT_TOP"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 hangs at the top, out from the lip and below it", {
    params ["_line", "_unit", "_top", "_fy"];
    private _m4 = call skd_lib_acceptance_m04;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    [5] call (_m4 get "pass");
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    private _held = ["p1", { _this call ((call skd_lib_acceptance_m04) get "moved") }, [_t0, _t1]] call skd_fnc_on;
    private _hands = ["server", { [_this select 0] call agh_fnc_ropeHands }, [_line]] call skd_fnc_on;
    private _srv = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 1) getVariable ["agh_onRope", objNull]] }, [_line, _unit]] call skd_fnc_on;
    ["5 s at the top: [farthest moved m, climb states]; the server's hands; [holder, p1's agh_onRope]; the lip's y and height", [_held, _hands, _srv, _fy, _top]] call skd_fnc_evidence;
    [_held select 0, "<=", 0.05, "p1 hangs still at the top"] call skd_fnc_expect;
    [_held select 1, "==", ["AT_TOP"], "p1 stays AT_TOP until it chooses"] call skd_fnc_expect;
    [_srv, "==", [_unit, _line], "the server still has p1 on the line"] call skd_fnc_expect;
    [count _hands, "==", 3, "the server gives the rider's hands"] call skd_fnc_expect;
    [abs ((_fy - (_hands select 1)) - 0.31), "<=", 0.1, "the hands hang 0.31 m out from the lip"] call skd_fnc_expect;
    [abs ((_top - (_hands select 2)) - 0.2), "<=", 0.1, "the hands hang 0.2 m below the lip"] call skd_fnc_expect;
}, [_line, _unit, _top, _fy]] call skd_fnc_step;

["from the top p1 goes down the line, and back up", {
    private _m4 = call skd_lib_acceptance_m04;
    (["agh_climbDown", 1.5] call (_m4 get "ride")) params ["_t0", "_t1"];
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["MOTOR_DOWN"]]] call skd_fnc_on;
    ["down from the top: [m/s, s, m, rows, off the line, states, from, to]", _r] call skd_fnc_evidence;
    ["MOTOR_DOWN" in (_r select 5), "==", true, "climb down takes p1 off the top, MOTOR_DOWN"] call skd_fnc_expect;
    [((_r select 6) select 2) - ((_r select 7) select 2), ">", 0.5, "p1 goes down the line"] call skd_fnc_expect;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 rides back to the top", 15] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
}] call skd_fnc_step;
