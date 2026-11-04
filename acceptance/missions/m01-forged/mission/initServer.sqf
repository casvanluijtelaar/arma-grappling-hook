// Mission m01-forged, the server: a container to report landings on, a second one 22 m behind it, a wall, and open
// ground. It logs the forger's info lines, so they reach result.txt before the harness ends the client.
call compile preprocessFileLineNumbers "acc_lib.sqf";
call compile preprocessFileLineNumbers "acc_throw.sqf";
"acc_info" addPublicVariableEventHandler { diag_log text (_this select 1) };
private _mk = {
    params ["_cls", "_pos", "_dir"];
    private _o = createVehicle [_cls, _pos, [], 0, "CAN_COLLIDE"];
    _o setDir _dir; _o setPosATL _pos; _o enableSimulationGlobal false;
    _o
};
acc_targets = [
    ["near", "catch", ["Land_Cargo20_military_green_F", [1500, 5000, 0], 0] call _mk, AGLToASL [1500, 5000, 0]],
    ["far", "catch", ["Land_Cargo20_military_green_F", [1500, 5022, 0], 0] call _mk, AGLToASL [1500, 5022, 0]],
    ["wall", "catch", ["Land_Mil_WallBig_4m_F", [1510, 4996, 0], 0] call _mk, AGLToASL [1510, 4996, 0]],
    ["ground", "miss", objNull, AGLToASL [1500, 4960, 0]]
];
publicVariable "acc_targets";
if (!isMultiplayer) exitWith {};
[] spawn {
    private _all = [{ !isNil "acc_p1done" }, 900] call acc_fnc_poll;
    [_all] call compile preprocessFileLineNumbers "agh_done.sqf";
};
