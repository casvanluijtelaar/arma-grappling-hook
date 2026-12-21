// @check THR-01 The thrown hook is a throwable the game's own selection picks, thrown with the speed the horizontal reach setting gives and no air friction
// @tags acceptance acceptance-m01 THR-01 US-001 M17-017
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// THR-01. The hooks agh_hook_short and agh_hook_long are magazines of their own muzzles of the
// game's Throw (spec/07-tech-stack.md, 6.1), and with a hook as the only throwable p1 carries,
// the game's throwable selection holds it. Thrown with the game's throw as the game aims it,
// about 11 degrees above level from a standing soldier, it leaves at the speed that carries it
// the horizontal reach at 45 degrees, sqrt (g x agh_throwReachHorizontal): 14.01 m/s at the
// default, 20 m (spec/04, section 1, "Thrown hook reach"; M17-017), and 15.66 m/s and 7.00 m/s
// with the setting at 25 m and 5 m, set on the server
// (CFG-01). It flies with no air friction: its speed across the ground stays within 1 %, and it
// falls at g, within 5 %. A throw above 45 degrees, whose speed THR-01 also fixes, needs the
// player to aim up, which a check cannot do: the user throws at 45 degrees and straight up in
// M01's G7 (tests/acceptance/docs/m01-suite.md, "Aiming").

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");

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

private _x0 = _acc get "X";
private _y0 = _acc get "Y";
{
    _x params ["_reach", "_item"];
    [format ["thrown with the reach at %1 m, it leaves at sqrt (g x %1) and flies with no air friction", _reach], {
        params ["_reach", "_item", "_x0", "_y0"];
        private _acc = call skd_lib_acceptance_m01;
        ["server", { ["agh_throwReachHorizontal", _this select 0, 1, "server"] call CBA_settings_fnc_set; true }, [_reach]] call skd_fnc_on;
        ["p1", { agh_throwReachHorizontal }, "==", _reach, "p1 has the server's reach setting", 5] call skd_fnc_expectOn;
        ["p1", [_x0, _y0 - 20, getTerrainHeightASL [_x0, _y0 - 20]], 0] call skd_fnc_place;
        ["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
        private _shot = ["p1", _item] call (_acc get "throw");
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
        private _want = sqrt (9.81 * _reach);
        private _hA = vectorMagnitude [((_a select 2) select 0), ((_a select 2) select 1), 0];
        private _hB = vectorMagnitude [((_b select 2) select 0), ((_b select 2) select 1), 0];
        private _dt = (_b select 0) - (_a select 0);
        private _gz = (((_a select 2) select 2) - ((_b select 2) select 2)) / (_dt max 0.001);
        private _el = asin ((((_a select 2) select 2)) / (vectorMagnitude (_a select 2)));
        [format ["reach %1 m: speed left with, wanted, speed across at the start and end, fall in m/s^2, elevation, s logged", _reach], [_v, _want, _hA, _hB, _gz, _el, _dt]] call skd_fnc_evidence;
        [_el, "<", 45, "the throw as the game aims it leaves below 45 degrees"] call skd_fnc_expect;
        [abs (_v - _want) / _want, "<", 0.015, format ["the hook leaves at %1 m/s, sqrt (g x %2), within 1.5 %%", _want, _reach]] call skd_fnc_expect;
        [abs (_hA - _hB) / _hA, "<", 0.01, "its speed across the ground stays within 1 %: no air friction"] call skd_fnc_expect;
        [abs (_gz - 9.81) / 9.81, "<", 0.05, "it falls at g, within 5 %"] call skd_fnc_expect;
        call (_acc get "takeDown");
        ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    }, [_reach, _item, _x0, _y0]] call skd_fnc_step;
} forEach [[20, "agh_hook_short"], [25, "agh_hook_long"], [5, "agh_hook_short"]];
