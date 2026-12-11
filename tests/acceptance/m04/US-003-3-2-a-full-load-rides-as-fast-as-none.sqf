// @check US-003-3-2 A rider with a full load rides the line up as fast as one with none, at the motor speed
// @tags acceptance acceptance-m04 US-003 GUN-07
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 210
//
// US-003 criterion 3's load and GUN-07's "the motor speed does not depend on load". p1 rides the
// line up 3 s with no backpack, then rides down to the ground where it fired, which frees the
// line and reels it in (GUN-03), and once the gun is loaded again rides up 3 s with a carryall
// full of magazines (M02's "load", toward a load of 0.9: hand climbing on a rope would run at a
// tenth of its speed, never below the floor, CLB-04). Both rides run at the motor speed within
// 10 %, and within 5 % of each other.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _motor = ["server", { agh_speedMotor }] call skd_fnc_on;
private _unit = ["p1"] call skd_fnc_player;
private _rides = [];

{
    _x params ["_target", "_label"];
    [format ["ride up %1", _label], {
        params ["_target", "_top", "_fy", "_unit", "_label", "_rides"];
        private _m4 = call skd_lib_acceptance_m04;
        private _load = ["p1", { _this call ((call skd_lib_acceptance_m02) get "load") }, [_target]] call skd_fnc_on;
        ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
        (["agh_climbUp", 3] call (_m4 get "ride")) params ["_t0", "_t1"];
        private _r = ["p1", { _this call ((call skd_lib_acceptance_m04) get "rate") }, [_t0, _t1, ["MOTOR_UP"]]] call skd_fnc_on;
        [format ["ride up %1: load; [m/s, s, m, rows, off the line m, states, from, to]", _label], [_load, _r]] call skd_fnc_evidence;
        ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
        ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 rides down to the ground and off the line", 20] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
        ["p1", _unit] call (_m4 get "loaded");
        _rides pushBack [_load, _r select 0];
    }, [_target, _top, _fy, _unit, _label, _rides]] call skd_fnc_step;
} forEach [[0, "with no load"], [0.9, "with a full load"]];

["both rides run at the motor speed, whatever the load", {
    params ["_rides", "_motor"];
    ["[load, m/s] with none and with a full load; the motor speed", [_rides, _motor]] call skd_fnc_evidence;
    [((_rides select 1) select 0) - ((_rides select 0) select 0), ">=", 0.5, "the full load is heavy (the check's staging)"] call skd_fnc_expect;
    { [abs ((_x select 1) - _motor), "<=", 0.1 * _motor, "each ride runs at the motor speed, within a tenth"] call skd_fnc_expect } forEach _rides;
    [abs (((_rides select 1) select 1) - ((_rides select 0) select 1)), "<=", 0.05 * _motor, "the full load rides as fast as none, within 5 percent"] call skd_fnc_expect;
}, [_rides, _motor]] call skd_fnc_step;
