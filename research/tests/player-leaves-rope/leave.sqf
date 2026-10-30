// AGHT engine test: player-leaves-rope. See README.md.
// Singleplayer, VR map, run from the debug console: [] execVM "leave.sqf";
// Uses agents (not the player) so a death does not end the test.

private _log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_LEAVE %1 %2 t=%3", _tag, _data, time];
    diag_log _line;
    systemChat _line;
};
["version", productVersion] call _log;

private _origin = player getRelPos [10, 0];
private _newAgent = {
    params ["_offset", "_name"];
    private _pos = _origin vectorAdd _offset;
    _pos set [2, 0];
    private _u = createAgent ["B_Soldier_F", _pos, [], 0, "CAN_COLLIDE"];
    _u setVariable ["AGHT_name", _name];
    _u addEventHandler ["HandleDamage", { diag_log format ["AGHT_LEAVE EH HandleDamage %1 %2", (_this # 0) getVariable "AGHT_name", _this select [1, 4]]; }];
    _u addEventHandler ["Hit", { diag_log format ["AGHT_LEAVE EH Hit %1 %2", (_this # 0) getVariable "AGHT_name", _this select [1, 2]]; }];
    _u addEventHandler ["Killed", { diag_log format ["AGHT_LEAVE EH Killed %1", (_this # 0) getVariable "AGHT_name"]; }];
    _u
};
// Hold an agent at height _h on an invisible helper.
private _hold = {
    params ["_u", "_h"];
    private _helper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _helper hideObjectGlobal true;
    private _p = getPosASL _u;
    _helper setPosASL (_p vectorAdd [0, 0, _h]);
    _u attachTo [_helper, [0, 0, 0]];
    _u switchMove ["LadderCivilStatic"];
    _helper
};

// Part 1: fall damage after letting go, from attachTo, at growing heights.
private _heights = [2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 30];
private _fallers = [];
{
    private _u = [[_forEachIndex * 3, 0, 0], format ["fall%1m", _x]] call _newAgent;
    private _helper = [_u, _x] call _hold;
    _fallers pushBack [_u, _helper, _x];
} forEach _heights;

// Part 1b: same at 8 m, held by setVelocityTransformation instead of attachTo, released at rest and sliding at 3 m/s.
private _svtRest = [[0, 6, 0], "svt8m-rest"] call _newAgent;
private _svtSlide = [[3, 6, 0], "svt8m-slide3"] call _newAgent;
AGHT_svtHold = [[_svtRest, (getPosASL _svtRest) vectorAdd [0, 0, 8]], [_svtSlide, (getPosASL _svtSlide) vectorAdd [0, 0, 8]]];
{ (_x # 0) switchMove ["LadderCivilStatic"]; } forEach AGHT_svtHold;
private _svtEh = addMissionEventHandler ["EachFrame", {
    { _x params ["_u", "_p"]; _u setVelocityTransformation [_p, _p, [0,0,0], [0,0,0], vectorDir _u, vectorDir _u, [0,0,1], [0,0,1], 1]; } forEach AGHT_svtHold;
}];

sleep 3;

{ _x params ["_u", "_helper", "_h"]; detach _u; _u switchMove [""]; deleteVehicle _helper; } forEach _fallers;
removeMissionEventHandler ["EachFrame", _svtEh];
_svtRest switchMove [""];
_svtSlide switchMove [""];
_svtSlide setVelocity [0, 0, -3];

private _deadline = time + 10;
waitUntil { sleep 0.2; time > _deadline || { ({ isTouchingGround (_x # 0) || !alive (_x # 0) } count _fallers) == count _fallers } };
sleep 2;
{
    _x params ["_u", "_helper", "_h"];
    [format ["fall %1m", _h], ["alive", alive _u, "damage", damage _u, "lifeState", lifeState _u, "legs", _u getHitPointDamage "HitLegs"]] call _log;
} forEach _fallers;
{
    [_x getVariable "AGHT_name", ["alive", alive _x, "damage", damage _x, "lifeState", lifeState _x, "legs", _x getHitPointDamage "HitLegs"]] call _log;
} forEach [_svtRest, _svtSlide];

// Part 2: unconscious and killed while attached at 6 m.
private _unc = [[0, 12, 0], "unconscious"] call _newAgent;
private _h1 = [_unc, 6] call _hold;
private _dead = [[3, 12, 0], "killed"] call _newAgent;
private _h2 = [_dead, 6] call _hold;
private _hurt = [[6, 12, 0], "hurt"] call _newAgent;
private _h3 = [_hurt, 6] call _hold;
sleep 2;
_unc setUnconscious true;
_dead setDamage 1;
_hurt setHitPointDamage ["HitLegs", 0.6];
sleep 3;
{
    [_x getVariable "AGHT_name", ["attachedTo", attachedTo _x, "heightATL", (getPosATL _x) # 2, "lifeState", lifeState _x, "anim", animationState _x]] call _log;
} forEach [_unc, _dead, _hurt];

["done", "look at the three agents at 6 m: unconscious, killed, hurt"] call _log;
