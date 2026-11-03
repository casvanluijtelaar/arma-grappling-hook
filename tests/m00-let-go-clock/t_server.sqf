// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The M00 let-go-clock test, driven by the server. See README.md.
private _run = call compile preprocessFileLineNumbers "agh_run.sqf";
private _done = { params ["_ok"]; diag_log text format ["AGH_T|verdict|%1", ["FAIL", "PASS"] select _ok]; [_ok] call compile preprocessFileLineNumbers "agh_done.sqf" };
private _on = {
    params ["_u", "_label", "_args", "_code", ["_ceiling", 30]];
    private _res = [_u, [name _u], _label, _args, _code, _ceiling] call T_fnc_ask;
    _res getOrDefault [name _u, "noReport"]
};

private _t = diag_tickTime;
waitUntil { uiSleep 0.5; (!isNil "p1" && { isPlayer p1 }) || { diag_tickTime - _t > 180 } };
private _climber = p1;
if !(["player-in", isPlayer _climber, name _climber] call T_fnc_check) exitWith { [false] call _done };
private _ready = [_climber, "ready", [], { waitUntil { uiSleep 0.1; !isNull player && { alive player } && { !isNil "agh_rope_list" } }; true }, 60] call _on;
["player-ready", _ready isEqualTo true, _ready] call T_fnc_check;

// --- the scene: where t_scenes[] names "castle" for this mission, the castle tower of the finding's runs,
// 60 m north of the player; else seven containers stacked 40 m north, simulation off, as in m00-placed-rope.
// "wall" is the containers with the let gos held into their wall (below).
private _scene = (getMissionConfigValue ["t_scenes", []]) param [(_run get "index") - 1, "containers"];
diag_log text format ["AGH_T|scene|%1", _scene];
private _ground = getTerrainHeightASL [1000, 1035];
private _onTop = [];
private _topZ = -1;
private _spots = [];
if (_scene isEqualTo "castle") then {
    private _tw = createVehicle ["Land_Castle_01_tower_F", [1000, 1060, 0], [], 0, "CAN_COLLIDE"];
    _tw setDir 0;
    _tw setPosATL [1000, 1060, 0];
    diag_log text format ["AGH_T|castle|class=%1|bb=%2", typeOf _tw, boundingBoxReal _tw];
    // In each direction from the centre: the top's height every 0.1 m out, the face's distance at each
    // height, and the spots to try the hook from: 0.3 m to 1.2 m in from the outer edge of the level top.
    {
        private _dir = _x;
        private _v = [sin _dir, cos _dir, 0];
        private _c = [1000, 1060, _ground];
        private _top = [];
        for "_d" from 0 to 15 step 0.1 do {
            private _p = _c vectorAdd (_v vectorMultiply _d);
            private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 40], _p vectorAdd [0, 0, -1], objNull, objNull, true, 1, "GEOM", "NONE"];
            _top pushBack [_d call T_fnc_r, [((((_hit select 0) select 0) select 2) - _ground) call T_fnc_r, -1] select (_hit isEqualTo [])];
        };
        private _face = [];
        for "_z" from 0.25 to 26 step 0.25 do {
            private _hit = lineIntersectsSurfaces [_c vectorAdd (_v vectorMultiply 20) vectorAdd [0, 0, _z], _c vectorAdd [0, 0, _z], objNull, objNull, true, 1, "GEOM", "NONE"];
            _face pushBack [_z, [(((((_hit select 0) select 0) vectorDiff _c) select [0, 2]) call { vectorMagnitude (_this + [0]) }) call T_fnc_r, -1] select (_hit isEqualTo [])];
        };
        diag_log text format ["AGH_T|castle|dir=%1|top=%2", _dir, _top];
        diag_log text format ["AGH_T|castle|dir=%1|face=%2", _dir, _face];
        // The outer edge of the level top more than 8 m up.
        private _edge = -1;
        { if ((_x select 1) > 8 && { _forEachIndex > 0 } && { abs ((_x select 1) - ((_top select (_forEachIndex - 1)) select 1)) < 0.03 }) then { _edge = _forEachIndex } } forEach _top;
        if (_edge >= 0) then {
            (_top select _edge) params ["_d", "_z"];
            { _spots pushBack [_c vectorAdd (_v vectorMultiply (_d - _x)) vectorAdd [0, 0, _z + 0.05], _dir] } forEach [0.3, 0.6, 0.9, 1.2];
        };
    } forEach [180, 90, 270, 0];
    ["scene", _spots isNotEqualTo [], ["castleSpots", count _spots]] call T_fnc_check;
    if (_spots isNotEqualTo []) then { _onTop = (_spots select 0) select 0 };
} else {
    private _base = [0, 0, 0];
    private _h = 0;
    for "_i" from 0 to 6 do {
        private _c = createVehicle ["Land_Cargo20_military_green_F", [1000, 1040 + _i * 30, 0], [], 0, "CAN_COLLIDE"];
        _c enableSimulationGlobal false;
        if (_i == 0) then {
            _base = getPosASL _c;
            private _bb = boundingBoxReal _c;
            _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
        };
        _c setDir 0;
        _c setPosASL (_base vectorAdd [0, 0, _i * _h]);
    };
    private _topHit = lineIntersectsSurfaces [[1000, 1040, _ground + 40], [1000, 1040, _ground], objNull, objNull, true, 1, "GEOM", "VIEW"];
    _topZ = if (_topHit isEqualTo []) then { -1 } else { ((_topHit select 0) select 0) select 2 };
    ["scene", _topZ - _ground > 17, ["topAboveGround", (_topZ - _ground) call T_fnc_r]] call T_fnc_check;
    _onTop = [998, 1040 - 1.24 + 0.6, _topZ];
};
if (_onTop isEqualTo []) exitWith { [false] call _done };

// A long rope from the lip, reaching the ground: on the containers from their south lip; on the castle from
// the first spot the hook takes.
if (_spots isEqualTo []) then { _spots = [[_onTop, 180]] };
[_climber, "give", [_climber], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; _u addItem "agh_placed_long"; true }] call _on;
private _a = objNull;
{
    _x params ["_spot", "_dir"];
    [_climber, "put-top", [_climber, _spot, _dir], { _this call T_fnc_put }] call _on;
    [_climber, "place", [_climber], { params ["_u"]; [_u, "agh_placed_long"] call agh_fnc_placeHook; true }] call _on;
    _t = diag_tickTime;
    waitUntil { uiSleep 0.1; count (allMissionObjects "agh_anchor") == 1 || { diag_tickTime - _t > 3 } };
    _a = (allMissionObjects "agh_anchor") param [0, objNull];
    diag_log text format ["AGH_T|place|spot=%1|dir=%2|up=%3", _spot call T_fnc_rv, _dir, !isNull _a];
    if (!isNull _a) exitWith { _onTop = _spot };
} forEach _spots;
if !(["rope-up", !isNull _a, agh_ropeCount] call T_fnc_check) exitWith { [false] call _done };
diag_log text format ["AGH_T|rope|%1|bottomAboveGround=%2", [_a] call T_fnc_snap, (((_a getVariable ["agh_bottomASL", [0, 0, 0]]) select 2) - _ground) call T_fnc_r];

// --- the game's clock, watched on the player's machine for the whole mission (finding M00-002) ---
private _keys = [_climber, "clock-start", [_onTop], { T_probeTop = _this select 0; call T_fnc_clockStart }] call _on;
["clock-watch", _keys isEqualTo true, ["keysWatched", _keys]] call T_fnc_check;

// --- "wall": the line moved into the containers' wall by 0.2 m to 0.9 m, so a held player is held in it,
// and a let go 2 m up from each: does the game's clock stop when a player is let go inside a wall?
if (_scene isEqualTo "wall") then {
    private _home = getPosASL _a;
    private _f = _a getVariable ["agh_facing", 0];
    {
        _a setPosASL (_home vectorAdd [-_x * sin _f, -_x * cos _f, 0]);
        private _r = [_climber, "case", [_climber, _a, _ground, "hold", 2, true, _onTop], { _this call T_fnc_letGoCase }, 60] call _on;
        _r params [["_state", ""], ["_at", 0], ["_off", false], ["_lower", [-1, -1]], ["_landed", [false, -1]], ["_info", []]];
        diag_log text format ["AGH_T|wall|depth=%1|state=%2|height=%3|off=%4|gameAndRealTo5cmLower=%5|landed=%6|after=%7", _x, _state, _at, _off, _lower, _landed, _info];
        _t = diag_tickTime;
        waitUntil { uiSleep 0.5; isNil "T_clockProbe" || { diag_tickTime - _t > 120 } };
    } forEach [0.2, 0.4, 0.6, 0.9];
    _a setPosASL _home;
};

// --- US-009 1: cycles of let gos as the acceptance runs did them where the player stayed in the air: with
// no damage at the top, while climbing down and while climbing up, then with damage, holding at 2 m, 3 m
// and 5 m, got on from below. Each must drop the player: off the rope the next frame, 5 cm lower within
// 0.3 s of game time (0.8 s while climbing up), and on the ground after.
private _cycles = [getMissionConfigValue ["t_cycles", 3], 0] select (_scene isEqualTo "wall");
for "_c" from 1 to _cycles do {
    {
        _x params ["_kind", "_height", "_damage"];
        // While a probe of a stopped clock runs (singleplayer: the same machine), the let gos wait for it.
        _t = diag_tickTime;
        waitUntil { uiSleep 0.5; isNil "T_clockProbe" || { diag_tickTime - _t > 120 } };
        private _r = [_climber, "case", [_climber, _a, _ground, _kind, _height, _damage, _onTop], { _this call T_fnc_letGoCase }, 60] call _on;
        _r params [["_state", ""], ["_at", 0], ["_off", false], ["_lower", [-1, -1]], ["_landed", [false, -1]], ["_info", []]];
        private _ceil = [0.3, 0.8] select (_kind isEqualTo "up");
        [format ["let-go-clock-%1%2-c%3", _kind, ["", format ["-h%1", _height]] select (_kind isEqualTo "hold"), _c],
            _off && { (_lower select 0) >= 0 } && { (_lower select 0) <= _ceil } && { _landed select 0 },
            ["state", _state, "height", _at, "offNextFrame", _off, "gameAndRealSecondsTo5cmLower", _lower, "landed", _landed, "after", _info]] call T_fnc_check;
        _t = diag_tickTime;
        waitUntil { uiSleep 0.1; isNull (_a getVariable ["agh_holder", objNull]) || { diag_tickTime - _t > 5 } };
    } forEach [["top", 0, false], ["down", 0, false], ["up", 0, false], ["hold", 2, true], ["hold", 3, true], ["hold", 5, true]];
};

// --- with -Define T_FOCUS, in the last mission of the run: the game's clock and a let go 2 m up while the
// game's window is minimised, so it has no focus. tests/m00-let-go-clock/focus.ps1, run
// beside the harness, does what each AGH_T|steal line asks. These lines only log what the engine does.
if (getMissionConfigValue ["t_focus", 0] == 1 && { (_run get "index") == (_run get "missions") }) then {
    {
        private _action = _x;
        diag_log text format ["AGH_T|steal|%1|%2", _action, _forEachIndex];
        private _r = [_climber, "steal", [_climber, _a, _ground, _onTop], {
            params ["_u", "_a", "_ground", "_onTop"];
            uiSleep 4;
            private _during = call T_fnc_clockInfo;
            private _g0 = time;
            private _r0 = diag_tickTime;
            private _f0 = diag_frameNo;
            uiSleep 5;
            private _clock = [(time - _g0) call T_fnc_r, (diag_tickTime - _r0) call T_fnc_r, diag_frameNo - _f0];
            private _case = [_u, _a, _ground, "hold", 2, true, _onTop] call T_fnc_letGoCase;
            [_during, _clock, _case]
        }, 90] call _on;
        diag_log text format ["AGH_T|steal|restore|%1", _forEachIndex];
        _r params [["_during", []], ["_clock", []], ["_case", []]];
        _case params [["_state", ""], ["_at", 0], ["_off", false], ["_lower", [-1, -1]], ["_landed", [false, -1]], ["_info", []]];
        diag_log text format ["AGH_T|focus|%1|during=%2|gameRealFramesOver5s=%3|letGo=%4", _action, _during, _clock, _case];
        uiSleep 6;
    } forEach ["minimize"];
};

private _end = [_climber, "clock-end", [], { call T_fnc_clockEnd }] call _on;
_end params [["_stops", -1], ["_longest", -1], ["_still", true]];
["clock-ran", _stops == 0, ["stops", _stops, "longestRealSeconds", _longest, "stoppedAtEnd", _still]] call T_fnc_check;

[T_allOk] call _done;
