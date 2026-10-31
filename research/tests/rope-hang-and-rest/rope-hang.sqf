// AGHT engine test: rope-hang-and-rest. See README.md.
// Singleplayer, VR map, run from the debug console: [] execVM "rope-hang.sqf";
// Writes lines starting "AGHT_ROPE" to the RPT.

AGHT_log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_ROPE %1 %2", _tag, _data];
    diag_log _line;
    systemChat _line;
};

["version", productVersion] call AGHT_log;

// Vanilla rope type values (the wiki gives only the RopeRabbit example).
private _cfg = configFile >> "CfgVehicles" >> "Rope";
["config Rope", [
    "maxRelLenght", getNumber (_cfg >> "maxRelLenght"),
    "maxExtraLenght", getNumber (_cfg >> "maxExtraLenght"),
    "springFactor", getNumber (_cfg >> "springFactor"),
    "torqueFactor", getNumber (_cfg >> "torqueFactor"),
    "dampingFactor", getArray (_cfg >> "dampingFactor"),
    "segmentType", getText (_cfg >> "segmentType")
]] call AGHT_log;
["rope types", ("getText (_x >> 'simulation') == 'rope' || configName _x isKindOf ['Rope', configFile >> 'CfgVehicles']" configClasses (configFile >> "CfgVehicles")) apply {configName _x}] call AGHT_log;

// An anchor must be a transport with rope attachment enabled (ropeCreate wiki page).
private _anchorClass = "C_Quadbike_01_F";
private _newAnchor = {
    params ["_posASL", "_noSim"];
    private _a = createVehicle [_anchorClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _a allowDamage false;
    _a setPosASL _posASL;
    if (_noSim) then { _a enableSimulationGlobal false; };
    _a
};

private _origin = AGLToASL (player getRelPos [15, 0]);
private _all = [];

// A: free-hanging ropes of growing length from a non-simulated anchor 12 m up.
{
    private _a = [_origin vectorAdd [_forEachIndex * 4, 0, 12], true] call _newAnchor;
    private _r = ropeCreate [_a, [0, 0, 0], _x];
    _all pushBack [format ["A-len%1", _x], _a, _r];
} forEach [5, 20, 60, 100, 150];

// A: segment count (2.14 syntax), 20 m each.
{
    private _a = [_origin vectorAdd [_forEachIndex * 4, 8, 12], true] call _newAnchor;
    private _r = ropeCreate [_a, [0, 0, 0], 20, nil, nil, nil, _x];
    _all pushBack [format ["A-seg%1", _x], _a, _r];
} forEach [10, 63, 64];

// A: simulated anchor (falls?) and hidden anchor.
private _aSim = [_origin vectorAdd [0, 16, 12], false] call _newAnchor;
_all pushBack ["A-simulatedAnchor", _aSim, ropeCreate [_aSim, [0, 0, 0], 20]];
private _aHid = [_origin vectorAdd [4, 16, 12], true] call _newAnchor;
_aHid hideObjectGlobal true;
_all pushBack ["A-hiddenAnchor", _aHid, ropeCreate [_aHid, [0, 0, 0], 20]];

// B: anchors attached to a cargo tower: one above the roof, one just outside a wall at the top.
private _tower = createVehicle ["Land_Cargo_Tower_V1_F", ASLToAGL (_origin vectorAdd [0, 45, 0]), [], 0, "CAN_COLLIDE"];
sleep 1;
(boundingBoxReal _tower) params ["_min", "_max"];
["tower bbox", [_min, _max]] call AGHT_log;
private _b1 = createVehicle [_anchorClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
_b1 allowDamage false;
_b1 attachTo [_tower, [0, 0, (_max # 2) + 0.5]];
_all pushBack ["B-overRoof", _b1, ropeCreate [_b1, [0, 0, 0], 30]];
private _b2 = createVehicle [_anchorClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
_b2 allowDamage false;
_b2 attachTo [_tower, [(_max # 0) + 0.5, 0, (_max # 2) - 1]];
_all pushBack ["B-downWall", _b2, ropeCreate [_b2, [0, 0, 0], 40]];

AGHT_ropeHangAll = _all;

sleep 15;

{
    _x params ["_name", "_a", "_r"];
    if (isNull _r) then {
        [_name, "ropeCreate returned objNull"] call AGHT_log;
    } else {
        private _ends1 = ropeEndPosition _r;
        sleep 1;
        private _ends2 = ropeEndPosition _r;
        [_name, [
            "type", typeOf _r,
            "ropeLength", ropeLength _r,
            "segments", count ropeSegments _r,
            "startAGL", _ends2 param [0, []],
            "endAGL", _ends2 param [1, []],
            "endMovedIn1s", if (count _ends1 == 2 && count _ends2 == 2) then { (_ends1 # 1) distance (_ends2 # 1) } else { -1 },
            "anchorAGL", getPos _a,
            "ropesOnAnchor", count ropes _a
        ]] call AGHT_log;
    };
} forEach _all;

["done", "look at the tower ropes now"] call AGHT_log;

// In place of the player walking into a rope: the player is put 3 m from the free end of A-len20, facing it,
// and walks forward through it for 4 s. Logged: the rope's end and the player before, and each second.
private _target = (_all select { (_x # 0) == "A-len20" }) param [0, []];
if (count _target == 3 && { !isNull (_target # 2) }) then {
    private _r = _target # 2;
    private _end = (ropeEndPosition _r) # 1;
    private _start = _end vectorAdd [0, -3, 0];
    player setPosASL [_start # 0, _start # 1, getTerrainHeightASL _start];
    player setDir 0;
    ["walk start", ["ropeEnd", _end, "player", getPosASL player]] call AGHT_log;
    private _walk = addMissionEventHandler ["EachFrame", { if (animationState player != "amovpercmwlksraswrfldf") then { player playMoveNow "AmovPercMwlkSrasWrflDf"; }; }];
    for "_i" from 1 to 4 do {
        sleep 1;
        ["walk", [_i, "ropeEnd", (ropeEndPosition _r) # 1, "player", getPosASL player, "anim", animationState player]] call AGHT_log;
    };
    removeMissionEventHandler ["EachFrame", _walk];
    player playMoveNow "AmovPercMstpSrasWrflDnon";
    sleep 2;
    ["walk end", ["ropeEnd", (ropeEndPosition _r) # 1, "player", getPosASL player]] call AGHT_log;
};
