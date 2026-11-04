// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The M00 let-go-damage test, driven by the server. See README.md.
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

// --- the scene: the castle tower of finding M00-004, 60 m north of the player, with a long rope from the
// first spot of its south top, 0.3 m to 1.2 m in from the edge, that the hook takes.
private _ground = getTerrainHeightASL [1000, 1035];
private _tw = createVehicle ["Land_Castle_01_tower_F", [1000, 1060, 0], [], 0, "CAN_COLLIDE"];
_tw setDir 0;
_tw setPosATL [1000, 1060, 0];
// In each direction from the centre, the spots 0.3 m to 1.2 m in from the outer edge of the level top more
// than 8 m up, as tests/m00-let-go-clock finds them.
private _c = [1000, 1060, _ground];
private _spots = [];
{
    private _dir = _x;
    private _v = [sin _dir, cos _dir, 0];
    private _top = [];
    for "_d" from 0 to 15 step 0.1 do {
        private _p = _c vectorAdd (_v vectorMultiply _d);
        private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 40], _p vectorAdd [0, 0, -1], objNull, objNull, true, 1, "GEOM", "NONE"];
        _top pushBack [_d, [(((_hit select 0) select 0) select 2) - _ground, -1] select (_hit isEqualTo [])];
    };
    private _edge = -1;
    { if ((_x select 1) > 8 && { _forEachIndex > 0 } && { abs ((_x select 1) - ((_top select (_forEachIndex - 1)) select 1)) < 0.03 }) then { _edge = _forEachIndex } } forEach _top;
    if (_edge >= 0) then {
        (_top select _edge) params ["_d", "_z"];
        { _spots pushBack [_c vectorAdd (_v vectorMultiply (_d - _x)) vectorAdd [0, 0, _z + 0.05], _dir] } forEach [0.3, 0.6, 0.9, 1.2];
    };
} forEach [180, 90, 270, 0];
if !(["scene", _spots isNotEqualTo [], ["spots", count _spots]] call T_fnc_check) exitWith { [false] call _done };

[_climber, "give", [_climber], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; _u addItem "agh_placed_long"; true }] call _on;
private _a = objNull;
private _onTop = [];
{
    _x params ["_spot", "_dir"];
    [_climber, "put-top", [_climber, _spot, _dir], { _this call T_fnc_put }] call _on;
    [_climber, "place", [_climber], { params ["_u"]; [_u, "agh_placed_long"] call agh_fnc_placeHook; true }] call _on;
    _t = diag_tickTime;
    waitUntil { uiSleep 0.1; count (allMissionObjects "agh_anchor") == 1 || { diag_tickTime - _t > 3 } };
    _a = (allMissionObjects "agh_anchor") param [0, objNull];
    if (!isNull _a) exitWith { _onTop = _x };
    diag_log text format ["AGH_T|place|spot=%1|dir=%2|up=%3", _spot call T_fnc_rv, _dir, !isNull _a];
} forEach _spots;
if !(["rope-up", !isNull _a, agh_ropeCount] call T_fnc_check) exitWith { [false] call _done };

// --- US-009 2, US-064 1, CLB-02: let gos held still 8 m up, at the default climb speed down and at 2 m/s,
// each against the game's own fall of the same unit at rest at the same point, twice. The leg damage and
// the damage of the let go are within 0.05 of each of the game's.
private _n = getMissionConfigValue ["t_count", 5];
private _sets = [[0.5, false], [2, true]];
{
    _x params ["_speed", "_whole"];
    for "_i" from 1 to _n do {
        private _r = [_climber, "case", [_climber, _a, _ground, _onTop, 8, _speed, _whole], { _this call T_fnc_damageCase }, 180] call _on;
        _r params [["_h", 0], ["_still", -1], ["_anim", ""], ["_letGo", []], ["_games", []]];
        private _ok = _letGo isNotEqualTo [] && { count _games == 2 };
        {
            private _g = _x;
            _ok = _ok && { abs ((_letGo param [1, 9]) - (_g param [1, -9])) <= 0.05 } && { abs ((_letGo param [3, 9]) - (_g param [3, -9])) <= 0.05 };
        } forEach _games;
        [format ["let-go-8m-as-the-game-fall-v%1%2-%3", _speed, ["", "-whole"] select _whole, _i], _ok,
            ["height", _h, "velocityBefore", _still, "anim", _anim, "letGo", _letGo, "gameFalls", _games]] call T_fnc_check;
        _t = diag_tickTime;
        waitUntil { uiSleep 0.1; isNull (_a getVariable ["agh_holder", objNull]) || { diag_tickTime - _t > 5 } };
    };
} forEach _sets;

// --- The game's own fall, with no rope: six agents of the climber's class at rest 8.00 m to 8.10 m up, 12 m
// out from the tower, the leg damage of each height (logged, not judged; finding M00-004).
private _ladder = [_climber, "ladder", [_climber, _ground], {
    params ["_u", "_ground"];
    private _ags = [];
    for "_i" from 0 to 5 do {
        _ags pushBack [createAgent [typeOf _u, [1012, 1030 + 3 * _i, 0], [], 0, "CAN_COLLIDE"], 8 + 0.02 * _i];
    };
    private _s = diag_tickTime;
    waitUntil { uiSleep 0.1; (_ags findIf { !isTouchingGround (_x select 0) }) == -1 || { diag_tickTime - _s > 5 } };
    { _x params ["_ag", "_h"]; _ag setDamage 0; _ag setPosASL [(getPosASL _ag) select 0, (getPosASL _ag) select 1, _ground + _h]; _ag setVelocity [0, 0, 0] } forEach _ags;
    _s = diag_tickTime;
    waitUntil { uiSleep 0.1; (_ags findIf { private _g = _x select 0; ((getPosASL _g) select 2) - _ground > 0.3 || { !isTouchingGround _g } || { vectorMagnitude velocity _g > 0.2 } }) == -1 || { diag_tickTime - _s > 10 } };
    private _r = _ags apply { [_x select 1, ((_x select 0) getHitPointDamage "HitLegs") call T_fnc_r3] };
    { deleteVehicle (_x select 0) } forEach _ags;
    _r
}, 60] call _on;
diag_log text format ["AGH_T|game-falls|heightAndLegs=%1", _ladder];

[T_allOk] call _done;
