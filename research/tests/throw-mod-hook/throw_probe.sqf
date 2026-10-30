// Logs which events a thrown test hook raises under vanilla, ACE advanced throwing and Animated Grenade Throwing.
// Paste into the debug console as the player and press LOCAL EXEC once per mission start. Output: RPT and systemChat, lines start with AGHT_THROW.
// Needs @aght_t08 (research/tests/hook-projectile/addons/aght_t08) for the test throwable AGHT_mag_hook_grenadeSim.

AGHT_throw_log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_THROW|%1|t=%2|%3", _tag, diag_tickTime toFixed 2, _data];
    diag_log text _line;
    systemChat _line;
};

player addMagazines ["AGHT_mag_hook_grenadeSim", 5];
player addMagazines ["HandGrenade", 2];

// 1. Engine events added directly
player addEventHandler ["Fired", {
    params ["", "_weapon", "_muzzle", "", "_ammo", "_magazine", "_projectile"];
    ["ENGINE_FIRED", [_weapon, _muzzle, _ammo, _magazine, typeOf _projectile]] call AGHT_throw_log;
}];
player addEventHandler ["FiredMan", {
    params ["", "_weapon", "_muzzle", "", "_ammo", "_magazine", "_projectile"];
    ["ENGINE_FIREDMAN", [_weapon, _muzzle, _ammo, _magazine, typeOf _projectile]] call AGHT_throw_log;
}];

// 2. CBA XEH fired (class event handler on all men)
if (!isNil "CBA_fnc_addClassEventHandler") then {
    ["CAManBase", "fired", {
        params ["_unit", "_weapon", "_muzzle", "", "_ammo", "_magazine", "_projectile"];
        if (_unit == player) then { ["CBA_XEH_FIRED", [_weapon, _muzzle, _ammo, _magazine, typeOf _projectile]] call AGHT_throw_log; };
    }] call CBA_fnc_addClassEventHandler;
};

// 3. ACE events, if ACE is loaded
if (isClass (configFile >> "CfgPatches" >> "ace_main")) then {
    ["ace_throwableThrown", { params ["_unit", "_projectile"]; ["ACE_THROWABLETHROWN", typeOf _projectile] call AGHT_throw_log; }] call CBA_fnc_addEventHandler;
    ["ace_firedPlayer", { params ["", "_weapon", "", "", "_ammo"]; ["ACE_FIREDPLAYER", [_weapon, _ammo]] call AGHT_throw_log; }] call CBA_fnc_addEventHandler;
};

// 4. Gesture changes (AGT's author points to GestureChanged for detecting its throw)
player addEventHandler ["GestureChanged", { params ["", "_gesture"]; ["GESTURE", _gesture] call AGHT_throw_log; }];

// 5. Fallback: find test projectiles near the player without any event, every 0.1 s
AGHT_throw_seen = [];
[] spawn {
    while {true} do {
        {
            if !(_x in AGHT_throw_seen) then {
                AGHT_throw_seen pushBack _x;
                ["SCAN_FOUND", [typeOf _x, getPosASL _x, velocity _x, isNull attachedTo _x]] call AGHT_throw_log;
                _x addEventHandler ["Deleted", { ["PROJ_DELETED", typeOf (_this select 0)] call AGHT_throw_log; }];
            };
        } forEach (player nearObjects ["AGHT_ammo_hook_grenadeSim", 15]);
        uiSleep 0.1;
    };
};

["READY", [productVersion, count magazines player]] call AGHT_throw_log;
