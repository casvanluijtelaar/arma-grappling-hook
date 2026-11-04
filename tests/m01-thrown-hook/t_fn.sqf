// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The test's functions, on every machine.

T_fnc_r = { round (_this * 100) / 100 };
T_fnc_rv = { _this apply { round (_x * 100) / 100 } };
T_me = { [profileName, "server"] select (isServer && {!hasInterface}) };

// [id, ok, detail] call T_fnc_check, on the server: logs the check's result line.
T_fnc_check = {
    params ["_id", "_ok", "_detail"];
    diag_log text format ["AGH_CHECK|%1|%2|%3", _id, ["FAIL", "PASS"] select _ok, _detail];
    if (!_ok) then { T_allOk = false };
    _ok
};

// [label, args, code] remoteExec ["T_fnc_run", target]: runs the code, scheduled, on the target and reports
// its result to the server under the label.
T_fnc_run = {
    _this spawn {
        params ["_label", "_args", "_code"];
        private _res = _args call _code;
        if (isNil "_res") then { _res = "nil" };
        [call T_me, _label, _res] remoteExecCall ["T_fnc_report", 2];
    };
};

// [who, label, data] remoteExecCall ["T_fnc_report", 2]: keeps a report on the server.
T_fnc_report = {
    params ["_who", "_label", "_data"];
    if (!isServer) exitWith {};
    (T_reports getOrDefault [_label, createHashMap, true]) set [_who, _data];
    diag_log text format ["AGH_T|report|%1|%2|%3", _label, _who, _data];
};

// [target, whoList, label, args, code, ceiling] call T_fnc_ask, scheduled on the server: runs the code on the
// target and waits, with the ceiling, for a report from each name in whoList. Returns the hashmap of reports.
T_fnc_ask = {
    params ["_target", "_who", "_label", "_args", "_code", ["_ceiling", 30]];
    T_reports deleteAt _label;
    [_label, _args, _code] remoteExec ["T_fnc_run", _target];
    private _t = diag_tickTime;
    waitUntil {
        sleep 0.1;
        private _got = T_reports getOrDefault [_label, createHashMap];
        (_who findIf { !(_x in _got) }) == -1 || { diag_tickTime - _t > _ceiling }
    };
    T_reports getOrDefault [_label, createHashMap]
};

// [unit, posASL, dir] call T_fnc_put, where the unit is local: puts it there and waits up to 5 s for it to
// stand still.
T_fnc_put = {
    params ["_u", "_pos", "_dir"];
    _u setDir _dir;
    _u setPosASL _pos;
    _u setVelocity [0, 0, 0];
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; (isTouchingGround _u && { vectorMagnitude velocity _u < 0.1 }) || { diag_tickTime - _t > 5 } };
    (getPosASL _u) call T_fnc_rv
};

// [unit, magazine, targetASL, angle] call T_fnc_throw, scheduled where the unit is local: throws the hook with
// the game's own throw (forceWeaponFire), as a player's input does (07-tech-stack.md, section 6.5), up to four
// tries, as a throw sometimes does not leave the hand (research/tests/hook-projectile). A frame after the hook
// leaves the hand, the test steers it from where it left the hand onto the target, arriving at angle degrees
// below level (negative: rising), since a script cannot aim; with targetASL [] it flies as thrown. Returns
// [thrown, origin the mod recorded, speed a frame after the throw, sine of the elevation, seconds from the
// throw to the hook's contact, seconds from the contact until this machine draws a new rope (-1: none within
// 3 s), the hook's last position, tries].
T_fnc_throw = {
    params ["_u", "_mag", "_target", ["_angle", 45]];
    private _muzzle = ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] select (_mag == "agh_hook_long");
    if !(_mag in magazines _u) then { _u addMagazine _mag };
    T_proj = objNull;
    T_shot = [];
    T_aim = [_target, _angle];
    private _ropesBefore = +agh_rope_list;
    private _eh = _u addEventHandler ["FiredMan", {
        params ["", "", "", "", "_ammo", "", "_p"];
        if (_ammo != "agh_ammo_hook") exitWith {};
        T_proj = _p;
        [{
            params ["_p"];
            if (isNull _p) exitWith {};
            private _rec = _p getVariable ["agh_throw", []];
            private _v = velocity _p;
            T_shot = [_rec param [2, []], vectorMagnitude _v, (vectorNormalized _v) select 2, diag_tickTime];
            T_aim params ["_target", "_angle"];
            if (_target isNotEqualTo [] && { _rec isNotEqualTo [] }) then {
                private _o = _rec select 2;
                _p setPosASL _o;
                private _d = _target vectorDiff _o;
                private _h = vectorMagnitude [_d select 0, _d select 1, 0];
                private _tt = sqrt ((((_d select 2) + _h * tan _angle) / 4.905) max 0.0225);
                _p setVelocity ((_d vectorMultiply (1 / _tt)) vectorAdd [0, 0, 4.905 * _tt]);
            };
        }, [_p]] call CBA_fnc_execNextFrame;
    }];
    private _tries = 0;
    waitUntil {
        _tries = _tries + 1;
        _u forceWeaponFire [_muzzle, _muzzle];
        private _t = diag_tickTime;
        waitUntil { sleep 0.02; !isNull T_proj || { diag_tickTime - _t > 3 } };
        !isNull T_proj || { _tries >= 4 }
    };
    _u removeEventHandler ["FiredMan", _eh];
    if (isNull T_proj) exitWith { [false, [], 0, 0, -1, -1, [], _tries] };
    private _p = T_proj;
    private _t0 = diag_tickTime;
    private _last = getPosASL _p;
    waitUntil { if (!isNull _p) then { _last = getPosASL _p }; isNull _p || { diag_tickTime - _t0 > 15 } };
    private _tc = diag_tickTime;
    private _drawnAt = -1;
    waitUntil {
        private _new = agh_rope_list select { !(_x in _ropesBefore) && { !isNil { _x getVariable "agh_ropeDrawn" } } };
        if (_new isNotEqualTo []) then { _drawnAt = diag_tickTime - _tc };
        _drawnAt >= 0 || { diag_tickTime - _tc > 3 }
    };
    T_shot params [["_origin", []], ["_speed", 0], ["_sin", 0]];
    [true, _origin, _speed, _sin, _tc - _t0, _drawnAt, _last, _tries]
};

// [object, xyFrom, xyTo, heightASL] call T_fnc_faceAt: where a level ray from xyFrom toward xyTo at the height
// first meets the object. Returns [pointASL, normal] or [].
T_fnc_faceAt = {
    params ["_obj", "_from", "_to", "_z"];
    private _ix = lineIntersectsSurfaces [[_from select 0, _from select 1, _z], [_to select 0, _to select 1, _z], objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) exitWith { [] };
    [(_ix select 0) select 0, (_ix select 0) select 1]
};

// [xy, fromZ] call T_fnc_topAt: the first surface straight down at xy from fromZ. Returns pointASL or [].
T_fnc_topAt = {
    params ["_xy", "_z"];
    private _ix = lineIntersectsSurfaces [[_xy select 0, _xy select 1, _z], [_xy select 0, _xy select 1, _z - 60], objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) exitWith { [] };
    (_ix select 0) select 0
};
