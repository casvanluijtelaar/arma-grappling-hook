// Included by a mission's acc_climber.sqf after it sets _ropeIds, the checks that need a rope: the tower, the lip, the hook,
// and the helpers on the rope. Exits the mission at once when the filter names none of _ropeIds.
// ---------------------------------------------------------------- set up: the tower, the lip, the hook
if !(_ropeIds call acc_fnc_want) exitWith { [true] call _finish };

[{ !isNil "acc_tower" }, 60] call acc_fnc_poll;
private _c = getPosASL acc_tower;
private _gz = getTerrainHeightASL _c;
// Walk east from the middle of the top to where the top ends.
private _top = 0; private _lipX = 0;
for "_d" from 0 to 15 step 0.05 do {
    private _p = _c vectorAdd [_d, 0, 0];
    private _h = lineIntersectsSurfaces [_p vectorAdd [0, 0, 80], _p vectorAdd [0, 0, -5], objNull, objNull, true, 1, "GEOM", "NONE"];
    private _z = if (_h isEqualTo []) then { _gz } else { ((_h select 0) select 0) select 2 };
    if (_d == 0) then { _top = _z };
    if (abs (_z - _top) < 0.3) then { _lipX = _d } else { if (_z < _top - 3) exitWith {} };
};
private _topPos = _c vectorAdd [_lipX - 0.3, 0, _top - (_c select 2) + 0.02];

_u call acc_fnc_heal;
_u addBackpack "B_Carryall_khk";
clearAllItemsFromBackpack _u;
_u addItemToBackpack "agh_placed_long";

// The other players are in before anything happens on the rope, so they see every change.
if (isMultiplayer) then {
    [{ !isNil "acc_ready_p2" }, 240] call acc_fnc_poll;
};

// Puts the unit on the top at the lip, facing out, and polls until it stands there here and on the server; up to five tries.
private _standTop = {
    private _onTop = false;
    for "_try" from 1 to 5 do {
        _u setPosASL _topPos;
        _u setDir 90;
        _u setVelocity [0, 0, 0];
        // At rest on the top for 15 frames, so no request is sent in the frames right after a move.
        _u call acc_fnc_settle;
        _onTop = abs (((getPosASL _u) select 2) - (_topPos select 2)) < 0.3 && { isTouchingGround _u };
        if (_onTop) exitWith {};
    };
    _onTop && { _u call acc_fnc_serverHasMe }
};
private _stood = call _standTop;
[_u, "agh_placed_long"] call agh_fnc_placeHook;
private _placed = [{ acc_ropeUps isNotEqualTo [] && { !isNil { (acc_ropeUps select 0) getVariable "agh_length" } } }, 15] call acc_fnc_poll;
if (!_placed) exitWith {
    { [_x, false, format ["no rope: placing agh_placed_long at the tower's lip raised no agh_ropeUp; stoodOnTop=%5 lipAGL=%1 refusals=%2 ropeCount=%3 items=%4", _top - _gz, acc_refusals, missionNamespace getVariable ["agh_ropeCount", "unset"], items _u, _stood]] call acc_fnc_log } forEach _ropeIds;
    [false] call _finish;
};
private _a = acc_ropeUps select 0;
diag_log text format ["AGH_INFO|speeds|down=%1|up=%2", missionNamespace getVariable ["agh_speedDown", "unset"], missionNamespace getVariable ["agh_speedUp", "unset"]];
acc_anchor = _a; publicVariable "acc_anchor";

// The late client is in too.
if (isMultiplayer) then {
    [{ !isNil "acc_ready_p3" }, 300] call acc_fnc_poll;
};

// ---------------------------------------------------------------- helpers on the rope
// acc_getOnInfo says why a get on did not reach AT_TOP.
private _getOnTop = {
    _u setDamage 0;
    private _stoodHere = call _standTop;
    acc_refusals = [];
    [_u, _a] call agh_fnc_getOn;
    private _r = [{ (_u getVariable ["agh_climbState", "OFF"]) == "AT_TOP" }, 8] call acc_fnc_poll;
    acc_getOnInfo = format ["stoodOnTop=%1 state=%2 refusals=%3 lifeState=%4 distanceToAnchor=%5 player=%6", _stoodHere, _u getVariable ["agh_climbState", "OFF"], acc_refusals, lifeState _u, (_u distance _a) toFixed 2, player isEqualTo _u];
    _r
};
// [height] call _descend: climbs down until the feet are at that height above the ground (no lower), then holds.
private _descend = {
    params ["_h"];
    acc_refusals = [];
    [_u, "down"] call agh_fnc_setClimbInput;
    private _down = [{ (_u getVariable ["agh_climbState", "OFF"]) == "CLIMBING_DOWN" }, 3] call acc_fnc_poll;
    // Stops one frame of travel early, so a fast climb (agh_speedDown, set by a mission's cba_settings.sqf) does not pass the height.
    [{ (_u call acc_fnc_hAbove) <= _h + 0.01 + (missionNamespace getVariable ["agh_speedDown", 0.5]) * (diag_deltaTime min 0.05) || { (_u getVariable ["agh_climbState", "OFF"]) in ["AT_END", "OFF", "HOLDING", "AT_TOP"] } }, 60] call acc_fnc_poll;
    acc_descendInfo = format ["sawClimbingDown=%1 stoppedAt=%2 stateAtStop=%3 player=%4 refusals=%5 lifeState=%6 anim=%7", _down, (_u call acc_fnc_hAbove) toFixed 2, _u getVariable ["agh_climbState", "OFF"], player isEqualTo _u, acc_refusals, lifeState _u, animationState _u];
    [_u, "none"] call agh_fnc_setClimbInput;
    [{ (_u getVariable ["agh_climbState", "OFF"]) == "HOLDING" && { vectorMagnitude velocity _u < 0.05 } }, 5] call acc_fnc_poll
};
// [how] call _letGo: lets go ("fn" calls agh_fnc_letGo, "key" calls the let go key's handler), samples every frame,
// and returns [state before, position, velocity before, height, frames to OFF, seconds to OFF, seconds to 0.05 m lower, first sample after OFF, key result].
private _letGo = {
    params ["_how"];
    acc_samples = [];
    acc_sampleUnit = _u;
    private _s0 = _u getVariable ["agh_climbState", "OFF"];
    private _p0 = getPosASL _u;
    private _v0 = velocity _u;
    private _h0 = _u call acc_fnc_hAbove;
    private _f0 = diag_frameNo;
    private _t0 = diag_tickTime;
    private _g0 = time;
    private _fps0 = diag_fps;
    private _eh = addMissionEventHandler ["EachFrame", {
        acc_samples pushBack [diag_frameNo, diag_tickTime, getPosASL acc_sampleUnit, velocity acc_sampleUnit, acc_sampleUnit getVariable ["agh_climbState", "OFF"], time];
    }];
    private _keyRes = "-";
    if (_how == "key") then {
        _keyRes = [findDisplay 46, 45, false, true, false] call (_kLet select 3);
    } else {
        [_u] call agh_fnc_letGo;
    };
    acc_letGos = acc_letGos + 1;
    // "At once" is in the game's time: when a frame hitch slows the game, the whole world falls slower, not only the
    // climber. The wait ends when the player is off and 5 cm lower, or 1 s of game time has passed; if game time
    // stands still, it ends after 10 s and the line says so (gameSecondsWaited).
    [{
        ((acc_samples findIf { (_x select 4) == "OFF" }) >= 0 && { (acc_samples findIf { ((_x select 2) select 2) <= (_p0 select 2) - 0.05 }) >= 0 })
            || { time - _g0 > 1 }
    }, 10] call acc_fnc_poll;
    removeMissionEventHandler ["EachFrame", _eh];
    private _iOff = acc_samples findIf { (_x select 4) == "OFF" };
    private _iDrop = acc_samples findIf { ((_x select 2) select 2) <= (_p0 select 2) - 0.05 };
    private _fOff = if (_iOff < 0) then { -1 } else { ((acc_samples select _iOff) select 0) - _f0 };
    private _tOff = if (_iOff < 0) then { -1 } else { ((acc_samples select _iOff) select 5) - _g0 };
    private _tDrop = if (_iDrop < 0) then { -1 } else { ((acc_samples select _iDrop) select 5) - _g0 };
    private _first = if (_iOff < 0) then { [] } else { acc_samples select _iOff };
    // What the game shows of the unit after the wait: real time, frame rate, and the engine's view of the unit.
    private _rDrop = if (_iDrop < 0) then { -1 } else { ((acc_samples select _iDrop) select 1) - _t0 };
    private _seen = format ["realSecondsTo5cmLower=%1 gameSecondsWaited=%2 realSecondsWaited=%3 fps=%4/%5 dzWaited=%6 velocityAfter=%7 attachedTo=%8 simulation=%9 touchingGround=%10 anim=%11 gamePaused=%12 gameFocused=%13 accTime=%14 dialog=%15",
        _rDrop toFixed 3, (time - _g0) toFixed 3, (diag_tickTime - _t0) toFixed 3, round _fps0, round diag_fps, (((getPosASL _u) select 2) - (_p0 select 2)) toFixed 3,
        (velocity _u) apply { _x toFixed 2 }, attachedTo _u, simulationEnabled _u, isTouchingGround _u, animationState _u, isGamePaused, isGameFocused, accTime, dialog];
    [_s0, _p0, _v0, _h0, _fOff, _tOff, _tDrop, _first, _keyRes, _t0, _seen]
};
// [result of _letGo, label] call _logAtOnce: US-009-1 and US-009-1-freed for one let go.
private _logAtOnce = {
    params ["_r", "_label"];
    _r params ["_s0", "_p0", "_v0", "_h0", "_fOff", "_tOff", "_tDrop", "_first", "_k", "_t0", "_seen"];
    private _offOk = _fOff >= 0 && { _fOff <= 2 || { _tOff <= 0.1 } };
    // 5 cm lower within 0.2 s of when a free fall from the velocity the player had would be: 0.1 s from rest, so 0.3 s;
    // a player climbing up keeps rising for a moment first (CLB-02), 0.43 s at 2 m/s.
    private _vz = _v0 select 2;
    private _tFree = (_vz + sqrt (_vz * _vz + 2 * _g * 0.05)) / _g;
    private _dropOk = _tDrop >= 0 && { _tDrop <= _tFree + 0.2 };
    ["US-009-1", _offOk && _dropOk, format ["%1 from=%2 height=%3 framesToOff=%4 gameSecondsToOff=%5 gameSecondsTo5cmLower=%6 freeFallSeconds=%8 %7", _label, _s0, _h0 toFixed 2, _fOff, _tOff toFixed 3, _tDrop toFixed 3, _seen, _tFree toFixed 3]] call acc_fnc_log;
    private _freed = [{ isNull (_a getVariable ["agh_holder", objNull]) && { isNull (_u getVariable ["agh_onRope", objNull]) } && { ({ (_x select 0) isEqualTo _a && { isNull (_x select 1) } } count acc_hcLocal) >= acc_letGos } }, 5] call acc_fnc_poll;
    ["US-009-1-freed", _freed, format ["%1 holder=%2 onRope=%3 freedEvents=%4 letGos=%5", _label, _a getVariable ["agh_holder", "unset"], _u getVariable ["agh_onRope", "unset"], { (_x select 0) isEqualTo _a && { isNull (_x select 1) } } count acc_hcLocal, acc_letGos]] call acc_fnc_log;
};
private _fail = {
    params ["_ids", "_why"];
    { [_x, false, _why] call acc_fnc_log } forEach _ids;
};

// In singleplayer the game's -autotest ends the mission when the player dies, so a unit whose fall may kill it lands as AI:
// once it has let go, the machine's player becomes a spare rifleman on the ground (_handOff). Afterwards (_takeBack) the
// player is the climber again, or, if the climber died, a new rifleman is.
private _newUnit = {
    private _n = (createGroup [west, true]) createUnit [typeOf _u, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _n setPosATL [(_c select 0) - 40, _c select 1, 0];
    _n
};
private _handOff = { if (!isMultiplayer) then { selectPlayer (call _newUnit) } };
private _takeBack = {
    if (alive _u) then {
        if (player != _u) then { private _old = player; selectPlayer _u; deleteVehicle _old };
    } else {
        private _n = if (player != _u) then { player } else { call _newUnit };
        if (player != _n) then { selectPlayer _n };
        _u = _n;
    };
};
