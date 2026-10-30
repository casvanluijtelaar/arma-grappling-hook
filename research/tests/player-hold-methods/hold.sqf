// AGHT engine test: player-hold-methods. See README.md.
// Run on the player's own machine from the debug console (Local Exec):
//   ["attach"] execVM "hold.sqf";   or "svt" or "setpos"
// Moves the player up a 10 m wall face in 20 s, holds 10 s at the top, then puts the player back on the ground.

params [["_method", "attach"]];

private _log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_HOLD %1 %2 %3 t=%4", _this # 2, _tag, _data, time];
    diag_log _line;
    systemChat _line;
};

// A wall to climb: a cargo tower 6 m ahead, made once.
if (isNil "AGHT_holdTower") then {
    AGHT_holdTower = createVehicle ["Land_Cargo_Tower_V1_F", player getRelPos [8, 0], [], 0, "CAN_COLLIDE"];
    AGHT_holdTower setDir (getDir player);
    sleep 1;
};
(boundingBoxReal AGHT_holdTower) params ["_min", "_max"];
// The face nearest the player, 0.35 m out from it.
private _bottom = AGLToASL (AGHT_holdTower modelToWorld [0, (_min # 1) - 0.35, 0]);
_bottom set [2, getTerrainHeightASL _bottom];
private _top = _bottom vectorAdd [0, 0, 10];
private _dir = getDir AGHT_holdTower;
["start", [_method, "bottom", _bottom, "top", _top, "version", productVersion], _method] call _log;

AGHT_holdHits = 0;
private _hitEh = player addEventHandler ["HandleDamage", { AGHT_holdHits = AGHT_holdHits + 1; diag_log format ["AGHT_HOLD HandleDamage %1", _this select [0, 5]]; }];

private _helper = objNull;
player setPosASL _bottom;
player setDir _dir;

if (_method == "attach") then {
    _helper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _helper hideObjectGlobal true;
    _helper setPosASL _bottom;
    _helper setDir _dir;
    player attachTo [_helper, [0, 0, 0]];
    player setDir 0; // relative to the helper
};

player switchMove ["LadderCivilUpLoop"];

private _t0 = time;
private _climb = 20;
AGHT_holdState = [_method, _helper, _bottom, _top, _t0, _climb, _dir];

private _eh = addMissionEventHandler ["EachFrame", {
    AGHT_holdState params ["_method", "_helper", "_bottom", "_top", "_t0", "_climb", "_dir"];
    private _k = ((time - _t0) / _climb) min 1;
    private _pos = _bottom vectorAdd ((_top vectorDiff _bottom) vectorMultiply _k);
    private _vel = if (_k < 1) then { (_top vectorDiff _bottom) vectorMultiply (1 / _climb) } else { [0, 0, 0] };
    private _vDir = [sin _dir, cos _dir, 0];
    switch (_method) do {
        case "attach": { _helper setPosASL _pos; };
        case "svt": { player setVelocityTransformation [_pos, _pos, _vel, _vel, _vDir, _vDir, [0, 0, 1], [0, 0, 1], 1]; };
        case "setpos": { player setPosASL _pos; player setVelocity [0, 0, 0]; };
    };
}];

for "_i" from 1 to _climb do {
    sleep 1;
    ["climbing", ["posASL", getPosASL player, "anim", animationState player, "touchingGround", isTouchingGround player, "freefall", getUnitFreefallInfo player, "attachedTo", attachedTo player], _method] call _log;
};

player switchMove ["LadderCivilStatic"];
for "_i" from 1 to 10 do {
    sleep 1;
    ["holding", ["posASL", getPosASL player, "anim", animationState player, "damage", damage player, "hits", AGHT_holdHits], _method] call _log;
};

removeMissionEventHandler ["EachFrame", _eh];
if (_method == "attach") then { detach player; deleteVehicle _helper; };
player switchMove [""];
private _away = AGHT_holdTower modelToWorld [0, (_min # 1) - 3, 0];
_away set [2, 0];
player setPosATL _away;
player setVelocity [0, 0, 0];
player removeEventHandler ["HandleDamage", _hitEh];
["end", ["damage", damage player, "hits", AGHT_holdHits], _method] call _log;
