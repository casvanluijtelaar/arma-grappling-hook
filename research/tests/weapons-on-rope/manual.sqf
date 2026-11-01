// AGHT engine test: weapons-on-rope, the scroll actions of a manual run (run-test.ps1 -Manual).
// The player hangs 3 m up on a hidden helper with the pistol or the rifle in a standing state, or in the
// ladder pose with the pistol, and aims and fires at the target 20 m ahead (decision 4 of
// research/13-defaults-and-spec-gaps.md).
call compile preprocessFileLineNumbers "aght_manual.sqf";

player setDir 0;
AGHT_wpnGround = getPosATL player;
private _target = createVehicle ["TargetP_Inf_F", player getRelPos [20, 0], [], 0, "CAN_COLLIDE"];
_target setDir 180;

AGHT_fnc_wpnOff = {
    if (isNil "AGHT_wpnHelper") exitWith {};
    detach player;
    deleteVehicle AGHT_wpnHelper;
    AGHT_wpnHelper = nil;
    player switchMove [""];
    player setPosATL AGHT_wpnGround;
    player setDir 0;
    player setVelocity [0, 0, 0];
};

AGHT_fnc_wpnHang = {
    params ["_weapon", "_anim"];
    call AGHT_fnc_wpnOff;
    AGHT_wpnHelper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    AGHT_wpnHelper hideObjectGlobal true;
    AGHT_wpnHelper setPosASL ((AGLToASL AGHT_wpnGround) vectorAdd [0, 0, 3]);
    AGHT_wpnHelper setDir 0;
    player attachTo [AGHT_wpnHelper, [0, 0, 0]];
    player setDir 0;
    player selectWeapon _weapon;
    sleep 1;
    player switchMove [_anim];
    sleep 0.5;
    diag_log format ["AGHT_WPN manual hang weapon=%1 anim=%2 currentWeapon=%3", _weapon, animationState player, currentWeapon player];
    // While held, the scroll menu is not available: the way down is a debug-console line.
    hint format ["Held 3 m up: %1 in %2. Aim (right mouse), use the sights and fire at the target 20 m ahead.\n\nDown: Esc, debug console, Local Exec:\n[] call AGHT_fnc_wpnOff;", _weapon, _anim];
};

["Hang 3 m up: pistol, standing pistol state", { [handgunWeapon player, "AmovPercMstpSrasWpstDnon"] call AGHT_fnc_wpnHang; }] call AGHT_fnc_manualAction;
["Hang 3 m up: rifle, standing rifle state", { [primaryWeapon player, "AmovPercMstpSrasWrflDnon"] call AGHT_fnc_wpnHang; }] call AGHT_fnc_manualAction;
["Hang 3 m up: pistol, ladder pose (LadderCivilStatic)", { [handgunWeapon player, "LadderCivilStatic"] call AGHT_fnc_wpnHang; }] call AGHT_fnc_manualAction;
["Back to the ground", { call AGHT_fnc_wpnOff; }] call AGHT_fnc_manualAction;
["Refill ammunition", { player setVehicleAmmo 1; }] call AGHT_fnc_manualAction;
["Run the scripted steps (weapons.sqf)", { call AGHT_fnc_wpnOff; [] execVM "weapons.sqf"; }] call AGHT_fnc_manualAction;
hint "Manual run: the hang actions are in the scroll menu. The target is 20 m ahead.";
