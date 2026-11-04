// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The M00 placed-rope test, driven by the server. See README.md.
private _run = call compile preprocessFileLineNumbers "agh_run.sqf";
private _mp = isMultiplayer;
private _hcs = _run get "hcs";
private _late = (_run get "lateClients") > 0;
private _done = { params ["_ok"]; diag_log text format ["AGH_T|verdict|%1", ["FAIL", "PASS"] select _ok]; [_ok] call compile preprocessFileLineNumbers "agh_done.sqf" };

// [unit, label, args, code, ceiling] call _on: runs the code on the unit's machine and returns its report.
private _on = {
    params ["_u", "_label", "_args", "_code", ["_ceiling", 30]];
    private _res = [_u, [name _u], _label, _args, _code, _ceiling] call T_fnc_ask;
    _res getOrDefault [name _u, "noReport"]
};
// [unit, posASL, dir] call _put: puts the unit there on its machine and waits, with a ceiling, until the
// server has it there too, so a request after it is judged where the unit stands.
private _put = {
    params ["_u", "_pos", "_dir"];
    [_u, "put", [_u, _pos, _dir], { _this call T_fnc_put }] call _on;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; ((getPosASL _u) distance2D _pos < 0.3 && { abs ((((getDir _u) - _dir) + 540) mod 360 - 180) < 3 }) || { diag_tickTime - _t > 10 } };
    (getPosASL _u) distance2D _pos < 0.3
};
// [label, anchor, names] call _agree: every machine with a player reads the rope as the server does, from
// one join entry.
private _agree = {
    params ["_label", "_anchor", "_names"];
    private _expected = [_anchor] call T_fnc_snap;
    private _res = [_names call _unitsOf, _names, _label, [_expected, _anchor], { _this call T_fnc_agree }] call T_fnc_ask;
    {
        private _r = _res getOrDefault [_x, [false, [], 0, false]];
        [format ["%1-%2", _label, _x], (_r select 0) && { (_r select 2) == 1 } && { _r select 3 },
            ["agrees", _r select 0, "entries", _r select 2, "listed", _r select 3, "snap", _r select 1, "server", _expected]] call T_fnc_check;
    } forEach _names;
};
// [anchor, ceiling] call _freed: waits for the server to have the rope free.
private _freed = {
    params ["_anchor", ["_ceiling", 5]];
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; isNull (_anchor getVariable ["agh_holder", objNull]) || { diag_tickTime - _t > _ceiling } };
    isNull (_anchor getVariable ["agh_holder", objNull])
};

// [label, anchor, names, wait] call _drawn: every machine with a player draws the rope within 1 m of the
// rope the server's state poses (agh_fnc_ropePose, through the holder's hands as the server sees them),
// hangs it the same way (a coil at the bottom or none, its centre within 1 m), has no point at the map
// origin, puts an object from each point to the next, and runs it within a segment of the hands it sees
// (MP-01, C4). Returns the server's points.
private _drawn = {
    params ["_label", "_anchor", "_names", ["_wait", 10]];
    private _ref = [_anchor, [_anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose;
    private _bz = (_anchor getVariable ["agh_bottomASL", [0, 0, 0]]) select 2;
    ([_ref, _bz] call T_fnc_coil) params ["_rn", "_rc"];
    private _res = [_names call _unitsOf, _names, _label, [_anchor, _wait], { _this call T_fnc_drawn }] call T_fnc_ask;
    {
        (_res getOrDefault [_x, [[], 0, 1e9, 1e9, 1e9]]) params ["_pts", "_nObj", "_off", "_org", "_hd"];
        private _apart = [_pts, _ref] call T_fnc_apart;
        ([_pts, _bz] call T_fnc_coil) params ["_n", "_c"];
        private _coilOk = ((_n == 0) isEqualTo (_rn == 0)) && { _n == 0 || { (_c distance _rc) <= 1 } };
        [format ["%1-%2", _label, _x], _apart <= 1 && { _coilOk } && { _org == 0 } && { _nObj == count _pts - 1 } && { _off < 0.05 } && { _hd < 0.35 },
            ["apart", _apart call T_fnc_r, "coil", [_n, _rn], "points", count _pts, "objects", _nObj, "objectOff", _off, "atOrigin", _org, "handsOff", _hd]] call T_fnc_check;
    } forEach _names;
    _ref
};

// --- players ------------------------------------------------------------------------------------
private _t = diag_tickTime;
private _manual = _run get "manual";
waitUntil { sleep 0.5; (!isNil "p1" && { isPlayer p1 } && { !_mp || { _manual } || { !isNil "p2" && { isPlayer p2 } } }) || { diag_tickTime - _t > 180 } };
private _unitsOf = { private _names = _this; allPlayers select { name _x in _names } };
private _placer = p1;
private _climber = [p1, missionNamespace getVariable ["p2", objNull]] select _mp;
private _players = [["p1"], ["p1", "p2"]] select _mp;
private _hcNames = [];
for "_i" from 1 to _hcs do { _hcNames pushBack format ["hc%1", _i] };
if (!_manual && { !(["players-in", isPlayer _placer && { isPlayer _climber }, _players] call T_fnc_check) }) exitWith { [false] call _done };

if (!_manual) then {
    private _ready = [_players call _unitsOf, _players, "ready", [], {
        waitUntil { sleep 0.1; !isNull player && { alive player } && { !isNil "agh_rope_list" } };
        true
    }, 60] call T_fnc_ask;
    ["players-ready", count _ready == count _players, _ready] call T_fnc_check;
};

// --- the scene: seven containers stacked 40 m north of the players, simulation off ---------------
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
["scene", _topZ - _ground > 17, ["topAboveGround", (_topZ - _ground) call T_fnc_r, "containerHeight", _h call T_fnc_r]] call T_fnc_check;
// The south lip of the top is at y = 1040 - 1.24. A player 0.6 m in from it, facing south, places a hook.
private _edgeY = 1040 - 1.24 + 0.6;
private _onTopA = [998, _edgeY, _topZ];
private _onTopB = [1002.5, _edgeY, _topZ];
private _belowA = [998, 1037.3, _ground];
private _open = [1010, 1010, getTerrainHeightASL [1010, 1010]];

// In manual mode the test drives nothing: each player in now gets a backpack with both placed hooks, for the
// user's in-game check (README.md).
if (_manual) exitWith {
    {
        [_x, "manual-kit", [_x], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; _u addItem "agh_placed_long"; _u addItem "agh_placed_short"; items _u }] call _on;
    } forEach (allPlayers select { isPlayer _x && { !(_x isKindOf "HeadlessClient_F") } });
    diag_log "AGH_T|manual: the scene is up and each player has both placed hooks";
};

// --- the player's side: actions, keys and the climb state ---------------------------------------
private _side = [_players call _unitsOf, _players, "player-side", [], {
    private _titles = (actionIDs player) apply { (player actionParams _x) select 0 };
    private _key = { !isNil { ["Grappling hooks", _this] call CBA_fnc_getKeybind } };
    [_titles, "agh_climbUp" call _key, "agh_climbDown" call _key, "agh_letGo" call _key, player getVariable ["agh_climbState", "nil"]]
}] call T_fnc_ask;
private _want = [localize "STR_agh_rope_actionPlaceShort", localize "STR_agh_rope_actionPlaceLong", localize "STR_agh_rope_actionGetOn", localize "STR_agh_rope_actionRetrieve", localize "STR_agh_climb_actionLetGo"];
{
    (_side getOrDefault [_x, [[], false, false, false, ""]]) params ["_titles", "_up", "_down", "_letGo", "_state"];
    [format ["actions-%1", _x], (_want findIf { !(_x in _titles) }) == -1, _titles] call T_fnc_check;
    [format ["keybinds-%1", _x], _up && _down && _letGo, [_up, _down, _letGo]] call T_fnc_check;
    [format ["climbstate-off-%1", _x], _state isEqualTo "OFF", _state] call T_fnc_check;
} forEach _players;

// --- PR-05: placing, refused on open ground, then at edge A --------------------------------------
[_placer, "give", [_placer], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; _u addItem "agh_placed_long"; _u addItem "agh_placed_short"; items _u }] call _on;
_t = diag_tickTime;
waitUntil { sleep 0.1; ("agh_placed_long" in items _placer && { "agh_placed_short" in items _placer }) || { diag_tickTime - _t > 10 } };
["placer-has-hooks", "agh_placed_long" in items _placer && { "agh_placed_short" in items _placer }, items _placer] call T_fnc_check;

[_placer, _open, 0] call _put;
private _noEdge = [_placer, "place-open", [_placer], {
    params ["_u"];
    T_ev set ["refused", []];
    [_u, "agh_placed_long"] call agh_fnc_placeHook;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; (T_ev get "refused") isNotEqualTo [] || { diag_tickTime - _t > 10 } };
    [T_ev get "refused", "agh_placed_long" in items _u]
}] call _on;
["place-refused-noEdge", _noEdge isEqualTo [[[name _placer, "noEdge"]], true] && { agh_ropeCount == 0 }, [_noEdge, agh_ropeCount]] call T_fnc_check;

["put-placer-on-top-a", [_placer, _onTopA, 180] call _put, getPosASL _placer] call T_fnc_check;
[_placer, "place-a", [_placer], { params ["_u"]; [_u, "agh_placed_long"] call agh_fnc_placeHook; true }] call _on;
_t = diag_tickTime;
waitUntil { sleep 0.1; count (allMissionObjects "agh_anchor") == 1 || { diag_tickTime - _t > 10 } };
private _a = (allMissionObjects "agh_anchor") param [0, objNull];
if !(["place-a-rope-up", !isNull _a && { agh_ropeCount == 1 }, agh_ropeCount] call T_fnc_check) exitWith { [false] call _done };
_t = diag_tickTime;
waitUntil { sleep 0.1; !("agh_placed_long" in items _placer) || { diag_tickTime - _t > 10 } };
["place-a-item-taken", !("agh_placed_long" in items _placer), items _placer] call T_fnc_check;
private _snapA = [_a] call T_fnc_snap;
["place-a-state", (_snapA select 2) == agh_ropeLengthLong && { (_snapA select 4) == "agh_placed_long" } && { (_snapA select 5) == "placed" }
    && { abs ((_snapA select 6) - 180) < 1 } && { (_snapA select 7) == "" } && { abs (((_snapA select 3) select 2) - _ground) < 0.3 }
    && { abs (((getPosASL _a) select 2) - _topZ) < 0.1 },
    ["snap", _snapA, "ground", _ground call T_fnc_r, "top", _topZ call T_fnc_r]] call T_fnc_check;
["agree-a-placed", _a, _players] call _agree;
private _refA = ["drawn-a-placed", _a, _players] call _drawn;
([_refA, (_snapA select 3) select 2] call T_fnc_coil) params ["_coilA"];
["drawn-a-shape", abs ((count _refA - 1) * 0.3 - agh_ropeLengthLong) <= 0.3 && { _coilA > 10 } && { ((_refA select 0) distance (([_a] call agh_fnc_ropeLine) select 0)) < 0.01 },
    ["points", count _refA, "onTheGround", _coilA, "first", _refA select 0]] call T_fnc_check;

// ROPE-05: every machine with a player draws each object of the rope as far as its object view distance,
// where the wall the rope hangs on is drawn: the engine takes every drawn object as a feature. A bare
// segment of the rope model, 0.3 m across, the engine drops from about 20 m (G7).
private _far = [_players call _unitsOf, _players, "drawn-far", [], { call T_fnc_drawnFar }] call T_fnc_ask;
{
    (_far getOrDefault [_x, [0, -1, -1, 0, 0]]) params ["_nObj", "_near", "_other", "_ovd", "_r"];
    [format ["drawn-far-%1", _x], _nObj > 0 && { _near == 0 } && { _other == 0 } && { _ovd > 0 },
        ["objects", _nObj, "refusedAsFeature", _near, "notRopeModel", _other, "drawnToM", _ovd, "segmentRadiusM", _r]] call T_fnc_check;
} forEach _players;
// As many objects as 20 long ropes are drawn with, the default rope limit (PERF-01, PERF-07): the engine
// takes every one as a feature.
if (!_mp) then {
    private _cap = [_placer, "drawn-far-capacity", [20 * ceil (agh_ropeLengthLong / 0.3)], {
        params ["_n"];
        private _before = agh_rope_nearOnly;
        private _objs = [];
        for "_i" from 1 to _n do { _objs pushBack ([[0, 0, 1000]] call agh_fnc_ropeObject) };
        private _refused = agh_rope_nearOnly - _before;
        { deleteVehicle _x } forEach _objs;
        agh_rope_nearOnly = _before;
        [_n, _refused]
    }] call _on;
    ["drawn-far-capacity", (_cap param [0, 0]) > 0 && { (_cap param [1, -1]) == 0 },
        ["objects", _cap param [0, 0], "refusedAsFeature", _cap param [1, -1]]] call T_fnc_check;
};

// A headless client runs no player code: it lists no rope, records no event, and its calls send nothing.
private _hcCheck = {
    params ["_label"];
    if (_hcNames isEqualTo []) exitWith {};
    private _res = [entities "HeadlessClient_F", _hcNames, _label, [_a, _climber], {
        params ["_a", "_u"];
        if (hasInterface || { isServer }) exitWith { "not a headless client" };
        [_u, _a] call agh_fnc_getOn;
        [_u, _a] call agh_fnc_retrieve;
        [_u, "agh_placed_long"] call agh_fnc_placeHook;
        [hasInterface, count agh_rope_list, count T_ev, isNil "agh_climb_hold", count agh_rope_drawn]
    }] call T_fnc_ask;
    {
        private _r = _res getOrDefault [_x, []];
        [format ["%1-%2", _label, _x], _r isEqualTo [false, 0, 0, true, 0], _r] call T_fnc_check;
    } forEach _hcNames;
};
["headless-no-player-code"] call _hcCheck;
["headless-sent-nothing", isNull (_a getVariable ["agh_holder", objNull]) && { agh_ropeCount == 1 }, [_a] call T_fnc_snap] call T_fnc_check;

// --- AUTH-02, AUTH-03: forged and malformed requests change nothing (US-034 2 and 3) --------------
if (_mp) then {
    [_placer, "forged", [_a, _climber], {
        params ["_a", "_other"];
        [_other, _a] remoteExecCall ["agh_fnc_srvGetOn", 2];
        ["x"] remoteExecCall ["agh_fnc_srvGetOn", 2];
        [player] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, _a, 1] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, 5] remoteExecCall ["agh_fnc_srvPlace", 2];
        [_other, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2];
        true
    }] call _on;
    // A dropped request shows nothing, so the check watches the rope for 5 s.
    _t = diag_tickTime;
    waitUntil { sleep 0.1; !isNull (_a getVariable ["agh_holder", objNull]) || { isNull _a } || { diag_tickTime - _t > 5 } };
    ["forged-requests-dropped", !isNull _a && { isNull (_a getVariable ["agh_holder", objNull]) } && { agh_ropeCount == 1 }, [_a] call T_fnc_snap] call T_fnc_check;
};

// --- PR-06: getting on, refused out of reach, then from below ------------------------------------
[_climber, _belowA vectorAdd [0, -12, 0], 0] call _put;
private _far = [_climber, "get-on-far", [_climber, _a], {
    params ["_u", "_a"];
    T_ev set ["refused", []];
    [_u, _a] call agh_fnc_getOn;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; (T_ev get "refused") isNotEqualTo [] || { diag_tickTime - _t > 10 } };
    T_ev get "refused"
}] call _on;
["get-on-refused-outOfReach", _far isEqualTo [[name _climber, "outOfReach"]], _far] call T_fnc_check;

[_climber, "pack", [_climber], { params ["_u"]; if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" }; true }] call _on;
["put-climber-below-a", [_climber, _belowA, 0] call _put, getPosASL _climber] call T_fnc_check;
private _onA = [_climber, "get-on-a", [_climber, _a], {
    params ["_u", "_a"];
    [_u, _a] call agh_fnc_getOn;
    [[_u, "HOLDING", 10] call T_fnc_waitState, (getPosASL _u) call T_fnc_rv]
}] call _on;
["get-on-a-holding", _onA param [0, false], _onA] call T_fnc_check;
_t = diag_tickTime;
waitUntil { sleep 0.1; (_a getVariable ["agh_holder", objNull]) isEqualTo _climber || { diag_tickTime - _t > 5 } };
["get-on-a-holder", (_a getVariable ["agh_holder", objNull]) isEqualTo _climber && { (_climber getVariable ["agh_onRope", objNull]) isEqualTo _a }, [_a] call T_fnc_snap] call T_fnc_check;
["agree-a-held", _a, _players] call _agree;
["drawn-a-held", _a, _players] call _drawn;
private _evHolder = [_players call _unitsOf, _players, "ev-holder-a", [_a, name _climber], {
    params ["_a", "_n"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; [netId _a, _n] in (T_ev getOrDefault ["holder", []]) || { diag_tickTime - _t > 10 } };
    [netId _a, _n] in (T_ev getOrDefault ["holder", []])
}] call T_fnc_ask;
{ [format ["event-holderChanged-on-%1", _x], _evHolder getOrDefault [_x, false], _evHolder getOrDefault [_x, "none"]] call T_fnc_check } forEach _players;

// The rope is taken: another player can neither get on nor retrieve it (ROPE-04, RET-02, US-034 1 and 2).
if (_mp) then {
    private _taken = [_placer, "taken", [_placer, _a], {
        params ["_u", "_a"];
        T_ev set ["refused", []];
        [_u, _a] call agh_fnc_getOn;
        [_u, _a] call agh_fnc_retrieve;
        private _t = diag_tickTime;
        waitUntil { sleep 0.1; count (T_ev get "refused") >= 2 || { diag_tickTime - _t > 10 } };
        T_ev get "refused"
    }] call _on;
    ["taken-refused", _taken isEqualTo [[name _placer, "taken"], [name _placer, "taken"]], _taken] call T_fnc_check;
    ["taken-rope-stays", !isNull _a && { (_a getVariable ["agh_holder", objNull]) isEqualTo _climber } && { agh_ropeCount == 1 }, [_a] call T_fnc_snap] call T_fnc_check;
};

// A late joiner sees the rope and its holder, from one entry (PR-12).
if (_mp && _late) then {
    diag_log "AGH_TEST|START|p3";
    _t = diag_tickTime;
    waitUntil { sleep 0.5; ((allPlayers findIf { name _x == "p3" }) >= 0) || { diag_tickTime - _t > 180 } };
    private _in = [["p3"] call _unitsOf, ["p3"], "ready-p3", [], { waitUntil { sleep 0.1; !isNull player && { !isNil "agh_rope_list" } }; didJIP }, 120] call T_fnc_ask;
    ["late-joiner-in", (_in getOrDefault ["p3", false]) isEqualTo true, _in] call T_fnc_check;
    _players pushBack "p3";
    ["agree-a-late", _a, ["p3"]] call _agree;
    ["drawn-a-late", _a, ["p3"]] call _drawn;
};

// --- PR-07: climbing up and down, then letting go 2 m up (US-009) --------------------------------
// While the climber climbs up, every machine draws the rope through the hands it sees (PR-07 step 5).
private _during = [_drawn, _a, +_players, _unitsOf] spawn {
    params ["_drawn", "_a", "_names", "_unitsOf"];
    sleep 3;
    ["drawn-a-climbing-1", _a, _names, 2] call _drawn;
    sleep 2;
    ["drawn-a-climbing-2", _a, _names, 2] call _drawn;
};
private _climb = [_climber, "climb-a", [_climber], {
    params ["_u"];
    private _bottom = (getPosASL _u) select 2;
    private _up = [_u, "up", 3, 20] call T_fnc_climb;
    private _held = [_u, "HOLDING", 2] call T_fnc_waitState;
    private _down = [_u, "down", 1, 10] call T_fnc_climb;
    private _held2 = [_u, "HOLDING", 2] call T_fnc_waitState;
    private _height = ((getPosASL _u) select 2) - _bottom;
    [_u] call agh_fnc_letGo;
    private _off = (_u getVariable ["agh_climbState", ""]) isEqualTo "OFF";
    private _fell = [_u, 15] call T_fnc_waitLanded;
    [_up, _held, _down, _held2, _height call T_fnc_r, _off, _fell call T_fnc_r, alive _u, (damage _u) call T_fnc_r, (_u getHitPointDamage "HitLegs") call T_fnc_r]
}, 60] call _on;
_t = diag_tickTime;
waitUntil { sleep 0.1; scriptDone _during || { diag_tickTime - _t > 30 } };
_climb params [["_up", []], ["_held", false], ["_down", []], ["_held2", false], ["_height", 0], ["_off", false], ["_fell", 0], ["_alive", false], ["_dmg", 1], ["_legs", 1]];
private _upSecs = 3 / agh_speedUp;
private _downSecs = 1 / agh_speedDown;
["climb-up", (_up param [0, ""]) == "CLIMBING_UP" && { abs ((_up param [1, 0]) - _upSecs) < 1 } && { _held }, ["readings", _up, "expectedSecs", _upSecs call T_fnc_r]] call T_fnc_check;
["climb-down", (_down param [0, ""]) == "CLIMBING_DOWN" && { abs ((_down param [1, 0]) - _downSecs) < 0.5 } && { _held2 }, ["readings", _down, "expectedSecs", _downSecs call T_fnc_r]] call T_fnc_check;
["let-go-at-once", _off, ["height", _height]] call T_fnc_check;
["let-go-2m-no-damage", abs (_height - 2) < 0.1 && { _alive } && { _dmg == 0 } && { _legs == 0 }, ["height", _height, "landedIn", _fell, "damage", _dmg, "legs", _legs]] call T_fnc_check;
["let-go-frees-rope", ([_a] call _freed) && { isNull (_climber getVariable ["agh_onRope", objNull]) }, [_a] call T_fnc_snap] call T_fnc_check;
["agree-a-freed", _a, _players] call _agree;
["drawn-a-freed", _a, _players] call _drawn;
private _evFree = [_players call _unitsOf, _players, "ev-freed-a", [_a], {
    params ["_a"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; [netId _a, ""] in (T_ev getOrDefault ["holder", []]) || { diag_tickTime - _t > 10 } };
    [netId _a, ""] in (T_ev getOrDefault ["holder", []])
}] call T_fnc_ask;
{ [format ["event-holderChanged-freed-on-%1", _x], _evFree getOrDefault [_x, false], _evFree getOrDefault [_x, "none"]] call T_fnc_check } forEach _players;

// Getting on at the bottom and climbing down ends the climb on the ground (PR-07 step 4).
private _gnd = [_climber, "ground-a", [_climber, _a], {
    params ["_u", "_a"];
    [_u, _a] call agh_fnc_getOn;
    private _on = [_u, "HOLDING", 10] call T_fnc_waitState;
    [_u, "down"] call agh_fnc_setClimbInput;
    private _offState = [_u, "OFF", 5] call T_fnc_waitState;
    [_on, _offState, alive _u]
}] call _on;
["climb-down-to-ground", _gnd isEqualTo [true, true, true] && { [_a] call _freed }, [_gnd, [_a] call T_fnc_snap]] call T_fnc_check;

// --- PR-10: retrieving from the bottom (US-010 1 to 3) --------------------------------------------
private _aId = netId _a;
private _ret = [_climber, "retrieve-a", [_climber, _a], {
    params ["_u", "_a"];
    [_u, _a] call agh_fnc_retrieve;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; "agh_placed_long" in items _u || { diag_tickTime - _t > 10 } };
    "agh_placed_long" in items _u
}] call _on;
["retrieve-a-item", _ret isEqualTo true, _ret] call T_fnc_check;
private _downA = [_players call _unitsOf, _players, "down-a", [_a, _aId], {
    params ["_a", "_id"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; (isNull _a && { [_id, "retrieved"] in (T_ev getOrDefault ["down", []]) } && { agh_ropeCount == 0 }) || { diag_tickTime - _t > 15 } };
    [isNull _a, [_id, "retrieved"] in (T_ev getOrDefault ["down", []]), agh_ropeCount, count (agh_rope_list select { !isNull _x })]
}] call T_fnc_ask;
{ [format ["retrieve-a-down-on-%1", _x], (_downA getOrDefault [_x, []]) isEqualTo [true, true, 0, 0], _downA getOrDefault [_x, []]] call T_fnc_check } forEach _players;
_t = diag_tickTime;
waitUntil { sleep 0.1; isNull _a || { diag_tickTime - _t > 10 } };
["retrieve-a-count", agh_ropeCount == 0 && { isNull _a }, agh_ropeCount] call T_fnc_check;
private _gone = [_players call _unitsOf, _players, "drawn-a-gone", [_aId], {
    params ["_id"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; !(_id in agh_rope_drawn) || { diag_tickTime - _t > 10 } };
    [_id in agh_rope_drawn, count agh_rope_drawn, agh_rope_drawEh]
}] call T_fnc_ask;
{ [format ["drawn-a-gone-%1", _x], (_gone getOrDefault [_x, []]) isEqualTo [false, 0, -1], _gone getOrDefault [_x, []]] call T_fnc_check } forEach _players;

// --- a short rope at edge B that ends above the ground; on from the top; letting go 16 m up (US-064) --
["put-placer-on-top-b", [_placer, _onTopB, 180] call _put, getPosASL _placer] call T_fnc_check;
[_placer, "place-b", [_placer], { params ["_u"]; [_u, "agh_placed_short"] call agh_fnc_placeHook; true }] call _on;
_t = diag_tickTime;
waitUntil { sleep 0.1; count (allMissionObjects "agh_anchor") == 1 || { diag_tickTime - _t > 10 } };
private _b = (allMissionObjects "agh_anchor") param [0, objNull];
if !(["place-b-rope-up", !isNull _b && { agh_ropeCount == 1 }, agh_ropeCount] call T_fnc_check) exitWith { [false] call _done };
private _snapB = [_b] call T_fnc_snap;
private _bTopZ = ((getPosASL _b) select 2);
["place-b-state", (_snapB select 2) == agh_ropeLengthShort && { (_snapB select 4) == "agh_placed_short" }
    && { abs (((_snapB select 3) select 2) - (_bTopZ - agh_ropeLengthShort)) < 0.05 },
    ["snap", _snapB, "expectedBottomZ", (_bTopZ - agh_ropeLengthShort) call T_fnc_r]] call T_fnc_check;
["agree-b-placed", _b, _players] call _agree;
private _refB = ["drawn-b-placed", _b, _players] call _drawn;
["drawn-b-shape", (([_refB, (_snapB select 3) select 2] call T_fnc_coil) select 0) <= 1 && { abs (((_refB select -1) select 2) - (_bTopZ - agh_ropeLengthShort)) <= 0.3 },
    ["points", count _refB, "last", _refB select -1, "expectedBottomZ", (_bTopZ - agh_ropeLengthShort) call T_fnc_r]] call T_fnc_check;

private _topB = [_placer, "top-b", [_placer, _b], {
    params ["_u", "_b"];
    // This let go is chosen in the scroll menu (CTL-02), which offers it only while the unit is on a rope.
    private _title = localize "STR_agh_climb_actionLetGo";
    private _offBefore = ([_u, _title] call T_fnc_actionOffered) select 1;
    [_u, _b] call agh_fnc_getOn;
    private _top = [_u, "AT_TOP", 10] call T_fnc_waitState;
    private _offHeld = ([_u, _title] call T_fnc_actionOffered) select 1;
    private _h = (getPosATL _u) select 2;
    [_u] call T_fnc_recordDamage;
    private _used = [_u, _title] call T_fnc_useAction;
    private _after = ((_u getVariable ["agh_climbState", ""]) isEqualTo "OFF") && { !(([_u, _title] call T_fnc_actionOffered) select 1) };
    private _fell = [_u, 15] call T_fnc_waitLanded;
    private _dmg = [_u] call T_fnc_stopDamage;
    [_top, _h call T_fnc_r, _fell call T_fnc_r, _dmg, [_offBefore, _offHeld, _used, _after]]
}, 45] call _on;
_topB params [["_atTop", false], ["_hTop", 0], ["_fellTop", 0], ["_dmgTop", 0], ["_menu", []]];
["get-on-b-from-top", _atTop isEqualTo true, _topB] call T_fnc_check;
["let-go-scroll-menu", _menu isEqualTo [false, true, true, true],
    ["offeredOffRope", _menu param [0, true], "offeredOnRope", _menu param [1, false], "chosen", _menu param [2, false], "offAndNotOfferedAfter", _menu param [3, false]]] call T_fnc_check;
["let-go-16m-fall-damage", _hTop >= 15 && { _dmgTop > 0 }, ["height", _hTop, "landedIn", _fellTop, "mostDamage", _dmgTop]] call T_fnc_check;
["let-go-b-frees-rope", [_b] call _freed, [_b] call T_fnc_snap] call T_fnc_check;

// --- US-031 1 and 2: the player who put the rope up crashes; it stays, and anyone can use it -------
private _taker = _placer;
if (_mp) then {
    private _placerName = name _placer;
    diag_log format ["AGH_TEST|KILL|%1", _placerName];
    _t = diag_tickTime;
    waitUntil { sleep 0.2; isNull _placer || { !isPlayer _placer } || { diag_tickTime - _t > 60 } };
    ["placer-gone", isNull _placer || { !isPlayer _placer }, (diag_tickTime - _t) call T_fnc_r] call T_fnc_check;
    _players = _players - [_placerName];
    _t = diag_tickTime;
    waitUntil { sleep 0.1; isNull _b || { agh_ropeCount != 1 } || { diag_tickTime - _t > 5 } };
    ["rope-stays-after-placer-left", !isNull _b && { agh_ropeCount == 1 } && { isNull (_b getVariable ["agh_holder", objNull]) }, [_b] call T_fnc_snap] call T_fnc_check;
    ["agree-b-after-leave", _b, _players] call _agree;
    ["drawn-b-after-leave", _b, _players] call _drawn;
    _taker = _climber;
};
["put-taker-on-top-b", [_taker, _onTopB, 180] call _put, getPosASL _taker] call T_fnc_check;
private _useB = [_taker, "use-b", [_taker, _b], {
    params ["_u", "_b"];
    [_u, _b] call agh_fnc_getOn;
    private _top = [_u, "AT_TOP", 10] call T_fnc_waitState;
    [_u] call T_fnc_recordDamage;
    [_u] call agh_fnc_letGo;
    private _off = (_u getVariable ["agh_climbState", ""]) isEqualTo "OFF";
    [_u, 15] call T_fnc_waitLanded;
    [_u] call T_fnc_stopDamage;
    [_top, _off]
}, 45] call _on;
["anyone-gets-on-b", _useB isEqualTo [true, true], _useB] call T_fnc_check;
["b-freed-again", [_b] call _freed, [_b] call T_fnc_snap] call T_fnc_check;
["put-taker-on-top-b-again", [_taker, _onTopB, 180] call _put, getPosASL _taker] call T_fnc_check;
private _retB = [_taker, "retrieve-b", [_taker, _b], {
    params ["_u", "_b"];
    [_u, _b] call agh_fnc_retrieve;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; "agh_placed_short" in items _u || { diag_tickTime - _t > 10 } };
    "agh_placed_short" in items _u
}] call _on;
["anyone-retrieves-b", _retB isEqualTo true, _retB] call T_fnc_check;
_t = diag_tickTime;
waitUntil { sleep 0.1; isNull _b || { diag_tickTime - _t > 10 } };
["retrieve-b-count", isNull _b && { agh_ropeCount == 0 }, agh_ropeCount] call T_fnc_check;
["headless-no-player-code-end"] call _hcCheck;

[T_allOk] call _done;
