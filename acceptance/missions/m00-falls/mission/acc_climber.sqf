// Mission m00-falls, the climber's machine: let go while holding 2, 3, 5, 8, 10 and 15 m up, against the game's own fall
// from the same point. Checks: US-009-2, US-064-1, US-064-2, and US-009-1 and US-009-1-freed for these let gos
// (cases "2", "3", "5", "8", "10", "15", and "8x10", ten let gos 8 m up, run only when a filter names it). Written from spec/07-tech-stack.md, section 6, docs/placed-rope.md, US-009,
// US-064 and CLB-02. The climb speeds are the defaults.
#include "acc_base.inc.sqf"
private _ropeIds = ["US-009-1", "US-009-1-freed", "US-009-2", "US-064-1", "US-064-2"];
#include "acc_rope.inc.sqf"

// The low cases get on from below and climb up, the high ones from the top and climb down: the shorter climb at the
// default speeds (spec/04-functional-requirements.md, section 1), which the let go in these cases starts from.
// Standing on the ground 0.8 m out from the rope's line, within the get-on reach of 2.0 m.
private _bottomPos = _c vectorAdd [_lipX + 1.2, 0, 0];
_bottomPos set [2, getTerrainHeightASL _bottomPos];
private _getOnBottom = {
    _u setDamage 0;
    _u setPosASL _bottomPos;
    _u setDir 270;
    _u setVelocity [0, 0, 0];
    private _stood = (_u call acc_fnc_settle) && { _u call acc_fnc_serverHasMe };
    acc_refusals = [];
    [_u, _a] call agh_fnc_getOn;
    private _r = [{ (_u getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] }, 8] call acc_fnc_poll;
    acc_getOnInfo = format ["fromBelow stood=%1 state=%2 refusals=%3 lifeState=%4 player=%5", _stood, _u getVariable ["agh_climbState", "OFF"], acc_refusals, lifeState _u, player isEqualTo _u];
    _r
};
// [height] call _ascend: climbs up until the feet are at that height above the ground (no lower), then holds.
private _ascend = {
    params ["_h"];
    acc_refusals = [];
    [_u, "up"] call agh_fnc_setClimbInput;
    private _up = [{ (_u getVariable ["agh_climbState", "OFF"]) == "CLIMBING_UP" }, 3] call acc_fnc_poll;
    [{ (_u call acc_fnc_hAbove) >= _h - 0.005 || { (_u getVariable ["agh_climbState", "OFF"]) in ["AT_TOP", "OFF", "HOLDING", "AT_END"] } }, 60] call acc_fnc_poll;
    acc_descendInfo = format ["sawClimbingUp=%1 stoppedAt=%2 stateAtStop=%3 player=%4 refusals=%5 lifeState=%6 anim=%7", _up, (_u call acc_fnc_hAbove) toFixed 2, _u getVariable ["agh_climbState", "OFF"], player isEqualTo _u, acc_refusals, lifeState _u, animationState _u];
    [_u, "none"] call agh_fnc_setClimbInput;
    [{ (_u getVariable ["agh_climbState", "OFF"]) == "HOLDING" && { vectorMagnitude velocity _u < 0.05 } }, 5] call acc_fnc_poll
};

// The fall's simulation, for finding M00-004: [unit] call _trackStart samples the unit's height every frame until
// _trackStop, which returns "moved/frames": of the frames until the unit last moved, how many it moved in. A unit the
// engine moves every frame reads about 1; one it moves in coarse steps much less.
private _trackStart = {
    params ["_unit"];
    acc_track = [];
    acc_trackUnit = _unit;
    acc_trackEh = addMissionEventHandler ["EachFrame", { acc_track pushBack ((getPosASL acc_trackUnit) select 2) }];
};
private _trackStop = {
    removeMissionEventHandler ["EachFrame", acc_trackEh];
    private _moved = 0;
    private _last = 0;
    for "_i" from 1 to (count acc_track - 1) do {
        if ((acc_track select _i) != (acc_track select (_i - 1))) then { _moved = _moved + 1; _last = _i };
    };
    format ["%1/%2", _moved, _last]
};

// ---------------------------------------------------------------- US-009-2, US-064-1: the damage of letting go against the game's own fall from the same point
// Case "8x10", for finding M00-004: ten let gos 8 m up in place of the five heights, each against the game's own fall from
// its point. It runs only when a filter names it: a let go there does more damage now and then, about one in ten.
private _tenAt8 = (["US-009-2#8x10", "US-064-1#8x10"] findIf { _x in acc_only }) >= 0;
if (["US-009-1", "US-009-1-freed", "US-009-2", "US-064-1"] call acc_fnc_want) then {
    {
        private _h = _x;
        if !(_tenAt8 || { [["US-009-1", "US-009-1-freed", "US-009-2", "US-064-1"], str _h] call acc_fnc_wantCase }) then { continue };
        private _low = _h <= 5;
        if !(if (_low) then { call _getOnBottom } else { call _getOnTop }) then { [["US-009-2", "US-064-1"], format ["h=%1 get on did not hold the rope: %2", _h, acc_getOnInfo]] call _fail; continue };
        if !(if (_low) then { [_h] call _ascend } else { [_h] call _descend }) then { [["US-009-2", "US-064-1"], format ["h=%1 did not hold at that height: state=%2 height=%3 %4", _h, _u getVariable ["agh_climbState", ""], (_u call acc_fnc_hAbove) toFixed 2, acc_descendInfo]] call _fail; continue };
        _u call acc_fnc_heal;
        private _anim0 = animationState _u;
        private _r = ["fn"] call _letGo;
        [_u] call _trackStart;
        // The promise is a player's fall, and the engine moves the player's own unit every frame. A unit handed to the AI
        // with the camera 40 m away it moves in coarse steps, about one frame in ten, and the leg damage of such a fall
        // jumps with where those steps land (finding M00-004). So the let go and the game's fall land as the player, and
        // only a fall that may kill lands as AI, since -autotest ends the mission when the player dies: with ACE, whose
        // medical can kill from 8 m, or from 15 m. The game's fall below lands as the same kind of unit as the let go.
        if (acc_ace || { _h >= 15 }) then { call _handOff };
        [_r, format ["fn at HOLDING h=%1", _h]] call _logAtOnce;
        private _p0 = _r select 1;
        private _h0 = _r select 3;
        private _s1 = _u call acc_fnc_settle;
        private _sim1 = call _trackStop;
        private _sims = [];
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
            [_ref] call _trackStart;
            private _s2 = _ref call acc_fnc_settle;
            _sims pushBack (call _trackStop);
            private _o =(_ref call acc_fnc_damage) + [alive _ref, _s2];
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
        private _detail = format ["h=%1 letGo: damage=%2 legs=%3 alive=%4 settled=%5 hitPoints=%6 velocityBefore=%8 velocityFirstFrameOff=%9 anim=%10 asPlayer=%11 simMoved=%12 gameFallSimMoved=%13; gameFall [damage, legs, alive, settled]: %7",
            _h0 toFixed 2, _dam1 toFixed 3, _leg1 toFixed 3, _alive1, _s1, _all1 apply { _x toFixed 2 }, _refs apply { [(_x select 0) toFixed 3, (_x select 1) toFixed 3, _x select 3, _x select 4] }, (_r select 2) apply { _x toFixed 2 }, ((_r select 7) param [3, []]) apply { _x toFixed 2 }, _anim0, player isEqualTo _u, _sim1, _sims];
        if (_h <= 2) then {
            ["US-009-2", _s1 && { _alive1 } && { _dam1 < 0.001 } && { (_all1 findIf { _x >= 0.001 }) < 0 }, "no damage at 2 m: " + _detail] call acc_fnc_log;
        } else {
            ["US-009-2", _match >= 0, "as the game's fall: " + _detail] call acc_fnc_log;
            ["US-064-1", _legMatch >= 0, "leg damage as the game's fall: " + _detail] call acc_fnc_log;
        };
        call _takeBack;
        _u call acc_fnc_heal;
    } forEach ([[2, 3, 5, 8, 10], [8, 8, 8, 8, 8, 8, 8, 8, 8, 8]] select _tenAt8);
};

// ---------------------------------------------------------------- US-064-2: let go 15 m up and the fall does what the game's own fall from 15 m does
if ([["US-009-1", "US-009-1-freed", "US-064-2"], "15"] call acc_fnc_wantCase) then {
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
