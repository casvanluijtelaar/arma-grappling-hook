// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M04, compiled on every machine as skd_lib_acceptance_m04.
// `call skd_lib_acceptance_m04` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/grapple-gun.md, docs/milestones/m04.md and the stories
// (tests/acceptance/docs/m04-suite.md says how the suite fires the gun and reads the line).
//
// The scene: one VR block at [100, 130], 9 m high, its south face the plane y = 124.75 (M00's
// face, one block high). The shooter stands on the ground south of it, facing north, and fires
// at the face 0.3 m below the lip, so the hook goes up the face onto the lip (ROPE-03). The line
// runs from the shooter's hands to where a rider hangs at the top.
// Keys marked (body) run in a check's body; (unit) on the machine where the unit is local;
// (server) on the server; (any) on any machine.

private _m = createHashMap;

// (body) Builds the block and returns [top ASL, the face's y, block], both read by rays on the
// lead machine rather than taken from the model's size.
_m set ["scene", {
    private _g = getTerrainHeightASL [100, 118];
    private _o = ["Land_VR_Block_04_F", [100, 130, _g]] call ((call skd_lib_acceptance_m02) get "make");
    private _down = lineIntersectsSurfaces [[100, 127, _g + 30], [100, 127, _g - 1], objNull, objNull, true, 1, "GEOM", "VIEW"];
    private _top = if (_down isEqualTo []) then { _g + 9 } else { ((_down select 0) select 0) select 2 };
    private _across = lineIntersectsSurfaces [[100, 110, _g + 4], [100, 130, _g + 4], objNull, objNull, true, 1, "GEOM", "VIEW"];
    private _fy = if (_across isEqualTo []) then { 124.75 } else { ((_across select 0) select 0) select 1 };
    [_top, _fy, _o]
}];

// (unit) The unit's kit for the gun: every weapon and magazine goes, and the unit takes up the
// gun with nothing in it (the server's word alone loads it, docs/grapple-gun.md), and the
// magazines and items _extra names. Returns [handgun, magazines, items].
_m set ["kit", {
    params ["_u", ["_mags", []], ["_items", []]];
    removeAllWeapons _u;
    { _u removeMagazine _x } forEach (magazines _u);
    _u addWeapon "agh_gun";
    { _u addMagazine _x } forEach _mags;
    { _u addItem _x } forEach _items;
    _u selectWeapon "agh_gun";
    [handgunWeapon _u, magazines _u, items _u]
}];

// (server) Ends a log of the gun's states, where one runs: [acc_m04_gs, acc_m04_lines].
_m set ["gsStop", {
    if (!isNil "acc_m04_gsEh") then { removeMissionEventHandler ["EachFrame", acc_m04_gsEh] };
    acc_m04_gsEh = nil;
    [missionNamespace getVariable ["acc_m04_gs", []], missionNamespace getVariable ["acc_m04_lines", []]]
}];

// (body) p1 holds the CBA key _key down for _secs s on the line and lets it go, or until it is at
// the top or off the line; p1's frame log (M02's "log") is started unless it runs. Returns [p1's
// tick at the press, p1's tick at the release].
_m set ["ride", {
    params ["_key", "_secs"];
    ["p1", { if (isNil "acc_m02_logEh") then { call ((call skd_lib_acceptance_m02) get "log") }; true }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) || { (player getVariable ["agh_climbState", "OFF"]) in ["AT_TOP", "OFF"] } }, format ["%1 is held %2 s", _key, _secs], _secs + 15, [_t0, _secs]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    [_t0, _t1]
}];

// (unit, p1) From M02's frame log between _t0 and _t1, the rows in one of _states: their speed
// from the first such row 0.3 s on to the last (the motor's start aside), [m/s, s, m, rows, the
// farthest a row lies from the straight line through the first and last of them (m), the climb
// states seen, the first and last feet ASL].
_m set ["rate", {
    params ["_t0", "_t1", "_states"];
    private _all = acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } };
    private _seen = [];
    { _seen pushBackUnique (_x select 1) } forEach _all;
    private _rows = _all select { (_x select 1) in _states };
    if (count _rows < 3) exitWith { [0, 0, 0, count _rows, 0, _seen, [], []] };
    private _ts = ((_rows select 0) select 0) + 0.3;
    _rows = _rows select { (_x select 0) >= _ts };
    if (count _rows < 3) exitWith { [0, 0, 0, count _rows, 0, _seen, [], []] };
    private _a = (_rows select 0) select 2;
    private _b = (_rows select (count _rows - 1)) select 2;
    private _dt = ((_rows select (count _rows - 1)) select 0) - ((_rows select 0) select 0);
    private _d = _b vectorDiff _a;
    private _len = vectorMagnitude _d;
    private _n = if (_len > 0) then { _d vectorMultiply (1 / _len) } else { [0, 0, 1] };
    private _off = 0;
    { private _w = (_x select 2) vectorDiff _a; _off = _off max (vectorMagnitude (_w vectorDiff (_n vectorMultiply (_w vectorDotProduct _n)))) } forEach _rows;
    [if (_dt > 0) then { _len / _dt } else { 0 }, _dt, _len, count _rows, _off, _seen, _a, _b]
}];

// (body) _secs s pass on p1's clock.
_m set ["pass", { _this call ((call skd_lib_acceptance_m03) get "pass") }];

// (unit) Ends a log of the gun's trigger, where one runs: [pulls, shots].
_m set ["triggerStop", {
    acc_m04_pull = false;
    if (!isNil "acc_m04_pullEh") then { removeMissionEventHandler ["EachFrame", acc_m04_pullEh] };
    acc_m04_pullEh = nil;
    if (!isNil "acc_m04_shotsEh") then { (acc_m04_shotsEh select 0) removeEventHandler ["Fired", acc_m04_shotsEh select 1] };
    acc_m04_shotsEh = nil;
    [missionNamespace getVariable ["acc_m04_pulls", []], missionNamespace getVariable ["acc_m04_shots", []]]
}];

// (body) The cleanups every check of M04 registers: M00's (ACE's fatal injuries never for the
// check, a let go, the ropes retrieved); on p1 the check's handlers end, p1 takes damage again
// and, on a line, lets go; on the server the log of the gun's states and every "listen" end.
_m set ["cleanup", {
    call ((call skd_lib_acceptance_m00) get "cleanup");
    [{
        if (!isNil "acc_m04_firedEh") then { (acc_m04_firedEh select 0) removeEventHandler ["Fired", acc_m04_firedEh select 1]; acc_m04_firedEh = nil };
        if (!isNil "acc_m04_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m04_trackEh]; acc_m04_trackEh = nil };
        call ((call skd_lib_acceptance_m04) get "triggerStop");
        if (!isNil "acc_m04_offEh") then { removeMissionEventHandler ["EachFrame", acc_m04_offEh]; acc_m04_offEh = nil };
        call ((call skd_lib_acceptance_m02) get "logStop");
        call ((call skd_lib_acceptance_m02) get "unlisten");
        call ((call skd_lib_acceptance_m01) get "unlisten");
        if !((player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") then { [player] call agh_fnc_letGo };
        player allowDamage true;
    }, [], "p1"] call skd_fnc_cleanup;
    [{
        call ((call skd_lib_acceptance_m04) get "gsStop");
        call ((call skd_lib_acceptance_m01) get "unlisten");
        { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
    }, [], "server"] call skd_fnc_cleanup;
}];

// (body) The scene, p1 with the gun, the cleanups and agh_decided recorded on the server; p1
// rested. Returns [top, face y].
_m set ["begin", {
    params [["_mags", []], ["_items", []]];
    private _m4 = call skd_lib_acceptance_m04;
    call (_m4 get "cleanup");
    ["server", "agh_decided"] call skd_fnc_record;
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    (call (_m4 get "scene")) params ["_top", "_fy"];
    ["p1", { _this call ((call skd_lib_acceptance_m04) get "kit") }, [["p1"] call skd_fnc_player, _mags, _items]] call skd_fnc_on;
    [_top, _fy]
}];

_m
