// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01 follow-up (-Define SPK01_FOLLOW), functions every machine needs. See README.md.
// Every machine draws its own copy of each rope from the same inputs the server gives it: the shop,
// the lip, the foot and, for a moving rope, a global marker the server moves as a climber's hands would
// go. The server's copy is the reference each client is measured against.
// Positions are ASL, rounded to the centimetre.

// [point, polyline] call SPK_fnc_distPoly: the distance from the point to the nearest point of the line.
SPK_fnc_distPoly = {
    params ["_p", "_poly"];
    if (count _poly == 1) exitWith { _p distance (_poly # 0) };
    private _best = 1e9;
    for "_i" from 0 to (count _poly - 2) do {
        private _a = _poly # _i; private _ab = (_poly # (_i + 1)) vectorDiff _a;
        private _l2 = _ab vectorDotProduct _ab;
        private _t = if (_l2 < 1e-6) then { 0 } else { (((_p vectorDiff _a) vectorDotProduct _ab) / _l2) max 0 min 1 };
        _best = _best min (_p distance (_a vectorAdd (_ab vectorMultiply _t)));
    };
    _best
};

// [a, b] call SPK_fnc_hausdorff: the furthest any point of either line lies from the other line.
SPK_fnc_hausdorff = {
    params ["_a", "_b"];
    if (_a isEqualTo [] || { _b isEqualTo [] }) exitWith { 1e9 };
    private _m = 0;
    { _m = _m max ([_x, _b] call SPK_fnc_distPoly) } forEach _a;
    { _m = _m max ([_x, _a] call SPK_fnc_distPoly) } forEach _b;
    _m
};

// The local helper a local engine rope hangs from: a hidden, simulated quad bike made on this machine only.
SPK_fnc_localHelper = {
    params ["_posASL"];
    private _h = "C_Quadbike_01_F" createVehicleLocal [0, 0, 0];
    _h allowDamage false;
    _h setPosASL _posASL;
    _h hideObject true;
    _h
};

// [name] call SPK_fnc_pointsOf: this machine's points of a rope, from anchor to foot.
SPK_fnc_pointsOf = {
    params ["_name"];
    private _e = SPK_local getOrDefault [_name, []];
    if (_e isEqualTo []) exitWith { [] };
    _e params ["_kind", "_data"];
    switch (_kind) do {
        case "engine": { private _pts = []; { if (!isNull _x) then { _pts append ((ropeSegments _x) apply { (getPosASL _x) call SPK_fnc_round }) } } forEach _data; _pts };
        case "chain": { (_data get "P") apply { _x call SPK_fnc_round } };
        default { [] };
    };
};

// Runs on every machine (and on a joining one, from the JIP queue): builds this machine's own ropes.
// _defs: [[name, kind, shop, lipASL, footASL, length, nSegments, markerOrNull, unwindFrom], ...]
SPK_fnc_buildLocal = {
    params ["_defs"];
    if (isNil "SPK_local") then { SPK_local = createHashMap };
    SPK_movingLocal = [];
    {
        _x params ["_name", "_kind", "_b", "_lip", "_footPos", "_length", "_nSeg", "_marker", "_unwindFrom"];
        if (_kind == "engine") then {
            private _anchor = [_lip vectorAdd [0, 0, -1.5]] call SPK_fnc_localHelper;
            _anchor attachTo [_b];
            private _foot = [_footPos vectorAdd [0, 0, 0.1]] call SPK_fnc_localHelper;
            private _pad = "Land_HelipadEmpty_F" createVehicleLocal [0, 0, 0];
            _pad setPosASL _footPos;
            _foot attachTo [_pad];
            private _from = _anchor worldToModel (ASLToAGL _lip);
            private _to = _foot worldToModel (ASLToAGL _footPos);
            if (isNull _marker) then {
                private _len0 = [_length, _unwindFrom] select (_unwindFrom > 0);
                private _r = ropeCreate [_anchor, _from, _foot, _to, _len0, nil, nil, nil, [nil, _nSeg] select (_nSeg > 0)];
                if (_unwindFrom > 0) then { [_r, _length] spawn { params ["_r", "_l"]; sleep 2; ropeUnwind [_r, 3, _l, false] } };
                SPK_local set [_name, ["engine", [_r]]];
            } else {
                // Split at a local helper that follows the server's marker: a top rope to it, a bottom rope from it.
                private _hands = [getPosASL _marker] call SPK_fnc_localHelper;
                private _off = _b worldToModel (ASLToAGL getPosASL _marker);
                _hands attachTo [_b, _off];
                private _hp = getPosASL _marker;
                private _topLen = _lip distance _hp;
                private _rTop = ropeCreate [_anchor, _from, _hands, [0, 0, 0], _topLen];
                private _rBot = ropeCreate [_hands, [0, 0, 0], _foot, _to, _length - _topLen];
                SPK_local set [_name, ["engine", [_rTop, _rBot]]];
                SPK_movingLocal pushBack [_name, _b, _hands, _marker, _lip, _rTop, _rBot, _length];
            };
        };
    } forEach _defs;
    diag_log format ["AGHT_SPK|built|%1|ropes=%2|ropesSeen=%3", [name player, "server"] select isServer, count SPK_local, count (allMissionObjects "Rope")];
    // The moving ropes follow their marker every frame on this machine.
    if (SPK_movingLocal isNotEqualTo []) then {
        addMissionEventHandler ["EachFrame", {
            {
                _x params ["_name", "_b", "_hands", "_marker", "_lip", "_rTop", "_rBot", "_length"];
                private _mp = getPosASLVisual _marker;
                _hands attachTo [_b, _b worldToModel (ASLToAGL _mp)];
                private _top = _lip distance _mp;
                if (abs (ropeLength _rTop - _top) > 0.05) then {
                    ropeUnwind [_rTop, 5, _top, false];
                    ropeUnwind [_rBot, 5, _length - _top, false];
                };
            } forEach SPK_movingLocal;
        }];
    };
};

// Runs on each game client: compares its own ropes with the server's and reports.
// _snap: [[name, serverPoints], ...]
SPK_fnc_compareLocal = {
    params ["_label", "_snap"];
    if (!hasInterface) exitWith {};
    private _out = _snap apply {
        _x params ["_name", "_srv"];
        private _own = [_name] call SPK_fnc_pointsOf;
        private _h = [_own, _srv] call SPK_fnc_hausdorff;
        ([_own] call SPK_fnc_ground) params ["_gOwnN", "_gOwnC"];
        ([_srv] call SPK_fnc_ground) params ["_gSrvN", "_gSrvC"];
        private _gDist = if (_gOwnC isEqualTo [] || { _gSrvC isEqualTo [] }) then { -1 } else { _gOwnC distance _gSrvC };
        // null, own count, server count, worst distance, at (unused), ground counts, ground centre distance, at origin
        [_name, _own isEqualTo [], count _own, count _srv, round (_h * 1000) / 1000, -1, _gOwnN, _gSrvN, round (_gDist * 1000) / 1000, [_own] call SPK_fnc_atOrigin]
    };
    if ((_label select [0, 3]) == "raw") then {
        { diag_log format ["AGHT_SPK|raw|%1|%2|%3|%4", name player, _label, _x # 0, [_x # 0] call SPK_fnc_pointsOf] } forEach _snap;
        diag_log format ["AGHT_SPK|ropesSeen|%1|%2|%3|cost=%4", name player, _label, count (allMissionObjects "Rope"), if (isNil "SPK_cost") then { [] } else { SPK_cost }];
    };
    [name player, _label, _out] remoteExecCall ["SPK_fnc_report", 2];
};
