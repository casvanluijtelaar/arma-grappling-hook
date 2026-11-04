// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The M01 thrown-hook test, driven by the server. See README.md.
private _run = call compile preprocessFileLineNumbers "agh_run.sqf";
private _mp = isMultiplayer;
private _late = (_run get "lateClients") > 0;
private _done = { params ["_ok"]; diag_log text format ["AGH_T|verdict|%1", ["FAIL", "PASS"] select _ok]; [_ok] call compile preprocessFileLineNumbers "agh_done.sqf" };
private _on = {
    params ["_u", "_label", "_args", "_code", ["_ceiling", 30]];
    private _res = [_u, [name _u], _label, _args, _code, _ceiling] call T_fnc_ask;
    _res getOrDefault [name _u, "noReport"]
};
private _put = {
    params ["_u", "_pos", "_dir"];
    [_u, "put", [_u, _pos, _dir], { _this call T_fnc_put }] call _on;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; (getPosASL _u) distance2D _pos < 0.3 || { diag_tickTime - _t > 10 } };
};

private _t = diag_tickTime;
waitUntil { uiSleep 0.5; (!isNil "p1" && { isPlayer p1 }) || { diag_tickTime - _t > 180 } };
private _thrower = p1;
if !(["player-in", isPlayer _thrower, name _thrower] call T_fnc_check) exitWith { [false] call _done };
[_thrower, "ready", [], { waitUntil { uiSleep 0.1; !isNull player && { alive player } && { !isNil "agh_rope_list" } }; true }, 60] call _on;
private _watchers = (allPlayers - entities "HeadlessClient_F") select { _x != _thrower };

// --- the scene, VR, simulation off: a stack of two containers S, one container C, a concrete wall W, a car,
// a soldier, a wire fence and a tree. -------------------------------------------------------------------------
private _z0 = getTerrainHeightASL [1000, 1000];
private _mk = {
    params ["_cls", "_xy", "_dir", ["_dz", 0]];
    private _o = createVehicle [_cls, [_xy select 0, _xy select 1, 0], [], 0, "CAN_COLLIDE"];
    _o enableSimulationGlobal false;
    _o setDir _dir;
    _o setPosASL [_xy select 0, _xy select 1, _z0 + _dz];
    _o
};
private _s1 = ["Land_Cargo20_military_green_F", [1000, 1040], 0] call _mk;
private _bb = boundingBoxReal _s1;
private _ch = ((_bb select 1) select 2) - ((_bb select 0) select 2);
["Land_Cargo20_military_green_F", [1000, 1040], 0, _ch] call _mk;
private _c = ["Land_Cargo20_military_green_F", [1000, 1070], 0] call _mk;
private _w = ["Land_CncWall4_F", [1030, 1040], 0] call _mk;
["B_MRAP_01_F", [1060, 1000], 90] call _mk;
private _man = (createGroup west) createUnit ["B_Soldier_F", [1075, 1000, 0], [], 0, "CAN_COLLIDE"];
_man disableAI "ALL";
_man setPosASL [1075, 1000, _z0];
private _fence = ["Land_New_WiredFence_5m_F", [1090, 1000], 0] call _mk;
private _tree = createSimpleObject ["a3\plants_f\tree\t_ficusb1s_f.p3d", [1105, 1006, _z0]];
sleep 1;

// The user's check (manual mode): the scene, and hooks for every player present; nothing more is driven.
if (_run get "manual") exitWith {
    {
        [_x, "give", [_x], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; for "_i" from 1 to 4 do { _u addMagazine "agh_hook_short"; _u addMagazine "agh_hook_long" }; true }] call _on;
    } forEach (allPlayers - entities "HeadlessClient_F");
};

private _sTop = ([[998, 1040], _z0 + 20] call T_fnc_topAt) param [2, -1];
private _sSouth = (([_s1, [998, 1020], [998, 1060], _z0 + 4] call T_fnc_faceAt) param [0, [0, 0, 0]]) select 1;
private _sNorth = (([_s1, [1002, 1060], [1002, 1020], _z0 + 4] call T_fnc_faceAt) param [0, [0, 0, 0]]) select 1;
private _sEast = (([_s1, [1020, 1040], [980, 1040], _z0 + 4] call T_fnc_faceAt) param [0, [0, 0, 0]]) select 0;
private _cSouth = (([_c, [1000, 1060], [1000, 1080], _z0 + 1] call T_fnc_faceAt) param [0, [0, 0, 0]]) select 1;
private _wFace = (([_w, [1030, 1030], [1030, 1050], _z0 + 1] call T_fnc_faceAt) param [0, [0, 0, 0]]) select 1;
private _wTopP = [[1030, _wFace + 0.05], _z0 + 20] call T_fnc_topAt;
private _wTop = _wTopP param [2, -1];
private _carTop = [[1060, 1000], _z0 + 20] call T_fnc_topAt;
private _fenceHit = [_fence, [1090, 993], [1090, 1007], _z0 + 1] call T_fnc_faceAt;
if (_fenceHit isEqualTo []) then {
    _fence setDir 90; _fence setPosASL [1090, 1000, _z0];
    sleep 0.5;
    _fenceHit = [_fence, [1090, 993], [1090, 1007], _z0 + 1] call T_fnc_faceAt;
};
private _treeHit = [_tree, [1105, 996], [1105, 1012], _z0 + 2.5] call T_fnc_faceAt;
["scene", _sTop - _z0 > 4.5 && { _sSouth > 1030 } && { _sNorth > _sSouth } && { _cSouth > 1060 } && { _wTop - _z0 > 1.5 } && { _carTop isNotEqualTo [] } && { _fenceHit isNotEqualTo [] } && { _treeHit isNotEqualTo [] },
    ["sTop", (_sTop - _z0) call T_fnc_r, "sSouth", _sSouth call T_fnc_r, "sNorth", _sNorth call T_fnc_r, "sEast", _sEast call T_fnc_r, "cSouth", _cSouth call T_fnc_r,
     "wFace", _wFace call T_fnc_r, "wTop", (_wTop - _z0) call T_fnc_r, "car", _carTop call T_fnc_rv, "fence", _fenceHit isNotEqualTo [], "tree", _treeHit isNotEqualTo []]] call T_fnc_check;

private _soundsOk = ["agh_snd_catch", "agh_snd_miss"] apply { fileExists ((getArray (configFile >> "CfgSounds" >> _x >> "sound")) param [0, ""]) };
["FB-02-files", _soundsOk isEqualTo [true, true] && { ((getArray (configFile >> "CfgSounds" >> "agh_snd_catch" >> "sound")) select 0) != ((getArray (configFile >> "CfgSounds" >> "agh_snd_miss" >> "sound")) select 0) }, _soundsOk] call T_fnc_check;

// --- one throw: the thrower stands, throws with the game's throw, and the server judges its decision. --------
private _holders = { allMissionObjects "agh_hook_holder" };
private _anchors = { allMissionObjects "agh_anchor" };
T_missed = [];
private _throw = {
    params ["_label", "_mag", "_from", "_dir", "_target", "_angle", "_expect", "_reason", ["_lip", []]];
    [_thrower, [_from select 0, _from select 1, _z0], _dir] call _put;
    private _n = count T_decided;
    private _ns = count T_sounds;
    private _a0 = call _anchors;
    private _h0 = call _holders;
    private _count0 = agh_ropeCount;
    private _mags0 = [_thrower, "mags", [_thrower, _mag], { params ["_u", "_m"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; if !(_m in magazines _u) then { _u addMagazine _m }; { _x == _m } count magazines _u }] call _on;
    private _r = [_thrower, "throw-" + _label, [_thrower, _mag, _target, _angle], { _this call T_fnc_throw }, 40] call _on;
    _r params [["_thrown", false], ["_origin", []], ["_speed", 0], ["_sin", 0], ["_flight", -1], ["_drawnAt", -1], ["_last", []], ["_tries", 0]];
    private _t = diag_tickTime;
    waitUntil { sleep 0.05; count T_decided > _n || { diag_tickTime - _t > 10 } };
    sleep 0.5;
    private _dec = T_decided select [_n];
    private _snd = T_sounds select [_ns];
    private _newA = (call _anchors) - _a0;
    private _newH = (call _holders) - _h0;
    private _d = _dec param [0, []];
    private _ok = _thrown && { count _dec == 1 } && { (_d param [2, ""]) == _expect } && { (_d param [3, "-"]) == _reason } && { (_d param [0, objNull]) == _thrower } && { (_d param [1, ""]) == _mag };
    [format ["decided-%1", _label], _ok, ["decided", _dec apply { [name (_x select 0), _x select 1, _x select 2, _x select 3] }, "tries", _tries, "flight", _flight call T_fnc_r, "last", _last call T_fnc_rv]] call T_fnc_check;
    private _mags1 = [_thrower, "mags", [_thrower, _mag], { params ["_u", "_m"]; { _x == _m } count magazines _u }] call _on;
    if (_expect == "catch") then {
        private _a = _newA param [0, objNull];
        private _pos = getPosASL _a;
        private _f = _a getVariable ["agh_facing", -1];
        private _tw = (getPosASL _thrower) vectorDiff _pos;
        private _toward = ((sin _f) * (_tw select 0) + (cos _f) * (_tw select 1)) > 0;
        private _bottom = _a getVariable ["agh_bottomASL", [0, 0, 0]];
        private _pose = [_a, []] call agh_fnc_ropePose;
        private _coil = _pose select { (_x select 2) < _z0 + 0.1 };
        private _cc = [0, 0, 0];
        { _cc = _cc vectorAdd _x } forEach _coil;
        if (_coil isNotEqualTo []) then { _cc = _cc vectorMultiply (1 / count _coil) };
        private _coilOut = ((sin _f) * ((_cc vectorDiff _pos) select 0) + (cos _f) * ((_cc vectorDiff _pos) select 1)) > 0.3;
        [format ["US-001-1-%1", _label], count _newA == 1 && { _lip isEqualTo [] || { (_pos distance _lip) < 0.5 } } && { _drawnAt >= 0 } && { _drawnAt <= 1 } && { (_a getVariable ["agh_source", ""]) == "thrown" } && { (_a getVariable ["agh_item", ""]) == _mag },
            ["anchors", count _newA, "lip", _pos call T_fnc_rv, "expected", _lip call T_fnc_rv, "drawnAfterContact", _drawnAt call T_fnc_r, "source", _a getVariable ["agh_source", ""], "length", _a getVariable ["agh_length", -1]]] call T_fnc_check;
        [format ["US-001-2-%1", _label], _toward && { abs ((_bottom select 2) - _z0) < 0.3 } && { _coilOut } && { isNull attachedTo _a } && { (attachedObjects _thrower) isEqualTo [] },
            ["facing", _f call T_fnc_r, "towardThrower", _toward, "bottomAboveGround", ((_bottom select 2) - _z0) call T_fnc_r, "coilPoints", count _coil, "coilOut", _coilOut, "attached", attachedObjects _thrower]] call T_fnc_check;
        private _catchS = _snd select { (_x select 0) == "agh_snd_catch" };
        [format ["US-001-3-%1", _label], count _snd == 1 && { count _catchS == 1 } && { (((_catchS select 0) select 1) distance _pos) < 0.05 }, ["sounds", _snd apply { [_x select 0, (_x select 1) call T_fnc_rv] }]] call T_fnc_check;
        [format ["US-001-4-%1", _label], _mags1 == _mags0 - 1 && { agh_ropeCount == _count0 + 1 } && { _newH isEqualTo [] }, ["magsBefore", _mags0, "magsAfter", _mags1, "count", [_count0, agh_ropeCount], "holders", count _newH]] call T_fnc_check;
    } else {
        private _h = _newH param [0, objNull];
        private _touched = _last;
        private _t2 = diag_tickTime;
        waitUntil { sleep 0.2; isNull _h || { vectorMagnitude velocity _h < 0.05 && { diag_tickTime - _t2 > 1 } } || { diag_tickTime - _t2 > 8 } };
        private _hp = getPosASL _h;
        private _under = lineIntersectsSurfaces [_hp vectorAdd [0, 0, 0.3], _hp vectorAdd [0, 0, -0.6], _h, objNull, true, 1, "GEOM", "VIEW"];
        private _fell = _under isNotEqualTo [] || { (_hp select 2) - _z0 < 0.3 };
        [format ["miss-holder-%1", _label], count _newH == 1 && { (magazineCargo _h) isEqualTo [_mag] } && { _fell } && { vectorMagnitude velocity _h < 0.05 } && { _newA isEqualTo [] } && { agh_ropeCount == _count0 } && { _mags1 == _mags0 - 1 },
            ["holders", count _newH, "cargo", magazineCargo _h, "touched", _touched call T_fnc_rv, "rest", _hp call T_fnc_rv, "speed", (vectorMagnitude velocity _h) call T_fnc_r, "anchors", count _newA, "mags", [_mags0, _mags1]]] call T_fnc_check;
        private _missS = _snd select { (_x select 0) == "agh_snd_miss" };
        [format ["miss-sound-%1", _label], count _snd == 1 && { count _missS == 1 } && { _touched isEqualTo [] || { (((_missS select 0) select 1) distance _touched) < 1 } }, ["sounds", _snd apply { [_x select 0, (_x select 1) call T_fnc_rv] }]] call T_fnc_check;
        T_missed pushBack [_label, _h, _mag];
    };
    [_r, _newA param [0, objNull], _newH param [0, objNull]]
};

// --- US-001, US-025 3: catches on the passing ROPE-03 targets, the container and the wall top ----------------
["top", "agh_hook_short", [998, _sSouth - 9], 0, [998, _sSouth + 1, _sTop], 45, "catch", "", [998, _sSouth, _sTop]] call _throw;
["face", "agh_hook_short", [1002, _sNorth + 9], 180, [1002, _sNorth, _sTop - 0.3], 0, "catch", "", [1002, _sNorth, _sTop]] call _throw;
["wall", "agh_hook_short", [1030, _wFace - 7], 0, _wTopP, 45, "catch", "", [1030, _wFace, _wTop]] call _throw;

// --- US-025 1 and 2, US-016 1, 2, 4: misses ----------------------------------------------------------------
["wallface", "agh_hook_short", [1000, _cSouth - 8], 0, [1000, _cSouth, _z0 + 1], 0, "miss", "noEdge"] call _throw;
["vehicle", "agh_hook_short", [1060, 990], 0, _carTop, 45, "miss", "noEdge"] call _throw;
["person", "agh_hook_short", [1075, 992], 0, (getPosASL _man) vectorAdd [0, 0, 1.3], 0, "miss", "noEdge"] call _throw;
["fence", "agh_hook_short", [1090, 993], 0, _fenceHit select 0, 0, "miss", "noEdge"] call _throw;
["tree", "agh_hook_short", [1105, 996], 0, _treeHit select 0, 0, "miss", "noEdge"] call _throw;
// THR-01: thrown as the game throws it, onto open ground to the south.
private _g = ["ground", "agh_hook_short", [1000, 980], 180, [], 0, "miss", "noEdge"] call _throw;
(_g select 0) params ["", "_o", "_v", "_s", "", "", "_last"];
private _want = [_s] call agh_fnc_throwSpeed;
private _range = if (_o isEqualTo [] || { _last isEqualTo [] }) then { -1 } else {
    private _h = (_o select 2) - _z0;
    private _vz = _v * _s;
    private _tt = (_vz + sqrt ((_vz * _vz) + 2 * 9.81 * _h)) / 9.81;
    _v * sqrt (1 - _s * _s) * _tt
};
private _flew = if (_o isEqualTo [] || { _last isEqualTo [] }) then { -1 } else { _o distance2D _last };
["THR-01-speed", abs (_v - _want) < 0.5 && { abs (_flew - _range) < 1 }, ["speed", _v call T_fnc_r, "settingsSpeed", _want call T_fnc_r, "sinElevation", _s call T_fnc_r, "flew", _flew call T_fnc_r, "ballistic", _range call T_fnc_r]] call T_fnc_check;

// --- US-018 1 and 2, US-015 3: an edge 20 m away, beyond the short rope and within the long one ------------
private _farFrom = [_sEast + 20.5, 1040];
["far-short", "agh_hook_short", _farFrom, 270, [_sEast - 1, 1039.6, _sTop], 45, "miss", "outOfReach"] call _throw;
["far-long", "agh_hook_long", _farFrom, 270, [_sEast - 1, 1040, _sTop], 45, "catch", "", [_sEast, 1040, _sTop]] call _throw;

// --- US-061: forged landings, sent by the thrower's machine for its own unit ------------------------------
_watchers = (allPlayers - entities "HeadlessClient_F") select { _x != _thrower };
[_thrower, [998, _sSouth - 9, _z0], 0] call _put;
private _forge = {
    params ["_label", "_args", "_expect", ["_reason", ""]];
    private _n = count T_decided;
    private _a0 = call _anchors;
    private _h0 = call _holders;
    [_thrower, "forge-" + _label, [_args], { params ["_a"]; _a remoteExecCall ["agh_fnc_srvLanding", 2]; true }] call _on;
    private _t = diag_tickTime;
    waitUntil { sleep 0.05; count T_decided > _n || { diag_tickTime - _t > 3 } };
    private _dec = T_decided select [_n];
    private _newA = (call _anchors) - _a0;
    private _newH = (call _holders) - _h0;
    private _ok = _newA isEqualTo [] && { _newH isEqualTo [] } && { if (_expect == "") then { _dec isEqualTo [] } else { count _dec == 1 && { ((_dec select 0) select 2) == "miss" } && { ((_dec select 0) select 3) == _reason } } };
    [format ["US-061-4-no-throw-%1", _label], _ok, ["decided", _dec apply { [_x select 2, _x select 3] }, "anchors", count _newA, "holders", count _newH]] call T_fnc_check;
};
private _me = getPosASL _thrower;
private _hand = _me vectorAdd [0, 0, 1.5];
private _topPt = [998.5, _sSouth + 1, _sTop];
[_thrower, [998, _sSouth - 25, _z0], 0] call _put;
["1-beyond-reach", [_thrower, "agh_hook_short", (getPosASL _thrower) vectorAdd [0, 0, 1.5], _topPt, [0, 0, 1], objNull], ""] call _forge;
[_thrower, [998, _sSouth - 9, _z0], 0] call _put;
["2-origin-6m", [_thrower, "agh_hook_short", _hand vectorAdd [6, 0, 0], _topPt, [0, 0, 1], objNull], ""] call _forge;
["3-no-edge-face", [_thrower, "agh_hook_short", _hand, [998.5, _sSouth, _z0 + 2], [0, -1, 0], _s1], ""] call _forge;
["3-no-edge-air", [_thrower, "agh_hook_short", _hand, [998.5, _sSouth - 3, _z0 + 6], [0, 0, 1], objNull], ""] call _forge;
["malformed-types", [_thrower, "agh_hook_short", "here", _topPt, [0, 0, 1], objNull], ""] call _forge;
["malformed-count", [_thrower, "agh_hook_short", _hand, _topPt], ""] call _forge;
["malformed-item", [_thrower, "HandGrenade", _hand, _topPt, [0, 0, 1], objNull], ""] call _forge;
["malformed-vector", [_thrower, "agh_hook_short", [1, 2], _topPt, [0, 0, 1], objNull], ""] call _forge;
["arrival-ignored", [_thrower, "agh_hook_short", _hand, [998.5, _sSouth, _z0 + 2], [0, -1, 0], _s1, [1, 2]], ""] call _forge;
if (_mp && { _watchers isNotEqualTo [] }) then {
    ["other-unit", [_watchers select 0, "agh_hook_short", _hand, _topPt, [0, 0, 1], objNull], ""] call _forge;
};

// --- PERF-06: the server's cost of a landing decision, the edge check of the two container catches --------
private _times = [];
{
    _x params ["_p", "_n", "_o"];
    for "_i" from 1 to 20 do {
        isNil {
            private _t1 = diag_tickTime;
            [_p, _n vectorMultiply -1, _o, objNull] call agh_fnc_findEdge;
            _times pushBack ((diag_tickTime - _t1) * 1000);
        };
    };
} forEach [[[998, _sSouth + 1, _sTop], [0, 0, 1], [998, _sSouth - 9, _z0 + 1.5]], [[1002, _sNorth, _sTop - 0.3], [0, 1, 0], [1002, _sNorth + 9, _z0 + 1.5]]];
private _mean = 0; { _mean = _mean + _x } forEach _times; _mean = _mean / count _times;
diag_log text format ["AGH_T|perf|landingMs|mean=%1|max=%2|n=%3|clock resolves about 1 ms", _mean call T_fnc_r, (selectMax _times) call T_fnc_r, count _times];

// --- US-016 3: the thrower takes the hook that missed onto open ground with the game's Take --------------
private _gh = (T_missed select { (_x select 0) == "ground" }) param [0, ["", objNull, ""]];
_gh params ["", "_gHolder", "_gMag"];
if (!isNull _gHolder) then {
    [_thrower, (getPosASL _gHolder) vectorAdd [0, -1, 0], 0] call _put;
    private _took = [_thrower, "take", [_thrower, _gHolder, _gMag], {
        params ["_u", "_h", "_m"];
        private _n0 = { _x == _m } count magazines _u;
        _u action ["TakeMagazine", _h, _m];
        private _t = diag_tickTime;
        waitUntil { sleep 0.1; ({ _x == _m } count magazines _u) > _n0 || { diag_tickTime - _t > 5 } };
        [({ _x == _m } count magazines _u) - _n0, isNull _h || { (magazineCargo _h) isEqualTo [] }]
    }] call _on;
    ["US-016-3-take", _took isEqualTo [1, true], ["gained", _took]] call T_fnc_check;
};

// --- join in progress (dedicated): a late player and the watchers read every rope and missed hook as the
// server has them ---------------------------------------------------------------------------------------
private _ids = (call _anchors) apply { netId _x };
_ids sort true;
private _expected = [_ids, count ((call _holders) select { (magazineCargo _x) isNotEqualTo [] })];
private _readers = +_watchers;
if (_late) then {
    diag_log text "AGH_TEST|START|p3";
    _t = diag_tickTime;
    waitUntil { sleep 0.5; (allPlayers findIf { name _x == "p3" }) > -1 || { diag_tickTime - _t > 120 } };
    private _p3 = allPlayers select { name _x == "p3" };
    if !(["late-in", _p3 isNotEqualTo [], name _thrower] call T_fnc_check) exitWith {};
    _readers pushBack (_p3 select 0);
};
{
    private _u = _x;
    private _r = [_u, "reads-" + name _u, [_expected], {
        params ["_e"];
        private _t = diag_tickTime;
        private _got = [];
        waitUntil {
            sleep 0.2;
            _got = [(agh_rope_list select { !isNil { _x getVariable "agh_length" } }) apply { netId _x }, count ((allMissionObjects "agh_hook_holder") select { (magazineCargo _x) isNotEqualTo [] })];
            (_got select 0) sort true;
            _got isEqualTo _e || { diag_tickTime - _t > 20 }
        };
        _got
    }, 30] call _on;
    [format ["reads-%1", name _u], _r isEqualTo _expected, ["got", _r, "server", _expected]] call T_fnc_check;
} forEach _readers;

// --- US-016 4: every other missed hook still lies there with its hook -----------------------------------
private _left = T_missed select { (_x select 0) != "ground" };
["US-016-4-stays", (_left findIf { isNull (_x select 1) || { (magazineCargo (_x select 1)) isNotEqualTo [_x select 2] } }) == -1,
    ["missed", _left apply { [_x select 0, !isNull (_x select 1), magazineCargo (_x select 1)] }]] call T_fnc_check;

[T_allOk] call _done;
