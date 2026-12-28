// @check US-003 Climbing up by motor, the climber who draws their main weapon halfway climbs on by hand, in a hand climb's states, at the hand speed and at the cost of stamina, and the motor takes them on again in its own pose when they draw the gun; let go of the key they stop where they are
// @tags acceptance acceptance-m17 US-003 US-017 GUN-07 M17-011 CLB-03 CLB-04 M17-012 M17-013 M17-016 M17-017
// @setups sp-cba
// @timeout 240
//
// US-003 criterion 4 and GUN-07's "the motor starts and stops with the gun coming into and
// leaving the hand, also halfway up: drawing the main weapon or any other on the rope goes back
// to the hand climb at once, and drawing the gun again goes back to the motor", with the poses of
// spec/04, section 1, "The grapple gun as a check times it". p1, with the MX and the gun, hangs
// on the long placed rope of M00's 18 m face with the gun in hand, climbs down by motor to 9 m
// below the top, its stamina set to 40, and holds the climb up key all the way:
// 1. 2.5 s by motor: at agh_speedMotor within 10 %, its stamina moving by no more than 0.5, from
//    0.5 s on in the motor's pose alone (agh_rope_motor, or agh_rope_swing_climb_gun off the wall).
// 2. It draws the rifle, its main weapon, with its primary-weapon key, the press the hold takes
//    (agh_fnc_weaponKey [unit, "primary"], docs/climbing.md, "Weapons on the rope"; CLB-03), climb
//    key still held: the key switches, and the rifle is in hand; from 1.5 s after the switch, 3 s by
//    hand: at agh_speedUp times (1 - agh_loadSlowdown x load), never below agh_loadFloor and never
//    above 1, within 10 % (CLB-04; M17-017), its
//    stamina falling, in a hand climb's states alone.
// 3. It takes the gun in hand again with its sidearm key (agh_fnc_weaponKey [unit, "handgun"]);
//    from 1.5 s on, 2.5 s by motor again at agh_speedMotor within 10 %, in the motor's pose alone.
// 4. Released, holding still: the primary-weapon key draws the rifle and the sidearm key the gun,
//    each within 5 s, and p1 stays on the rope.
// 5. By motor again and released, p1 stops where it is and does not bob (M17-011): from the first
//    frame it is HOLDING, 1 s of frames with its feet within 0.05 m of one height.

private _m17 = call skd_lib_acceptance_m17;
([[], true] call (_m17 get "placed")) params ["_top", "_a"];

["p1 climbs down by motor to 9 m below the top", {
    params ["_top"];
    [_top - 9 - 1] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", { player setStamina 40; true }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;

["by motor, by hand with the rifle, by motor again", {
    private _v = ["p1", { [agh_speedMotor, agh_speedUp, agh_loadFloor, load player, agh_loadSlowdown] }] call skd_fnc_on;
    _v params ["_motor", "_hand", "_floor", "_load", "_mult"];
    private _handSpeed = _hand * (((1 - _mult * _load) max _floor) min 1);
    ["p1", { call ((call skd_lib_acceptance_m02) get "log"); call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    [2.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    // The player's primary-weapon key, as the hold takes its press (agh_fnc_weaponKey, CLB-03).
    (["p1", { [diag_tickTime, [player, "primary"] call agh_fnc_weaponKey] }] call skd_fnc_on) params ["_t1", "_k1"];
    [4.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _w1now = ["p1", { currentWeapon player }] call skd_fnc_on;
    // The player's sidearm key brings the gun back.
    (["p1", { [diag_tickTime, [player, "handgun"] call agh_fnc_weaponKey] }] call skd_fnc_on) params ["_t2", "_k2"];
    [4, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["the weapon keys while climbing: [primary key switched, weapon 4.5 s on, sidearm key switched]", [_k1, _w1now, _k2]] call skd_fnc_evidence;
    [[_k1, _w1now], "==", [true, "arifle_MX_F"], "the primary-weapon key draws the rifle while climbing by motor"] call skd_fnc_expect;
    [_k2, "==", true, "the sidearm key draws the gun again while climbing by hand"] call skd_fnc_expect;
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
        _out + [_seen]
    }, [_t0, _t1, _t2, _t3]] call skd_fnc_on;
    // The states p1 is in while CLIMBING_UP in a window: the one in effect at its start and each
    // it changes to before its end.
    private _in = {
        params ["_log", "_a", "_b"];
        private _out = [];
        private _at = [];
        { if ((_x select 0) <= _a) then { _at = _x } } forEach _log;
        if (_at isNotEqualTo [] && { (_at select 3) isEqualTo "CLIMBING_UP" }) then { _out pushBack (_at select 1) };
        { if ((_x select 0) > _a && { (_x select 0) <= _b } && { (_x select 3) isEqualTo "CLIMBING_UP" }) then { _out pushBack (_x select 1) } } forEach _log;
        _out
    };
    private _log = _r select 5;
    private _m17 = call skd_lib_acceptance_m17;
    private _poseM = _m17 get "MOTOR";
    private _w1 = [_log, _t0 + 0.5, _t1] call _in;
    private _w2 = [_log, _t1 + 1.5, _t2] call _in;
    private _w3 = [_log, _t2 + 1.5, _t3] call _in;
    ["the states while CLIMBING_UP: by motor, by hand, by motor again", [_w1, _w2, _w3]] call skd_fnc_evidence;
    [_w1 isNotEqualTo [] && { (_w1 findIf { !((toLower _x) in _poseM) }) < 0 }, "==", true, format ["with the gun in hand p1 climbs in the motor's pose, %1, alone", _poseM]] call skd_fnc_expect;
    [_w2 isNotEqualTo [] && { (_w2 findIf { !([_x] call (_m17 get "handClimb")) }) < 0 }, "==", true, "with the rifle in hand p1 climbs in a hand climb's states alone, not the motor's"] call skd_fnc_expect;
    [_w3 isNotEqualTo [] && { (_w3 findIf { !((toLower _x) in _poseM) }) < 0 }, "==", true, "with the gun in hand again p1 climbs in the motor's pose alone"] call skd_fnc_expect;
    ["[motor rate, hand rate, motor rate again, stamina by motor [first, last], stamina by hand [first, last], states]; [motor, hand, floor, load, load slowdown multiplier]", [_r, _v]] call skd_fnc_evidence;
    [abs (((_r select 0) select 0) - _motor), "<=", 0.1 * _motor, format ["with the gun in hand p1 climbs at the motor speed, %1 m/s, within 10 %%", _motor]] call skd_fnc_expect;
    [abs (((_r select 1) select 0) - _handSpeed), "<=", 0.1 * _handSpeed, format ["with the rifle in hand p1 climbs at the hand speed, %1 m/s, within 10 %%", _handSpeed]] call skd_fnc_expect;
    [abs (((_r select 2) select 0) - _motor), "<=", 0.1 * _motor, format ["with the gun in hand again p1 climbs at the motor speed, %1 m/s, within 10 %%", _motor]] call skd_fnc_expect;
    [count (_r select 3) == 3 && { abs (((_r select 3) select 1) - ((_r select 3) select 0)) <= 0.5 }, "==", true, "by motor p1's stamina moves by no more than 0.5"] call skd_fnc_expect;
    [count (_r select 4) == 3 && { ((_r select 4) select 1) < ((_r select 4) select 0) - 0.5 }, "==", true, "by hand p1's stamina falls"] call skd_fnc_expect;
}] call skd_fnc_step;

["holding still, the weapon keys switch weapons", {
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_TOP"] }, "p1 holds still on the rope", 5] call skd_fnc_waitUntil;
    private _k1 = ["p1", { [player, "primary"] call agh_fnc_weaponKey }] call skd_fnc_on;
    private _r1 = ["p1", { (currentWeapon player) isEqualTo (primaryWeapon player) }, "the primary-weapon key draws the rifle", 5] call skd_fnc_tryWaitUntil;
    private _k2 = ["p1", { [player, "handgun"] call agh_fnc_weaponKey }] call skd_fnc_on;
    private _r2 = ["p1", { (currentWeapon player) isEqualTo "agh_gun" }, "the sidearm key draws the gun", 5] call skd_fnc_tryWaitUntil;
    private _s = ["p1", { [player getVariable ["agh_climbState", "OFF"], currentWeapon player] }] call skd_fnc_on;
    ["holding still: [primary key switched, rifle in hand, sidearm key switched, gun in hand, [climb state, weapon]]", [_k1, _r1, _k2, _r2, _s]] call skd_fnc_evidence;
    [[_k1, _r1], "==", [true, true], "holding still, the primary-weapon key draws the rifle"] call skd_fnc_expect;
    [[_k2, _r2], "==", [true, true], "holding still, the sidearm key draws the gun"] call skd_fnc_expect;
    [(_s select 0) in ["HOLDING", "AT_TOP"], "==", true, "p1 stays on the rope through the switches"] call skd_fnc_expect;
}] call skd_fnc_step;

["released by motor, p1 stops without a bob", {
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    {
        ["p1", "Grappling hooks", _x select 0, "down"] call skd_fnc_pressKey;
        [_x select 1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
        ["p1", "Grappling hooks", _x select 0, "up"] call skd_fnc_pressKey;
    } forEach [["agh_climbDown", 3], ["agh_climbUp", 1.5]];
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    [2, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _z = ["p1", {
        private _rows = acc_m02_log select { (_x select 0) > (_this select 0) && { (_x select 1) isEqualTo "HOLDING" } };
        call ((call skd_lib_acceptance_m02) get "logStop");
        if (_rows isEqualTo []) exitWith { [] };
        private _t1 = (_rows select 0) select 0;
        private _h = (_rows select { (_x select 0) <= _t1 + 1 }) apply { (_x select 2) select 2 };
        [count _h, selectMin _h, selectMax _h]
    }, [_t]] call skd_fnc_on;
    ["the first second of holding after the motor: [frames, lowest feet, highest]", _z] call skd_fnc_evidence;
    [count _z, "==", 3, "p1 holds once the key is up"] call skd_fnc_expect;
    [(_z select 2) - (_z select 1), "<", 0.05, "p1 stops where it is, with no bob"] call skd_fnc_expect;
}] call skd_fnc_step;
