// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01, functions every machine needs. See README.md.
// Positions are ASL, rounded to the centimetre, so a snapshot is small enough to send.

SPK_local = createHashMap;
SPK_fnc_round = { _this apply { round (_x * 100) / 100 } };

// [rope] call SPK_fnc_segs: the ASL position of every segment of the rope, as this machine has it.
SPK_fnc_segs = {
    params ["_rope"];
    if (isNull _rope) exitWith { [] };
    (ropeSegments _rope) apply { (getPosASL _x) call SPK_fnc_round }
};

// [segs] call SPK_fnc_ground: the segments lying on the ground (spare length), as [count, centroid].
SPK_fnc_ground = {
    params ["_segs"];
    private _on = _segs select { (_x # 2) - getTerrainHeightASL _x < 0.4 };
    if (_on isEqualTo []) exitWith { [0, []] };
    private _sum = [0, 0, 0];
    { _sum = _sum vectorAdd _x } forEach _on;
    [count _on, _sum vectorMultiply (1 / count _on)]
};

// [segs] call SPK_fnc_atOrigin: how many segments lie within 100 m of the map origin.
SPK_fnc_atOrigin = { params ["_segs"]; { (_x # 0) ^ 2 + (_x # 1) ^ 2 < 10000 } count _segs };

// Runs on each game client when the server sends its snapshot: compares this machine's segments with
// the server's and reports to the server.
// _snap: [[name, rope, serverSegs], ...]
SPK_fnc_compare = {
    params ["_label", "_snap"];
    if (!hasInterface) exitWith {};
    private _out = _snap apply {
        _x params ["_name", "_rope", "_srv"];
        private _own = [_rope] call SPK_fnc_segs;
        private _max = -1; private _maxAt = -1;
        if (count _own == count _srv && { count _own > 0 }) then {
            { private _d = _x distance (_srv # _forEachIndex); if (_d > _max) then { _max = _d; _maxAt = _forEachIndex } } forEach _own;
        };
        ([_own] call SPK_fnc_ground) params ["_gOwnN", "_gOwnC"];
        ([_srv] call SPK_fnc_ground) params ["_gSrvN", "_gSrvC"];
        private _gDist = if (_gOwnC isEqualTo [] || { _gSrvC isEqualTo [] }) then { -1 } else { _gOwnC distance _gSrvC };
        [_name, isNull _rope, count _own, count _srv, round (_max * 1000) / 1000, _maxAt, _gOwnN, _gSrvN, round (_gDist * 1000) / 1000, [_own] call SPK_fnc_atOrigin]
    };
    if ((_label select [0, 3]) == "raw") then {
        { diag_log format ["AGHT_SPK|raw|%1|%2|%3|%4|ends=%5", name player, _label, _x # 0, [_x # 1] call SPK_fnc_segs, if (isNull (_x # 1)) then { [] } else { ropeEndPosition (_x # 1) }] } forEach _snap;
    };
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") then {
        { systemChat format ["SPK-01 %1: worst segment %2 m off (segment %3), spare length %4 m off", _x # 0, _x # 4, _x # 5, _x # 8] } forEach _out;
    };
    [name player, _label, _out] remoteExecCall ["SPK_fnc_report", 2];
};

// Runs on the server: stores and logs a client's comparison.
SPK_fnc_report = {
    params ["_who", "_label", "_out"];
    if (!isServer) exitWith {};
    private _byLabel = SPK_results getOrDefault [_label, createHashMap];
    _byLabel set [_who, _out];
    SPK_results set [_label, _byLabel];
    { diag_log format ["AGHT_SPK|cmp|%1|%2|rope=%3|null=%4|segs=%5/%6|maxDev=%7@%8|ground=%9/%10|groundDev=%11|atOrigin=%12",
        _who, _label, _x # 0, _x # 1, _x # 2, _x # 3, _x # 4, _x # 5, _x # 6, _x # 7, _x # 8, _x # 9] } forEach _out;
};
