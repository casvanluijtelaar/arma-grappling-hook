// @check CLB-02 Let go releases the player at once with the velocity they had
// @tags acceptance acceptance-m00 CLB-02 US-009 M17-017
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// With the climb speeds set to 2 m/s on the server (agh_speedUp, agh_speedDown), p1 lets go
// with the key while climbing down and while climbing up. In the first frame off the rope, the
// engine moves p1 with the velocity it had on the rope, less what gravity took since: not
// stopped, not flung (CLB-02). The let go 2 m/s down and 2 m/s up tells those apart by 2 m/s
// and more, slowed by p1's load as hand climbing is (CLB-04): with the default soldier's load,
// 0.354, and the default load slowdown multiplier, 0.5, about 1.65 m/s. Mid-swing comes with the swing of M02 (CLB-14). The velocity on the rope is read
// from p1's position over its last ten frames on it (tests/acceptance/docs/m00-suite.md).

private _acc = call skd_lib_acceptance_m00;
call (_acc get "cleanup");

["server", {
    acc_m00_speeds = [missionNamespace getVariable "agh_speedUp", missionNamespace getVariable "agh_speedDown"];
    ["agh_speedUp", 2, 1, "server"] call CBA_settings_fnc_set;
    ["agh_speedDown", 2, 1, "server"] call CBA_settings_fnc_set;
    true
}] call skd_fnc_on;
[{
    if (!isNil "acc_m00_speeds") then {
        ["agh_speedUp", acc_m00_speeds select 0, 1, "server"] call CBA_settings_fnc_set;
        ["agh_speedDown", acc_m00_speeds select 1, 1, "server"] call CBA_settings_fnc_set;
    };
}, [], "server"] call skd_fnc_cleanup;
["p1", { [missionNamespace getVariable "agh_speedUp", missionNamespace getVariable "agh_speedDown"] }, "==", [2, 2], "p1 has the server's climb speeds", 10] call skd_fnc_expectOn;

private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");
["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;

// Let go while the climb key is held, and judge the release.
private _judge = {
    params ["_key", "_vz"];
    ["p1", { call ((call skd_lib_acceptance_m00) get "logStart") }] call skd_fnc_on;
    ["p1", { count acc_m00_log >= 12 }, "p1 logs twelve frames on the rope", 5] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    private _r = ["p1", { call ((call skd_lib_acceptance_m00) get "logStop"); call ((call skd_lib_acceptance_m00) get "release") }] call skd_fnc_on;
    [format ["%1: [velocity on the rope, velocity off it over five frames, their dt, the engine's velocity in the first frame off, the frame gap]", _key], _r] call skd_fnc_evidence;
    [count _r, "==", 5, "the frame log holds the let go"] call skd_fnc_expect;
    // Hand climbing runs at its speed times (1 - agh_loadSlowdown x load), never below
    // agh_loadFloor and never above 1 (CLB-04; M17-017).
    private _f = ["p1", { ((1 - agh_loadSlowdown * load player) max agh_loadFloor) min 1 }] call skd_fnc_on;
    _vz = _vz * _f;
    [format ["%1: the climb speed slowed by load, m/s", _key], _vz] call skd_fnc_evidence;
    if (count _r == 5) then {
        _r params ["_on", "_off", "_dt", "_eng", "_gap"];
        [abs ((_on select 2) - _vz), "<", 0.3, format ["p1 climbed at %1 m/s on the rope", _vz]] call skd_fnc_expect;
        // In the first frame off, the engine moves p1 with the velocity it had, less what gravity
        // took since: no more than one frame gap's worth, nothing it did not have.
        private _lo = (_on select 2) - 9.81 * _gap - 0.3;
        private _hi = (_on select 2) + 0.3;
        [_eng select 2, ">=", _lo, format ["p1 leaves the rope no faster downward than it climbed, less gravity's (%1 m/s at least)", _lo]] call skd_fnc_expect;
        [_eng select 2, "<=", _hi, format ["p1 leaves the rope with the vertical velocity it had, not stopped (%1 m/s at most)", _hi]] call skd_fnc_expect;
        [vectorMagnitude [(_eng select 0) - (_on select 0), (_eng select 1) - (_on select 1), 0], "<", 0.3, "p1 leaves the rope with the horizontal velocity it had"] call skd_fnc_expect;
    };
};

["let go while climbing down at 2 m/s", {
    params ["_acc", "_top", "_judge"];
    [_top] call (_acc get "getOnTop");
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_DOWN", "p1 climbs down", 2] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player <= 10 }, "p1 climbs down to 10 m", 15] call skd_fnc_waitUntil;
    ["agh_climbDown", -2] call _judge;
}, [_acc, _top, _judge]] call skd_fnc_step;

["let go while climbing up at 2 m/s", {
    params ["_acc", "_judge"];
    call (_acc get "getOnBelow");
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", "p1 climbs up", 2] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player >= 4 }, "p1 climbs up to 4 m", 15] call skd_fnc_waitUntil;
    ["agh_climbUp", 2] call _judge;
}, [_acc, _judge]] call skd_fnc_step;

["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
call (_acc get "takeDown");
