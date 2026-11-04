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

// [unit, magazine, forgery] call T_fnc_throwForge, scheduled where the unit is local: throws the hook with the
// game's own throw (forceWeaponFire, up to four tries) as it flies, onto open ground. A frame after the hook
// leaves the hand, while it flies, it sends the server the forgery, if any: [itemClass, touchedASL], a report
// for this throw with the origin the mod recorded, shifted by originShift, and a forged item or touched point
// ([itemClass, touchedASL, originShift]). It records the hook's real
// report as the mod sends it. Returns [thrown, the real report [unit, item, origin, touched, normal, object,
// velocity] or []].
T_fnc_throwForge = {
    params ["_u", "_mag", ["_forgery", []]];
    private _muzzle = ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] select (_mag == "agh_hook_long");
    if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
    if !(_mag in magazines _u) then { _u addMagazine _mag };
    T_proj = objNull;
    T_real = [];
    T_forgery = _forgery;
    private _eh = _u addEventHandler ["FiredMan", {
        params ["_u", "", "", "", "_ammo", "_mag", "_p"];
        if (_ammo != "agh_ammo_hook") exitWith {};
        T_proj = _p;
        [{
            params ["_u", "_mag", "_p"];
            if (isNull _p) exitWith {};
            private _origin = (_p getVariable ["agh_throw", [0, 0, []]]) select 2;
            _p addEventHandler ["HitPart", {
                params ["_p", "_object", "", "_pos", "_velocity", "_normal"];
                if (T_real isEqualTo []) then { T_real = [_p getVariable ["T_u", objNull], _p getVariable ["T_mag", ""], _p getVariable ["T_origin", []], _pos, _normal, _object, _velocity] };
            }];
            _p setVariable ["T_u", _u];
            _p setVariable ["T_mag", _mag];
            _p setVariable ["T_origin", _origin];
            if (T_forgery isNotEqualTo []) then {
                T_forgery params ["_fItem", "_fTouched", ["_fShift", [0, 0, 0]]];
                [_u, _fItem, _origin vectorAdd _fShift, _fTouched, [0, 0, 1], objNull, []] remoteExecCall ["agh_fnc_srvLanding", 2];
            };
        }, [_u, _mag, _p]] call CBA_fnc_execNextFrame;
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
    if (isNull T_proj) exitWith { [false, []] };
    private _t0 = diag_tickTime;
    waitUntil { sleep 0.02; isNull T_proj || { diag_tickTime - _t0 > 15 } };
    [true, T_real]
};
// [xy, fromZ] call T_fnc_topAt: the first surface straight down at xy from fromZ. Returns pointASL or [].
T_fnc_topAt = {
    params ["_xy", "_z"];
    private _ix = lineIntersectsSurfaces [[_xy select 0, _xy select 1, _z], [_xy select 0, _xy select 1, _z - 60], objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) exitWith { [] };
    (_ix select 0) select 0
};
