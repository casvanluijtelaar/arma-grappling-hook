// AGHT engine test: player-hold-methods, the ladder states off a ladder (an in-game check).
// Each call holds the player 10 m up the tower face on a hidden helper and plays the next ladder state of
// the player's moves config; ["off"] execVM "ladder-states.sqf" puts the player back on the ground.

params [["_what", "next"]];

if (_what == "off" && { isNil "AGHT_ladderHelper" }) exitWith {};
if (_what == "off") exitWith {
    detach player;
    deleteVehicle AGHT_ladderHelper;
    AGHT_ladderHelper = nil;
    player switchMove [""];
    // 3 m back from the wall, on the ground.
    private _p = player getRelPos [3, 180];
    _p set [2, 0];
    player setPosATL _p;
    player setVelocity [0, 0, 0];
    hint "";
};

if (isNil "AGHT_ladderStates") then {
    private _moves = configFile >> getText (configOf player >> "moves") >> "States";
    AGHT_ladderStates = ("(toLower configName _x) find 'ladder' == 0" configClasses _moves) apply { configName _x };
    AGHT_ladderIndex = -1;
    diag_log format ["AGHT_HOLD ladder states %1", AGHT_ladderStates];
};

if (isNil "AGHT_ladderHelper") then {
    if (isNil "AGHT_holdTower") then {
        AGHT_holdTower = createVehicle ["Land_Cargo_Tower_V1_F", player getRelPos [8, 0], [], 0, "CAN_COLLIDE"];
        AGHT_holdTower setDir (getDir player);
        sleep 1;
    };
    (boundingBoxReal AGHT_holdTower) params ["_min", "_max"];
    private _pos = AGLToASL (AGHT_holdTower modelToWorld [0, (_min # 1) - 0.35, 0]);
    _pos set [2, (getTerrainHeightASL _pos) + 10];
    AGHT_ladderHelper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    AGHT_ladderHelper hideObjectGlobal true;
    AGHT_ladderHelper setPosASL _pos;
    AGHT_ladderHelper setDir getDir AGHT_holdTower;
    player attachTo [AGHT_ladderHelper, [0, 0, 0]];
    player setDir 0;
};

AGHT_ladderIndex = (AGHT_ladderIndex + 1) mod count AGHT_ladderStates;
private _state = AGHT_ladderStates # AGHT_ladderIndex;
player switchMove [_state];
hint format ["Ladder state %1 of %2:\n%3", AGHT_ladderIndex + 1, count AGHT_ladderStates, _state];
diag_log format ["AGHT_HOLD ladder state %1 %2 anim=%3", AGHT_ladderIndex + 1, _state, animationState player];
