// AGHT engine test: hook-ground-item, a manual run (run-test.ps1 -Manual); init.sqf starts it on every machine.
// The server makes the five drops of drive.sqf 3 to 15 m east of p1. The player takes each hook through the
// inventory (I, facing the holder) and looks for a vanilla Take action in the scroll menu; the TAKE lines and
// the server's HOLDER DELETED lines are logged. A late client joins when a player asks, and looks too.
AGHT_drops = [
    ["GroundWeaponHolder", "AGHT_mag_hook_grenadeSim", 3, 0],
    ["GroundWeaponHolder_Scripted", "AGHT_mag_hook_grenadeSim", 6, 0],
    ["WeaponHolderSimulated", "AGHT_mag_hook_grenadeSim", 9, 3],
    ["WeaponHolderSimulated_Scripted", "AGHT_mag_hook_grenadeSim", 12, 0],
    ["GroundWeaponHolder", "AGHT_mag_hook_40mm", 15, 0]
];

if (isServer) exitWith {
    waitUntil { sleep 0.5; count (allPlayers select { name _x == "p1" }) > 0 };
    sleep 3;
    private _base = getPosATL ((allPlayers select { name _x == "p1" }) # 0);
    AGHT_dropPositions = AGHT_drops apply {
        _x params ["_holder", "_mag", "_east", "_up"];
        [_holder, _mag, _base vectorAdd [_east, 0, _up]] call AGHT_fnc_drop;
        _base vectorAdd [_east, 0, 0]
    };
    publicVariable "AGHT_dropPositions";
};
if (!hasInterface) exitWith {};

call compile preprocessFileLineNumbers "aght_manual.sqf";
waitUntil { !isNull player };
private _run = call compile preprocessFileLineNumbers "aght_run.sqf";
private _late = format ["p%1", (_run get "clients") + 1];
if ((_run get "lateClients") > 0) then {
    [format ["Start the late client %1", _late], {
        [{ diag_log format ["AGHT_TEST|START|%1", _this]; }, _this] call AGHT_fnc_onServer;
        hint format ["%1 starts in its own window; it joins in progress.", _this];
    }, _late] call AGHT_fnc_manualAction;
};
["Go to the drops (facing east)", {
    private _p = AGHT_dropPositions # 0;
    player setPosATL (_p vectorAdd [-3, -1.5, 0]);
    player setDir 90;
}] call AGHT_fnc_manualAction;
["Log what this machine sees at each drop", { { [_x] call AGHT_fnc_look; } forEach AGHT_dropPositions; }] call AGHT_fnc_manualAction;

waitUntil { !isNil "AGHT_dropPositions" };
player setDir 90;
hint parseText ("Manual run: five hooks lie east of p1, at<br/>" + ((AGHT_drops apply { format ["%1 m: %2 (%3)", _x # 2, _x # 0, ["hook", "40mm hook"] select ((_x # 1) == "AGHT_mag_hook_40mm")] }) joinString "<br/>")
    + "<br/>Take each through the inventory (I) and check the scroll menu for a Take action.");
