// The climber's machine: places a hook on the castle tower, gets on, climbs and lets go at set heights.
// Checks: CTL-01-keys, CTL-01-defaults, CTL-01-hold, US-009-1, US-009-1-freed, US-009-2, US-064-1, US-064-2, CLB-02-velocity.
// Written from spec/07-tech-stack.md, section 6, docs/placed-rope.md and the stories US-009 and US-064.

private _u = player;
private _g = 9.81;
private _tol = 0.0501;        // largest difference in damage or leg damage from the game's own fall from the same point: 0.05, and float rounding
// [let go's leg damage, leg damage of each of the game's falls that landed] call _aceLegsOk: with ACE, whose medical draws
// each fall's wound at random (from 5 m the legs read 0, 0.45, 0.5 or 0.95; from 8 m nearly always 0.95, now and then
// 0.45), the let go matches one of the game's falls, or lies within what they did: no more than the worst of them, and
// no wound only when one of them did none. The mod adds or removes nothing (CLB-02); a draw the ten falls missed is ACE's.
private _aceLegsOk = {
    params ["_leg", "_refLegs"];
    if (_refLegs isEqualTo []) exitWith { false };
    if ((_refLegs findIf { abs (_leg - _x) <= _tol }) >= 0) exitWith { true };
    private _max = selectMax _refLegs;
    private _min = selectMin _refLegs;
    _leg <= _max + _tol && { _leg > 0.001 || { _min <= 0.001 } }
};
acc_letGos = 0;
acc_hcLocal = [];
["agh_holderChanged", { acc_hcLocal pushBack [_this select 0, _this select 1] }] call CBA_fnc_addEventHandler;
acc_ropeUps = [];
["agh_ropeUp", { acc_ropeUps pushBack (_this select 0) }] call CBA_fnc_addEventHandler;
acc_refusals = [];
["agh_refused", { acc_refusals pushBack (_this select 1) }] call CBA_fnc_addEventHandler;

private _finish = {
    params ["_ok"];
    if (isMultiplayer) then {
        acc_p1done = [acc_letGos, missionNamespace getVariable ["acc_anchor", objNull], _u];
        publicVariable "acc_p1done";
    } else {
        [_ok] call compile preprocessFileLineNumbers "agh_done.sqf";
    };
};

// ---------------------------------------------------------------- CTL-01: the keybinds
private _kb = {
    private _r = ["Grappling hooks", _this] call CBA_fnc_getKeybind;
    if (isNil "_r") then { [] } else { _r }
};
private _kUp = "agh_climbUp" call _kb;
private _kDown = "agh_climbDown" call _kb;
private _kLet = "agh_letGo" call _kb;
[
    "CTL-01-keys",
    (count _kUp > 6) && { count _kDown > 6 } && { count _kLet > 6 },
    format ["climbUp=%1 climbDown=%2 letGo=%3", _kUp param [2, "none"], _kDown param [2, "none"], _kLet param [2, "none"]]
] call acc_fnc_log;

if (["CTL-01-defaults"] call acc_fnc_want) then {
    // The engine's encoding of a key with one modifier in actionKeys: the modifier's DIK code in the high byte.
    private _enc = {
        params ["_dik", "_mods"];
        _mods params ["_shift", "_ctrl", "_alt"];
        private _m = [];
        if (_shift) then { _m pushBack 42 };
        if (_ctrl) then { _m pushBack 29 };
        if (_alt) then { _m pushBack 56 };
        if (_m isEqualTo []) exitWith { _dik };
        if (count _m > 1) exitWith { -1 };
        (_m select 0) * 16777216 + _dik
    };
    private _defUp = (_kUp param [5, [-1, [false, false, false]]]);
    private _defDown = (_kDown param [5, [-1, [false, false, false]]]);
    private _defLet = (_kLet param [5, [-1, [false, false, false]]]);
    private _upOk = (_defUp select 0) in (actionKeys "MoveForward") && { (_defUp select 1) isEqualTo [false, false, false] };
    private _downOk = (_defDown select 0) in (actionKeys "MoveBack") && { (_defDown select 1) isEqualTo [false, false, false] };
    // Not Shift+V, Alt+V, V or Shift+X (DIK V = 47, X = 45).
    private _forbidden = [[47, [true, false, false]], [47, [false, false, true]], [47, [false, false, false]], [45, [true, false, false]]];
    private _letNotForbidden = !(_defLet in _forbidden) && { (_defLet select 0) > 0 };
    // No binding in the game's default key mapping.
    private _code = _defLet call _enc;
    private _clash = [];
    {
        private _a = configName _x;
        if (_code in (actionKeys _a)) then { _clash pushBack _a };
    } forEach configProperties [configFile >> "CfgDefaultKeysPresets" >> "Arma3" >> "Mappings"];
    [
        "CTL-01-defaults",
        _upOk && _downOk && _letNotForbidden && { _code >= 0 } && { _clash isEqualTo [] },
        format ["climbUp=%1 moveForward=%2 climbDown=%3 moveBack=%4 letGo=%5 letGoCode=%6 boundTo=%7", _defUp, actionKeys "MoveForward", _defDown, actionKeys "MoveBack", _defLet, _code, _clash]
    ] call acc_fnc_log;
};

// ---------------------------------------------------------------- set up: the tower, the lip, the hook
private _ropeIds = ["CTL-01-hold", "US-009-1", "US-009-1-freed", "US-009-2", "US-064-1", "US-064-2", "CLB-02-velocity"];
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
// [height] call _descend: climbs down until the feet are at that height above the ground, then holds.
private _descend = {
    params ["_h"];
    acc_refusals = [];
    [_u, "down"] call agh_fnc_setClimbInput;
    private _down = [{ (_u getVariable ["agh_climbState", "OFF"]) == "CLIMBING_DOWN" }, 3] call acc_fnc_poll;
    [{ (_u call acc_fnc_hAbove) <= _h + 0.01 || { (_u getVariable ["agh_climbState", "OFF"]) in ["AT_END", "OFF", "HOLDING", "AT_TOP"] } }, 60] call acc_fnc_poll;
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
    // climber. The wait ends when the player is off and 5 cm lower, or 0.5 s of game time has passed; if game time
    // stands still, it ends after 10 s and the line says so (gameSecondsWaited).
    [{
        ((acc_samples findIf { (_x select 4) == "OFF" }) >= 0 && { (acc_samples findIf { ((_x select 2) select 2) <= (_p0 select 2) - 0.05 }) >= 0 })
            || { time - _g0 > 0.5 }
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
    private _dropOk = _tDrop >= 0 && { _tDrop <= 0.3 };
    ["US-009-1", _offOk && _dropOk, format ["%1 from=%2 height=%3 framesToOff=%4 gameSecondsToOff=%5 gameSecondsTo5cmLower=%6 %7", _label, _s0, _h0 toFixed 2, _fOff, _tOff toFixed 3, _tDrop toFixed 3, _seen]] call acc_fnc_log;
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

// ---------------------------------------------------------------- CTL-01-hold: the keys act while held, and only on a rope
if (["CTL-01-hold", "US-009-1", "US-009-1-freed"] call acc_fnc_want) then {
    _u allowDamage false;
    if !(call _getOnTop) exitWith { [["CTL-01-hold", "US-009-1"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail };
    private _disp = findDisplay 46;
    private _r1 = [_disp, 31, false, false, false] call (_kDown select 3);
    private _s1 = [{ (_u getVariable ["agh_climbState", ""]) == "CLIMBING_DOWN" }, 3] call acc_fnc_poll;
    private _z1 = (getPosASL _u) select 2;
    [{ ((getPosASL _u) select 2) < _z1 - 0.5 }, 5] call acc_fnc_poll;
    private _moved1 = ((getPosASL _u) select 2) < _z1 - 0.5;
    private _r2 = [_disp, 31, false, false, false] call (_kDown select 4);
    private _s2 = [{ (_u getVariable ["agh_climbState", ""]) == "HOLDING" }, 3] call acc_fnc_poll;
    private _r3 = [_disp, 17, false, false, false] call (_kUp select 3);
    private _s3 = [{ (_u getVariable ["agh_climbState", ""]) == "CLIMBING_UP" }, 3] call acc_fnc_poll;
    private _z3 = (getPosASL _u) select 2;
    [{ ((getPosASL _u) select 2) > _z3 + 0.15 }, 5] call acc_fnc_poll;
    private _moved3 = ((getPosASL _u) select 2) > _z3 + 0.15;
    private _r4 = [_disp, 17, false, false, false] call (_kUp select 4);
    private _s4 = [{ (_u getVariable ["agh_climbState", ""]) == "HOLDING" }, 3] call acc_fnc_poll;
    private _lg = ["key"] call _letGo;
    [_lg, "key at HOLDING"] call _logAtOnce;
    private _r5 = _lg select 8;
    _u call acc_fnc_settle;
    // Off the rope every key passes through to the game and changes nothing.
    private _o1 = [_disp, 17, false, false, false] call (_kUp select 3);
    private _o2 = [_disp, 31, false, false, false] call (_kDown select 3);
    private _o3 = [_disp, 45, false, true, false] call (_kLet select 3);
    private _sOff = _u getVariable ["agh_climbState", "OFF"];
    [
        "CTL-01-hold",
        _r1 isEqualTo true && _s1 && _moved1 && _s2 && { _r3 isEqualTo true } && _s3 && _moved3 && _s4 && { _r5 isEqualTo true } && { (_lg select 5) >= 0 }
            && { _o1 isEqualTo false } && { _o2 isEqualTo false } && { _o3 isEqualTo false } && { _sOff == "OFF" },
        format ["onRope: downKey=%1 climbingDown=%2 moved=%3 released->holding=%4 upKey=%5 climbingUp=%6 moved=%7 released->holding=%8 letGoKey=%9 off=%10; offRope: up=%11 down=%12 letGo=%13 state=%14",
            _r1, _s1, _moved1, _s2, _r3, _s3, _moved3, _s4, _r5, (_lg select 5) >= 0, _o1, _o2, _o3, _sOff]
    ] call acc_fnc_log;
    _u allowDamage true;
};

// ---------------------------------------------------------------- US-009-1 at the top, CLB-02-velocity climbing down and up
if (["US-009-1", "US-009-1-freed", "CLB-02-velocity"] call acc_fnc_want) then {
    _u allowDamage false;
    if (call _getOnTop) then {
        private _r = ["fn"] call _letGo;
        [_r, "fn at AT_TOP"] call _logAtOnce;
        _u call acc_fnc_settle;
    } else { [["US-009-1"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail };

    {
        _x params ["_input", "_state", "_label"];
        if !(call _getOnTop) then { [["US-009-1", "CLB-02-velocity"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail; continue };
        [12] call _descend;
        [_u, _input] call agh_fnc_setClimbInput;
        private _moving = [{ (_u getVariable ["agh_climbState", ""]) == _state && { abs ((velocity _u) select 2) > 0.2 } }, 4] call acc_fnc_poll;
        private _r = ["fn"] call _letGo;
        [_r, _label] call _logAtOnce;
        _r params ["_s0", "_p0", "_v0", "_h0", "_fOff", "_tOff", "_tDrop", "_first", "_k", "_t0"];
        if (_first isEqualTo []) then {
            ["CLB-02-velocity", false, format ["%1 never OFF", _label]] call acc_fnc_log;
        } else {
            private _dt = (_first select 1) - _t0;
            private _v1 = _first select 3;
            private _expZ = (_v0 select 2) - _g * _dt;
            private _dz = abs ((_v1 select 2) - _expZ);
            private _dxy = vectorMagnitude ([(_v1 select 0) - (_v0 select 0), (_v1 select 1) - (_v0 select 1), 0]);
            ["CLB-02-velocity", _moving && { _dz <= 0.35 } && { _dxy <= 0.35 },
                format ["%1 state=%2 velocityBefore=%3 velocityFirstFrameOff=%4 after=%5s expectedZ=%6 offZ=%7 offXY=%8", _label, _s0, _v0, _v1, _dt toFixed 3, _expZ toFixed 2, _dz toFixed 2, _dxy toFixed 2]] call acc_fnc_log;
        };
        _u call acc_fnc_settle;
    } forEach [["down", "CLIMBING_DOWN", "fn while CLIMBING_DOWN"], ["up", "CLIMBING_UP", "fn while CLIMBING_UP"]];
    _u allowDamage true;
};

// ---------------------------------------------------------------- US-009-2, US-064-1: the damage of letting go against the game's own fall from the same point
if (["US-009-1", "US-009-1-freed", "US-009-2", "US-064-1"] call acc_fnc_want) then {
    {
        private _h = _x;
        if !(call _getOnTop) then { [["US-009-2", "US-064-1"], format ["h=%1 get on from the top did not reach AT_TOP: %2", _h, acc_getOnInfo]] call _fail; continue };
        if !([_h] call _descend) then { [["US-009-2", "US-064-1"], format ["h=%1 did not hold at that height: state=%2 height=%3 %4", _h, _u getVariable ["agh_climbState", ""], (_u call acc_fnc_hAbove) toFixed 2, acc_descendInfo]] call _fail; continue };
        _u call acc_fnc_heal;
        private _r = ["fn"] call _letGo;
        call _handOff;
        [_r, format ["fn at HOLDING h=%1", _h]] call _logAtOnce;
        private _p0 = _r select 1;
        private _h0 = _r select 3;
        private _s1 = _u call acc_fnc_settle;
        private _d1 = _u call acc_fnc_damage;
        private _alive1 = alive _u;
        // The game's own fall: the same unit, healed, at rest at the same point. The game's fall is the same each time
        // without ACE; ACE's medical gives a fall a random wound, so with ACE the let go must match one of its falls.
        _d1 params ["_dam1", "_leg1", "_all1"];
        // With ACE a fall from 8 m kills now and then, at random, so with ACE only the leg damage is compared; alive is logged.
        // A fall is compared only when it landed: the let go and the game's fall each came to rest on the ground. Two units
        // left in the air both read no damage, which says nothing of a fall.
        private _isMatch = { _s1 && { _this select 4 } && { if (acc_ace) then { abs (_leg1 - (_this select 1)) <= _tol } else { (_this select 3) isEqualTo _alive1 && { abs (_dam1 - (_this select 0)) <= _tol } && { abs (_leg1 - (_this select 1)) <= _tol } } } };
        private _isLegMatch = { _s1 && { _this select 4 } && { acc_ace || { (_this select 3) isEqualTo _alive1 } } && { abs (_leg1 - (_this select 1)) <= _tol } && { ((_this select 1) > 0) isEqualTo (_leg1 > 0) } };
        private _refs = [];
        private _match = -1;
        private _legMatch = -1;
        // Without ACE one fall; with ACE, falls until one matches, at most ten.
        for "_i" from 1 to ([1, 10] select acc_ace) do {
            private _ref = if (alive _u) then { _u } else { call _newUnit };
            _ref call acc_fnc_heal;
            _ref setPosASL _p0;
            _ref setVelocity [0, 0, 0];
            private _s2 = _ref call acc_fnc_settle;
            private _o = (_ref call acc_fnc_damage) + [alive _ref, _s2];
            _refs pushBack _o;
            if (_match < 0 && { _o call _isMatch }) then { _match = count _refs - 1 };
            if (_legMatch < 0 && { _o call _isLegMatch }) then { _legMatch = count _refs - 1 };
            if (_ref != _u) then { deleteVehicle _ref };
            if (_match >= 0 && { _legMatch >= 0 }) exitWith {};
        };
        if (acc_ace) then {
            private _ok = _s1 && { [_leg1, (_refs select { _x select 4 }) apply { _x select 1 }] call _aceLegsOk };
            _match = [-1, 0] select _ok;
            _legMatch = _match;
        };
        private _detail = format ["h=%1 letGo: damage=%2 legs=%3 alive=%4 settled=%5 hitPoints=%6; gameFall [damage, legs, alive, settled]: %7",
            _h0 toFixed 2, _dam1 toFixed 3, _leg1 toFixed 3, _alive1, _s1, _all1 apply { _x toFixed 2 }, _refs apply { [(_x select 0) toFixed 3, (_x select 1) toFixed 3, _x select 3, _x select 4] }];
        if (_h <= 2) then {
            ["US-009-2", _s1 && { _alive1 } && { _dam1 < 0.001 } && { (_all1 findIf { _x >= 0.001 }) < 0 }, "no damage at 2 m: " + _detail] call acc_fnc_log;
        } else {
            ["US-009-2", _match >= 0, "as the game's fall: " + _detail] call acc_fnc_log;
            ["US-064-1", _legMatch >= 0, "leg damage as the game's fall: " + _detail] call acc_fnc_log;
        };
        call _takeBack;
        _u call acc_fnc_heal;
    } forEach [2, 3, 5, 8, 10];
};

// ---------------------------------------------------------------- US-064-2: let go 15 m up and the fall does what the game's own fall from 15 m does
if (["US-009-1", "US-009-1-freed", "US-064-2"] call acc_fnc_want) then {
    if !(call _getOnTop) exitWith { [["US-064-2"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail };
    if !([15] call _descend) exitWith { [["US-064-2"], format ["did not hold at 15 m: state=%1 height=%2 %3", _u getVariable ["agh_climbState", ""], (_u call acc_fnc_hAbove) toFixed 2, acc_descendInfo]] call _fail };
    _u call acc_fnc_heal;
    private _r = ["fn"] call _letGo;
    call _handOff;
    [_r, "fn at HOLDING h=15"] call _logAtOnce;
    private _p0 = _r select 1;
    private _h0 = _r select 3;
    private _s1 = _u call acc_fnc_settle;
    [{ !alive _u }, 3] call acc_fnc_poll;
    private _alive1 = alive _u;
    private _d1 = _u call acc_fnc_damage;
    private _life1 = lifeState _u;
    // The game's own 15 m fall from the same point (CLB-02): the unit itself, healed, if it lived; else a rifleman of the
    // same class 3 m along the face. Without ACE the game's fall is the same each time, so the let go must end as it does:
    // alive or dead alike, damage and leg damage within the tolerance. ACE's medical makes a fall random (healthy,
    // incapacitated or dead), so with ACE the let go must do the leg damage one of the game's falls does, falling again
    // until one does, at most ten times; the end states are logged. Both falls must have landed.
    private _refs = [];
    private _refLegs = [];
    private _hit = false;
    for "_i" from 1 to ([1, 10] select acc_ace) do {
        private _ref = objNull;
        if (alive _u) then {
            _ref = _u;
            _u call acc_fnc_heal;
            _u setPosASL _p0;
        } else {
            _ref = (createGroup [west, true]) createUnit [typeOf _u, [0, 0, 0], [], 0, "CAN_COLLIDE"];
            _ref setPosASL (_p0 vectorAdd [0, 3, 0]);
        };
        _ref setVelocity [0, 0, 0];
        private _s2 = _ref call acc_fnc_settle;
        [{ !alive _ref }, 3] call acc_fnc_poll;
        private _legs2 = _ref getHitPointDamage "HitLegs";
        private _dam2 = damage _ref;
        _refs pushBack [alive _ref, lifeState _ref, ["rifleman", "same unit"] select (_ref == _u), _dam2 toFixed 3, _legs2 toFixed 3, _s2];
        _hit = _s1 && { _s2 } && { abs (_legs2 - (_d1 select 1)) <= _tol } && { acc_ace || { (alive _ref) isEqualTo _alive1 && { abs (_dam2 - (_d1 select 0)) <= _tol } } };
        if (_s2) then { _refLegs pushBack _legs2 };
        if (_ref != _u) then { deleteVehicle _ref };
        if (_hit) exitWith {};
    };
    if (acc_ace) then { _hit = _s1 && { [_d1 select 1, _refLegs] call _aceLegsOk } };
    ["US-064-2", _hit, format ["h=%1 letGo: alive=%2 lifeState=%3 damage=%4 legs=%5 settled=%6; gameFall [alive, lifeState, unit, damage, legs, settled]: %7", _h0 toFixed 2, _alive1, _life1, (_d1 select 0) toFixed 3, (_d1 select 1) toFixed 3, _s1, _refs]] call acc_fnc_log;
};

[true] call _finish;
