// @check THR-01 The thrown hook is a throwable the game's own selection picks, thrown at the launch speed setting, 14 m/s by default, with no air friction, so a default throw at 45 degrees carries about 20 m
// @tags acceptance acceptance-m01 THR-01 US-001 US-042 M17-017 M17-019
// @setups sp-cba
// @timeout 120
//
// THR-01: "It leaves the hand at the thrown hook launch speed setting (section 1), 14 m/s by
// default, used as set at every elevation, and flies with no air friction, so a default throw at
// 45 degrees carries about 20 m over flat ground"; section 1, "Thrown hook launch speed", 5-30 m/s,
// agh_throwSpeed (spec/07-tech-stack.md, section 6.2); US-042 criterion 6 (M17-019). The hooks
// agh_hook_short and agh_hook_long are magazines of their own muzzles of the game's Throw
// (spec/07-tech-stack.md, 6.1), and with a hook as the only throwable p1 carries, the game's
// throwable selection holds it.
// 1. agh_throwSpeed is 14 by default. Thrown with the game's throw, and turned to 11 degrees above
//    level in the first frame after it leaves at the speed it has, since where p1 looks as the check
//    starts is not the check's to say, the hook leaves at agh_throwSpeed within
//    1.5 %: 14 m/s at the default, and 20 m/s and 7 m/s with the setting set on the server
//    (CFG-01). It flies with no air friction: its speed across the ground stays within 1 %, and
//    it falls at g, within 5 %, read over the mission time, the engine's clock (below).
// 2. At the default, the check turns the throw to 45 degrees in the first frame after it leaves,
//    at the speed it has (lib "arm" with an elevation, the stand-in for the player's aim): the hook
//    comes down on the flat ground within 5 % of the range a flight with no air friction gives
//    from where it was, v cos 45 / g x (v sin 45 + sqrt ((v sin 45)^2 + 2 g h)), and that is about
//    20 m: 18 m to 23 m from the hand, the hand some 1.5 m up adding about 1.4 m. A throw straight
//    up needs the player to aim up, and its rise is the user's in G7
//    (tests/acceptance/docs/m01-suite.md, "Aiming").

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
call ((call skd_lib_acceptance_m06) get "cleanup");

["the hooks are throwables of the game's Throw, each with its own muzzle", {
    private _cfg = ["p1", {
        private _w = configFile >> "CfgWeapons" >> "Throw";
        private _muzzles = getArray (_w >> "muzzles");
        ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] apply { [_x in _muzzles, getArray (_w >> _x >> "magazines")] }
    }] call skd_fnc_on;
    ["the hook muzzles of Throw and their magazines", _cfg] call skd_fnc_evidence;
    [(_cfg select 0) select 0 && { "agh_hook_short" in ((_cfg select 0) select 1) }, "==", true, "Throw has the muzzle agh_muzzle_hook_short, which throws agh_hook_short"] call skd_fnc_expect;
    [(_cfg select 1) select 0 && { "agh_hook_long" in ((_cfg select 1) select 1) }, "==", true, "Throw has the muzzle agh_muzzle_hook_long, which throws agh_hook_long"] call skd_fnc_expect;
}] call skd_fnc_step;

["with a hook as the only throwable, the game's throwable selection holds it", {
    {
        ["p1", { [[_this select 0]] call ((call skd_lib_acceptance_m01) get "kit"); true }, [_x]] call skd_fnc_on;
        ["p1", { (currentThrowable player) param [0, ""] }, "==", _x, format ["the game's throwable selection holds %1", _x], 5] call skd_fnc_expectOn;
    } forEach ["agh_hook_long", "agh_hook_short"];
}] call skd_fnc_step;

["the launch speed is 14 m/s by default", {
    private _s = ["server", { agh_throwSpeed }] call skd_fnc_on;
    ["agh_throwSpeed on the server", _s] call skd_fnc_evidence;
    [abs (_s - 14), "<=", 0.001, "the thrown hook launch speed setting is 14 m/s by default"] call skd_fnc_expect;
}] call skd_fnc_step;

private _x0 = _acc get "X";
private _y0 = _acc get "Y";
{
    _x params ["_speed", "_item"];
    [format ["thrown with the launch speed at %1 m/s, it leaves at it and flies with no air friction", _speed], {
        params ["_speed", "_item", "_x0", "_y0"];
        private _acc = call skd_lib_acceptance_m01;
        ["server", { ["agh_throwSpeed", _this select 0, 1, "server"] call CBA_settings_fnc_set; true }, [_speed]] call skd_fnc_on;
        ["p1", { agh_throwSpeed }, "==", _speed, "p1 has the server's launch speed", 5] call skd_fnc_expectOn;
        ["p1", [_x0, _y0 - 20, getTerrainHeightASL [_x0, _y0 - 20]], 0] call skd_fnc_place;
        ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
        private _shot = ["p1", _item, 11] call (_acc get "throw");
        private _track = (["p1", { acc_m01_shot get "track" }] call skd_fnc_on) select { (_x select 0) < ((_shot select 1) select 0) && { vectorMagnitude (_x select 2) > 0.5 } };
        // The first frames of the flight: the speed the hook leaves with, and its flight.
        [count _track, ">", 10, "the hook's flight is logged over ten frames"] call skd_fnc_expect;
        private _a = _track select 1;
        private _b = _track select (count _track - 2);
        private _speedAt = {
            params ["_row", "_z0"];
            // Back to the height it left from, as a ballistic flight keeps v^2 + 2 g z.
            sqrt (((vectorMagnitude (_row select 2)) ^ 2) + 2 * 9.81 * (((_row select 1) select 2) - _z0))
        };
        private _z0 = ((_shot select 0) select 1) select 2;
        private _v = [_a, _z0] call _speedAt;
        private _hA = vectorMagnitude [((_a select 2) select 0), ((_a select 2) select 1), 0];
        private _hB = vectorMagnitude [((_b select 2) select 0), ((_b select 2) select 1), 0];
        private _dt = (_b select 0) - (_a select 0);
        private _gz = (((_a select 2) select 2) - ((_b select 2) select 2)) / (_dt max 0.001);
        private _el = asin ((((_a select 2) select 2)) / (vectorMagnitude (_a select 2)));
        // The same fall over the game's mission time, in which the engine simulates the flight,
        // and the frames between, for evidence.
        private _dtM = (_b select 3) - (_a select 3);
        private _gzM = (((_a select 2) select 2) - ((_b select 2) select 2)) / (_dtM max 0.001);
        private _gaps = [];
        for "_k" from 1 to (count _track - 1) do { private _f = ((_track select _k) select 0) - ((_track select (_k - 1)) select 0); if (_f > 0.05) then { _gaps pushBack [_k, _f, ((_track select _k) select 3) - ((_track select (_k - 1)) select 3)] } };
        [format ["%1 m/s: speed left with, speed across at the start and end, fall in m/s^2, elevation, s logged; fall over mission time, its s; frames over 0.05 s [row, s, mission s]", _speed], [_v, _hA, _hB, _gz, _el, _dt, _gzM, _dtM, _gaps]] call skd_fnc_evidence;
        [abs (_v - _speed) / _speed, "<", 0.015, format ["the hook leaves at the launch speed, %1 m/s, within 1.5 %%", _speed]] call skd_fnc_expect;
        [abs (_hA - _hB) / _hA, "<", 0.01, "its speed across the ground stays within 1 %: no air friction"] call skd_fnc_expect;
        // Read over the mission time, the clock the engine simulates the flight in: in the first
        // check of a fresh session the mission time ran 6 % ahead of the machine's clock over the
        // flight (0.851 s against 0.803 s, r-20261221-160857-3), which read over the machine's
        // clock as a fall 5 % to 8 % faster than g.
        [abs (_gzM - 9.81) / 9.81, "<", 0.05, "it falls at g, within 5 %, over the mission time"] call skd_fnc_expect;
        ["server", { (allMissionObjects "agh_anchor") isNotEqualTo [] }, "the hook's rope is up", 20] call skd_fnc_waitUntil;
        call ((call skd_lib_acceptance_m14) get "clean");
    }, [_speed, _item, _x0, _y0]] call skd_fnc_step;
} forEach [[14, "agh_hook_short"], [20, "agh_hook_long"], [7, "agh_hook_short"]];

["at the default, a throw at 45 degrees carries about 20 m", {
    params ["_x0", "_y0"];
    private _acc = call skd_lib_acceptance_m01;
    ["server", { ["agh_throwSpeed", 14, 1, "server"] call CBA_settings_fnc_set; true }] call skd_fnc_on;
    ["p1", { agh_throwSpeed }, "==", 14, "p1 has the default launch speed", 5] call skd_fnc_expectOn;
    // Open flat ground: p1 faces north from 40 m south of the scene's point, nothing in the way.
    ["p1", [_x0, _y0 - 40, getTerrainHeightASL [_x0, _y0 - 40]], 0] call skd_fnc_place;
    ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    private _shot = ["p1", "agh_hook_short", 45] call (_acc get "throw");
    ["the throw at 45 degrees: [fire, contact, aim]", _shot] call skd_fnc_evidence;
    _shot params ["_fire", "_contact", "_aim"];
    [_aim isNotEqualTo [] && { _contact isNotEqualTo [] }, "==", true, "the throw is turned to 45 degrees and touches the ground"] call skd_fnc_expect;
    if (_aim isNotEqualTo [] && { _contact isNotEqualTo [] }) then {
        private _p0 = _aim select 3;
        private _v = _aim select 4;
        private _touch = _contact select 2;
        private _h = (_p0 select 2) - (_touch select 2);
        private _vs = _v * sin 45;
        private _want = (_v * (cos 45) / 9.81) * (_vs + sqrt ((_vs ^ 2) + 2 * 9.81 * (_h max 0)));
        private _got = (_p0 select [0, 2]) distance2D (_touch select [0, 2]);
        private _fromHand = ((_fire select 1) select [0, 2]) distance2D (_touch select [0, 2]);
        ["[speed at the turn, height above the touch, range with no air friction, range from the turn, from the hand]", [_v, _h, _want, _got, _fromHand]] call skd_fnc_evidence;
        [abs (_v - 14) / 14, "<", 0.015, "the hook has the default launch speed, 14 m/s, within 1.5 %"] call skd_fnc_expect;
        [abs (_got - _want) / _want, "<=", 0.05, format ["the hook comes down within 5 %% of the range a flight with no air friction gives, %1 m", _want]] call skd_fnc_expect;
        [_fromHand, ">=", 18, "a default throw at 45 degrees carries about 20 m: 18 m at least"] call skd_fnc_expect;
        [_fromHand, "<=", 23, "a default throw at 45 degrees carries about 20 m: 23 m at most"] call skd_fnc_expect;
    };
    ["server", { (allMissionObjects "agh_anchor") isNotEqualTo [] }, "the hook's rope is up", 20] call skd_fnc_waitUntil;
    call ((call skd_lib_acceptance_m14) get "clean");
}, [_x0, _y0]] call skd_fnc_step;
