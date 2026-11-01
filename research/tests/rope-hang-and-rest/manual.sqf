// AGHT engine test: rope-hang-and-rest, the scroll actions of a manual run (run-test.ps1 -Manual).
// rope-hang.sqf makes the ropes and walks the player through A-len20 as in the unattended run; then the
// player looks at the ropes, walks through them, and can hang one over a wall.
call compile preprocessFileLineNumbers "aght_manual.sqf";

hint "Manual run: the ropes go up in front of you; the scripted walk-through follows in about 20 s.";
private _h = [] execVM "rope-hang.sqf";
waitUntil { scriptDone _h };

// Puts the player 6 m south of a rope's anchor, on the ground, facing it.
AGHT_fnc_hangGoTo = {
    params ["_name"];
    private _entry = (AGHT_ropeHangAll select { (_x # 0) == _name }) param [0, []];
    if (count _entry == 0) exitWith { hint format ["No rope %1", _name]; };
    private _a = getPosATL (_entry # 1);
    private _pos = [_a # 0, (_a # 1) - 6, 0];
    player setPosATL _pos;
    player setDir 0;
    hint format ["%1: anchor 6 m ahead, %2 m up", _name, round (_a # 2)];
};

{
    [format ["Go to rope %1", _x], { [_this] call AGHT_fnc_hangGoTo; }, _x] call AGHT_fnc_manualAction;
} forEach ["A-len20", "A-len100", "A-hiddenAnchor", "B-overRoof", "B-downWall"];

["Hang a rope over a wall (C-overWall)", {
    if (!isNil "AGHT_hangWall") exitWith { ["C-overWall"] call AGHT_fnc_hangGoTo; };
    // A concrete wall 10 m ahead, across the line of sight; a 10 m rope from 1.5 m above the middle of its top.
    AGHT_hangWall = createVehicle ["Land_Mil_WallBig_4m_F", player getRelPos [10, 0], [], 0, "CAN_COLLIDE"];
    AGHT_hangWall setDir getDir player;
    sleep 1;
    (boundingBoxReal AGHT_hangWall) params ["_min", "_max"];
    // Attached to the wall, as the tower anchors are: a rope on an anchor with simulation off is not drawn
    // (rope-mp-sync, manual run).
    private _a = createVehicle ["C_Quadbike_01_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _a allowDamage false;
    _a attachTo [AGHT_hangWall, [0, 0, (_max # 2) + 1.5]];
    private _r = ropeCreate [_a, [0, 0, 0], 10];
    AGHT_ropeHangAll pushBack ["C-overWall", _a, _r];
    sleep 10;
    ["C-overWall", ["wallTop", (AGHT_hangWall modelToWorld [0, 0, _max # 2]) # 2, "ends", ropeEndPosition _r, "segments", count ropeSegments _r]] call AGHT_log;
    hint "C-overWall: does the rope drape over the wall top or hang through it?";
}] call AGHT_fnc_manualAction;

hint "Manual run: walk around the ropes and through them. 'Go to rope ...' actions are in the scroll menu.";
