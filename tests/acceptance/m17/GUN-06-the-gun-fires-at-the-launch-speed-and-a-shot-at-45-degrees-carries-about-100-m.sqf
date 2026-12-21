// @check GUN-06 The gun fires its hook at the launch speed setting, 31.3 m/s by default, used as set, and with no air friction a shot at 45 degrees over flat ground carries about 100 m by default and as far as the speed set carries it
// @tags acceptance acceptance-m17 GUN-06 US-003 US-017 US-042 M17-017
// @setups sp-cba
// @timeout 180
//
// GUN-06: "The gun fires its hook at the launch speed setting (section 1), 31.3 m/s by default,
// used as set, so a hook fired at 45 degrees carries about 100 m over flat ground, and with no air
// friction as far as that speed carries it at any other elevation"; section 1, "Grapple gun
// launch speed", 10-100 m/s, agh_gunSpeed (spec/07-tech-stack.md, sections 6.1 and 6.2). p1
// stands on open ground at [100, 90] and fires the short gun hook north at 45 degrees, where
// nothing lies (the aim, tests/acceptance/docs/m17-suite.md, "The player's keys and the mouse": the
// check sets the heading in the first frame after the hook leaves, at the speed it left at):
// 1. at the default, agh_gunSpeed is 31.3; the hook leaves at it within 2 %; it first touches the
//    ground where a flight with no air friction from where it left, at that speed and 45 degrees,
//    comes down, within 5 % of that range across the ground, and that is about 100 m: 90 m to
//    110 m; the server decides a miss out of reach (PR-04, the rope's 15 m).
// 2. with agh_gunSpeed set to 20 on the server: the hook leaves at 20 m/s within 2 %, and comes
//    down within 5 % of the range a flight with no air friction gives it, about 42 m.
// The range from where the hook left, h above the ground, at speed v and 45 degrees:
// v cos 45 / g x (v sin 45 + sqrt ((v sin 45)^2 + 2 g h)).

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short", "agh_gunhook_short"]] call (_m17 get "begin");
private _here = [100, 90, getTerrainHeightASL [100, 90]];

private _shoot = {
    params ["_here", "_label"];
    private _m17 = call skd_lib_acceptance_m17;
    [_here, 0] call (_m17 get "standAt");
    call (_m17 get "load");
    private _set = ["server", { agh_gunSpeed }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    // A target out of reach of the gun's speed: the hook goes at 45 degrees from where it leaves
    // (lib "arm", the elevation to the target when no arc reaches it).
    private _shot = [_here vectorAdd [0, 200, 201.6], 25] call (_m17 get "fire");
    private _dec = [_seen, 25] call ((call skd_lib_acceptance_m01) get "decided");
    _shot params ["_fire", "_contact", "_aim"];
    [format ["%1: the setting; the shot [fire, contact, aim]; the decision", _label], [_set, _shot, _dec]] call skd_fnc_evidence;
    [_aim isNotEqualTo [] && { _contact isNotEqualTo [] }, "==", true, format ["the hook is aimed and touches the ground (%1)", _label]] call skd_fnc_expect;
    if (_aim isEqualTo [] || { _contact isEqualTo [] }) exitWith {};
    _aim params ["_p0", "_v0"];
    private _v = vectorMagnitude _v0;
    private _el = (_v0 select 2) atan2 (vectorMagnitude [_v0 select 0, _v0 select 1, 0]);
    private _touch = _contact select 2;
    private _h = (_p0 select 2) - (_touch select 2);
    private _g = 9.81;
    private _vs = _v * sin _el;
    private _want = (_v * cos _el / _g) * (_vs + sqrt ((_vs ^ 2) + 2 * _g * (_h max 0)));
    private _got = (_p0 select [0, 2]) distance2D (_touch select [0, 2]);
    [format ["%1: [speed left at, elevation, height left from above the touch, range with no air friction, range across the ground]", _label], [_v, _el, _h, _want, _got]] call skd_fnc_evidence;
    [abs (_v - _set) / _set, "<=", 0.02, format ["the hook leaves at the launch speed, %1 m/s, within 2 %% (%2)", _set, _label]] call skd_fnc_expect;
    [abs (_el - 45), "<=", 1, format ["the shot goes at 45 degrees (the check's aim, %1)", _label]] call skd_fnc_expect;
    [abs (_got - _want) / _want, "<=", 0.05, format ["the hook comes down within 5 %% of the range a flight with no air friction gives, %1 m (%2)", _want, _label]] call skd_fnc_expect;
    [_dec select [1, 3], "==", ["agh_gunhook_short", "miss", "outOfReach"], format ["the server decides a miss out of reach (%1)", _label]] call skd_fnc_expect;
    [_set, _got]
};

["at the default launch speed", {
    params ["_shoot", "_here"];
    private _set = ["server", { agh_gunSpeed }] call skd_fnc_on;
    [abs (_set - 31.3), "<=", 0.001, "the launch speed setting is 31.3 m/s by default"] call skd_fnc_expect;
    private _r = [_here, "default"] call _shoot;
    if (!isNil "_r") then {
        [_r select 1, ">=", 90, "at the default a shot at 45 degrees carries about 100 m: 90 m at least"] call skd_fnc_expect;
        [_r select 1, "<=", 110, "at the default a shot at 45 degrees carries about 100 m: 110 m at most"] call skd_fnc_expect;
    };
}, [_shoot, _here]] call skd_fnc_step;

["at a launch speed of 20 m/s", {
    params ["_shoot", "_here"];
    ["agh_gunSpeed", 20] call ((call skd_lib_acceptance_m02) get "setting");
    [_here, "20 m/s"] call _shoot;
}, [_shoot, _here]] call skd_fnc_step;
