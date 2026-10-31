// Drives the hook-ground-item steps without a person (research/tests/run-test.ps1); init.sqf starts it on every
// machine when the runner's aght_run.sqf is in the mission. The server makes the five drops next to p1 instead of
// p1 asking for them; every client looks at each drop; p3 joins and looks; p2 takes each hook with the
// TakeMagazine action instead of the inventory. Whether a Take action shows in the scroll menu is an in-game check.
AGHT_drops = [
    ["GroundWeaponHolder", "AGHT_mag_hook_grenadeSim", 3, 0],
    ["GroundWeaponHolder_Scripted", "AGHT_mag_hook_grenadeSim", 6, 0],
    ["WeaponHolderSimulated", "AGHT_mag_hook_grenadeSim", 9, 3],
    ["WeaponHolderSimulated_Scripted", "AGHT_mag_hook_grenadeSim", 12, 0],
    ["GroundWeaponHolder", "AGHT_mag_hook_40mm", 15, 0]
];
AGHT_fnc_looked = { params ["_name"]; AGHT_lookedBy pushBackUnique _name; };

if (isServer) exitWith {
    AGHT_lookedBy = [];
    private _byName = { params ["_n"]; (allPlayers select { name _x == _n }) param [0, objNull] };
    waitUntil { sleep 0.5; !isNull (["p1"] call _byName) && { !isNull (["p2"] call _byName) } };
    sleep 3;
    private _p1 = ["p1"] call _byName;
    private _base = getPosATL _p1;
    AGHT_dropPositions = AGHT_drops apply {
        _x params ["_holder", "_mag", "_east", "_up"];
        private _pos = _base vectorAdd [_east, 0, _up];
        [_holder, _mag, _pos] call AGHT_fnc_drop;
        _base vectorAdd [_east, 0, 0]
    };
    publicVariable "AGHT_dropPositions";
    waitUntil { sleep 0.5; "p1" in AGHT_lookedBy && { "p2" in AGHT_lookedBy } };
    diag_log "AGHT_TEST|START|p3";
    waitUntil { sleep 0.5; "p3" in AGHT_lookedBy };
    AGHT_takeNow = true; publicVariable "AGHT_takeNow";
    waitUntil { sleep 0.5; !isNil "AGHT_taken" };
    sleep 5;
    { [_x] call AGHT_fnc_look; } forEach AGHT_dropPositions;
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
if (!hasInterface) exitWith {};
waitUntil { !isNull player && { !isNil "AGHT_dropPositions" } };
sleep 3;
{ [_x] call AGHT_fnc_look; } forEach AGHT_dropPositions;
[name player] remoteExecCall ["AGHT_fnc_looked", 2];
if (name player != "p2") exitWith {};
waitUntil { sleep 0.5; !isNil "AGHT_takeNow" };
{
    private _pos = AGHT_dropPositions # _forEachIndex;
    private _mag = _x # 1;
    private _holder = (nearestObjects [_pos, ["WeaponHolder", "WeaponHolderSimulated"], 3]) param [0, objNull];
    player setPosATL (_pos vectorAdd [0, -1.5, 0]);
    sleep 1;
    player action ["TakeMagazine", _holder, _mag];
    sleep 3;
    diag_log format ["%1 DRIVE took from %2 mags now=%3", AGHT_tag, typeOf _holder, {_x == _mag} count magazines player];
} forEach AGHT_drops;
AGHT_taken = true; publicVariableServer "AGHT_taken";
