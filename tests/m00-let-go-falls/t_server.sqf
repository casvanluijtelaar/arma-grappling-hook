// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The M00 let-go-falls test, driven by the server. See README.md.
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

// --- the scene: seven containers stacked 40 m north of the player, simulation off, as in m00-placed-rope --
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
private _ground = getTerrainHeightASL [1000, 1035];
private _topHit = lineIntersectsSurfaces [[1000, 1040, _ground + 40], [1000, 1040, _ground], objNull, objNull, true, 1, "GEOM", "VIEW"];
private _topZ = if (_topHit isEqualTo []) then { -1 } else { ((_topHit select 0) select 0) select 2 };
["scene", _topZ - _ground > 17, ["topAboveGround", (_topZ - _ground) call T_fnc_r]] call T_fnc_check;
private _onTop = [998, 1040 - 1.24 + 0.6, _topZ];

// A long rope from the south lip, reaching the ground.
[_climber, "give", [_climber], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; _u addItem "agh_placed_long"; true }] call _on;
[_climber, "put-top", [_climber, _onTop, 180], { _this call T_fnc_put }] call _on;
[_climber, "place", [_climber], { params ["_u"]; [_u, "agh_placed_long"] call agh_fnc_placeHook; true }] call _on;
_t = diag_tickTime;
waitUntil { uiSleep 0.1; count (allMissionObjects "agh_anchor") == 1 || { diag_tickTime - _t > 10 } };
private _a = (allMissionObjects "agh_anchor") param [0, objNull];
if !(["rope-up", !isNull _a, agh_ropeCount] call T_fnc_check) exitWith { [false] call _done };

// --- US-009 1, CLB-02: from the top, climb down to a height, hold still, wait, let go. Each let go must
// drop the player: off the rope in the frame, 5 cm lower within 0.3 s, and on the ground before the ceiling.
// The waits after the hold starts run from the same frame to 2 s, the heights 2 m to 5 m, where a held
// player was seen to stay in the air (finding M00-002).
private _cases = [];
{
    private _height = _x;
    { _cases pushBack [_height, _x] } forEach [0, 1, 0.1, 0.5, 2];
} forEach [2, 3, 5];
// The let gos run one after another, as a player does them, first at the frame rate the game gives, then
// with each frame held to about 50 ms, the rate of the run where the player stayed in the air.
[_climber, "slow", [], { T_slowEh = -1; true }] call _on;
private _all = _cases + (_cases apply { _x + [true] });
{
    _x params ["_height", "_wait", ["_slowed", false]];
    if (_slowed && { _forEachIndex == count _cases }) then {
        [_climber, "slow-on", [], { T_slowEh = addMissionEventHandler ["EachFrame", { private _s = diag_tickTime; for "_i" from 1 to 1e7 do { if (diag_tickTime - _s >= 0.045) exitWith {} } }]; true }] call _on;
    };
    [_climber, "put-top", [_climber, _onTop, 180], { _this call T_fnc_put }] call _on;
    private _r = [_climber, "case", [_climber, _a, _height, _wait, _ground], {
        params ["_u", "_a", "_height", "_wait", "_ground"];
        [_u, _a] call agh_fnc_getOn;
        if !([_u, "AT_TOP", 10] call T_fnc_waitState) exitWith { ["notOn", _u getVariable ["agh_climbState", ""]] };
        // The way down runs fast, the last metre at the set speed, so the stop is a player's.
        private _speed = agh_speedDown;
        agh_speedDown = 5;
        [_u, "down", (((getPosASL _u) select 2) - _ground) - _height - 1, 20] call T_fnc_climb;
        agh_speedDown = _speed;
        [_u, "down", 1, 10] call T_fnc_climb;
        // The wait: 0 lets go in the frame the input stops, 1 the next frame, else seconds.
        switch (true) do {
            case (_wait == 1): { private _f = diag_frameNo; waitUntil { diag_frameNo > _f } };
            case (_wait > 0 && { _wait < 1 } || { _wait > 1 }): { private _s = diag_tickTime; waitUntil { diag_tickTime - _s >= _wait } };
        };
        private _state = _u getVariable ["agh_climbState", ""];
        private _z0 = (getPosASL _u) select 2;
        private _f0 = diag_frameNo;
        private _t0 = diag_tickTime;
        private _g0 = time;
        [_u] call agh_fnc_letGo;
        private _off = (_u getVariable ["agh_climbState", ""]) isEqualTo "OFF";
        waitUntil { (_z0 - ((getPosASL _u) select 2)) >= 0.05 || { diag_tickTime - _t0 > 2 } };
        private _lower = [diag_tickTime - _t0, -1] select ((_z0 - ((getPosASL _u) select 2)) < 0.05);
        // The game time that passed in the same wait: less than the real time when the game's simulation stopped.
        private _game = time - _g0;
        private _real = diag_tickTime - _t0;
        private _landed = [_u, 15] call T_fnc_waitLanded;
        private _rest = (((getPosASL _u) select 2) - _ground);
        // A fall heals for the next case, ACE's medical included.
        if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [_u] call ace_medical_treatment_fnc_fullHealLocal };
        _u setDamage 0;
        [_state, (_z0 - _ground) call T_fnc_r, _off, _lower call T_fnc_r, _landed call T_fnc_r, _rest call T_fnc_r, diag_frameNo - _f0, [_real call T_fnc_r, _game call T_fnc_r]]
    }, 60] call _on;
    _r params [["_state", ""], ["_at", 0], ["_off", false], ["_lower", -1], ["_landed", 99], ["_rest", 99]];
    [format ["let-go-falls-h%1-wait%2%3", _height, _wait, ["", "-slow"] select _slowed], _off && { _lower >= 0 } && { _lower <= 0.3 } && { _rest < 0.3 },
        ["state", _state, "height", _at, "off", _off, "secondsTo5cmLower", _lower, "landedIn", _landed, "restsAboveGround", _rest, "frames", _r param [6, -1], "realAndGameSecondsToLower", _r param [7, []]]] call T_fnc_check;
    _t = diag_tickTime;
    waitUntil { uiSleep 0.1; isNull (_a getVariable ["agh_holder", objNull]) || { diag_tickTime - _t > 5 } };
} forEach _all;
[_climber, "slow-off", [], { if (T_slowEh >= 0) then { removeMissionEventHandler ["EachFrame", T_slowEh] }; true }] call _on;

// --- US-064 2, CLB-02: a let go 15 m up is the game's own fall from that point. Two riflemen of the
// player's class, made on the player's machine and local to it, so the player lives on: one gets on from the
// top, climbs down to 15 m, holds and lets go; it is read and removed, and the other is put at rest at the
// same point. The game's fall deals damage, and the most damage the engine deals each is within 0.1 (or 10 %)
// of the other's. Whether they die is the game's (CLB-02) and is logged. The player waits on the top, away from the line: a rifleman
// that lands on the player takes no fall damage.
[_climber, "put-aside", [_climber, _onTop vectorAdd [4, 0, 0], 180], { _this call T_fnc_put }] call _on;
private _r15 = [_climber, "fifteen", [_climber, _a, _ground, _onTop], {
    params ["_u", "_a", "_ground", "_onTop"];
    private _grp = createGroup [side group _u, true];
    private _fifteen = [];
    {
        private _s = _grp createUnit [typeOf _u, [1010, 1000, 0], [], 0, "CAN_COLLIDE"];
        { _s disableAI _x } forEach ["MOVE", "PATH", "TARGET", "AUTOTARGET", "FSM"];
        _s setVariable ["t_dmg", 0];
        _s addEventHandler ["HandleDamage", { params ["_s", "", "_d"]; _s setVariable ["t_dmg", (_s getVariable ["t_dmg", 0]) max _d]; nil }];
        _fifteen pushBack _s;
    } forEach [1, 2];
    _fifteen params ["_s1", "_s2"];
    [_s1, _onTop, 180] call T_fnc_put;
    [_s1, _a] call agh_fnc_getOn;
    private _onS1 = [_s1, "AT_TOP", 10] call T_fnc_waitState;
    [_s1, "down", (((getPosASL _s1) select 2) - _ground) - 15, 10] call T_fnc_climb;
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.05; (_s1 getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" || { diag_tickTime - _t > 2 } };
    private _p15 = getPosASL _s1;
    _s1 setVariable ["t_dmg", 0];
    [_s1] call agh_fnc_letGo;
    private _land1 = [_s1, 15] call T_fnc_waitLanded;
    private _end1 = [(_s1 getVariable ["t_dmg", -1]) call T_fnc_r, alive _s1, lifeState _s1, _land1 call T_fnc_r];
    deleteVehicle _s1;
    _s2 setVariable ["t_dmg", 0];
    _s2 setDir 0;
    _s2 setPosASL _p15;
    _s2 setVelocity [0, 0, 0];
    private _land2 = [_s2, 15] call T_fnc_waitLanded;
    private _end2 = [(_s2 getVariable ["t_dmg", -2]) call T_fnc_r, alive _s2, lifeState _s2, _land2 call T_fnc_r];
    deleteVehicle _s2;
    [_onS1, ((_p15 select 2) - _ground) call T_fnc_r, _end1, _end2, !isNil "ace_medical_treatment_fnc_fullHealLocal"]
}, 90] call _on;
_r15 params [["_onS1", false], ["_h15", 0], ["_end1", [-1, true]], ["_end2", [-2, true]], ["_ace", false]];
private _dLetGo = _end1 select 0;
private _dGame = _end2 select 0;
["let-go-15m-as-the-game-fall", _onS1 && { abs (_h15 - 15) < 0.1 } && { _dGame > 0 } && { abs (_dLetGo - _dGame) <= 0.1 max (0.1 * _dGame) },
    ["height", _h15, "letGo", _end1, "gameFall", _end2, "ace", _ace]] call T_fnc_check;

[T_allOk] call _done;
