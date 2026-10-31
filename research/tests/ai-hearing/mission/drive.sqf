// Drives the ai-hearing steps without a person (research/tests/run-test.ps1); init.sqf starts it when the
// runner's aght_run.sqf is in the mission. Differences from the manual steps, because a script cannot aim:
// the 40mm hooks and rifle shots are fired level into the wall instead of straight up or into the ground,
// and the hooks of step 6 are dropped from 10 m above a point 5 m behind the 20 m rifleman instead of lobbed.
waitUntil { count AGHT_ais == 4 };

// The wall: two rows of Land_Mil_WallBig_4m_F, 24 m wide, 3 m north of the player.
private _dir = getDir player;
for "_row" from 0 to 1 do {
    for "_i" from -3 to 2 do {
        private _p = player getRelPos [3, 0];
        _p = _p vectorAdd [(_i + 0.5) * 4 * cos _dir, (_i + 0.5) * 4 * -(sin _dir), 0];
        private _w = createVehicle ["Land_Mil_WallBig_4m_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _w setDir _dir;
        _w setPosATL [_p # 0, _p # 1, _row * 3.5];
    };
};
// Crouched behind the wall, as the manual steps ask.
player playMoveNow "AmovPknlMstpSrasWrflDnon";
diag_log format ["%1 DRIVE wall built, line of sight to the 20 m rifleman: %2", AGHT_tag,
    [player, "VIEW"] checkVisibility [eyePos player, eyePos (AGHT_ais # 1)]];

// Fresh riflemen before every stimulus: AGHT_fnc_reset (forgetTarget, setBehaviour) did not bring alerted
// riflemen back to SAFE within 120 s. Then wait until all four are SAFE (ceiling 30 s).
private _ready = {
    [] call AGHT_fnc_setup;
    private _t = diag_tickTime;
    waitUntil { sleep 1; ({ behaviour _x == "SAFE" } count AGHT_ais == 4) || { diag_tickTime - _t > 30 } };
    if (diag_tickTime - _t > 30) then { diag_log format ["%1 DRIVE not all SAFE after 30 s", AGHT_tag]; };
    sleep 2;
};
// Each sample runs 10 s; wait a little longer before the next step.
private _settle = { sleep 12; };

{ call _ready; [_x] call AGHT_fnc_stim; call _settle; } forEach ["say3D", "say3DObject", "playSound3D"];

// 40mm hooks from the 3GL, one magazine type after the other.
{
    call _ready;
    player addWeaponItem ["arifle_MX_GL_F", [_x, 1, "GL_3GL_F"], true];
    player selectWeapon "GL_3GL_F";
    sleep 1;
    player forceWeaponFire ["GL_3GL_F", "Single"];
    diag_log format ["%1 DRIVE fired %2", AGHT_tag, _x];
    call _settle;
} forEach ["AGHT_mag_hook_40mm", "AGHT_mag_hook_40mm_af2", "AGHT_mag_hook_40mm_af8"];

// 6.5 mm, suppressed then unsuppressed.
player selectWeapon "arifle_MX_GL_F";
{
    call _ready;
    if (!_x) then { player removePrimaryWeaponItem "muzzle_snds_H"; };
    sleep 1;
    player forceWeaponFire ["arifle_MX_GL_F", "Single"];
    diag_log format ["%1 DRIVE fired 6.5mm suppressed=%2", AGHT_tag, _x];
    call _settle;
} forEach [true, false];
player addPrimaryWeaponItem "muzzle_snds_H";

// Hooks landing 5 m behind the 20 m rifleman: the quiet one with dangerRadiusHit -1, then danger 10.
{
    call _ready;
    private _ai = AGHT_ais # 1;
    // 5 m behind him, seen from the player.
    private _at = (getPosATL _ai) vectorAdd ((vectorDir player) vectorMultiply 5);
    private _shell = createVehicle [_x, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _shell setPosATL [_at # 0, _at # 1, 10];
    _shell setVelocity [0, 0, -20];
    [format ["drop:%1", _x]] call AGHT_fnc_sample;
    diag_log format ["%1 DRIVE dropped %2 at %3", AGHT_tag, _x, _at];
    call _settle;
} forEach ["AGHT_ammo_hook_40mm", "AGHT_ammo_hook_40mm_danger10"];

diag_log format ["%1 DRIVE done", AGHT_tag];
[true] call compile preprocessFileLineNumbers "aght_done.sqf";
