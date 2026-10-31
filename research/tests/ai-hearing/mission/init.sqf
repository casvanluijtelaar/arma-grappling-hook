// Engine test ai-hearing. See ../README.md. Singleplayer or hosted; AI must be local to the machine running this.
// Needs the aght_t08 addon from ../../hook-projectile/addons.
AGHT_tag = "AGHT_HEAR";
AGHT_ais = [];
AGHT_distances = [10, 20, 40, 80];

// Riflemen beyond the wall, facing away from the player, held in place but free to turn and change behaviour.
AGHT_fnc_setup = {
    { deleteVehicle _x } forEach AGHT_ais;
    AGHT_ais = [];
    private _dir = getDir player;
    {
        private _pos = player getRelPos [_x, 0];
        private _grp = createGroup [east, true];
        private _ai = _grp createUnit ["O_Soldier_F", _pos, [], 0, "CAN_COLLIDE"];
        _ai setDir _dir;
        _ai disableAI "PATH";
        _grp setBehaviour "SAFE";
        _grp setCombatMode "GREEN"; // hold fire so a shot cannot change the next sample
        _ai setVariable ["AGHT_d", _x];
        _ai addEventHandler ["FiredNear", {
            params ["_unit", "_firer", "_distance", "_weapon", "_muzzle", "_mode", "_ammo"];
            diag_log format ["%1 FIREDNEAR ai=%2 firer=%3 dist=%4 ammo=%5", AGHT_tag, _unit getVariable "AGHT_d", name _firer, _distance, _ammo];
        }];
        AGHT_ais pushBack _ai;
    } forEach AGHT_distances;
    diag_log format ["%1 SETUP version=%2 player=%3", AGHT_tag, productVersion, getPosASL player];
};

AGHT_fnc_reset = {
    {
        _x forgetTarget player;
        group _x setBehaviour "SAFE";
        _x setDir getDir player;
    } forEach AGHT_ais;
    diag_log format ["%1 RESET", AGHT_tag];
};

AGHT_fnc_sample = {
    params ["_label"];
    [_label] spawn {
        params ["_label"];
        private _t0 = diag_tickTime;
        {
            private _at = _t0 + _x;
            waitUntil { diag_tickTime >= _at };
            private _rows = AGHT_ais apply {
                [_x getVariable "AGHT_d", (_x knowsAbout player) toFixed 2, behaviour _x, round (getDir _x)]
            };
            diag_log format ["%1 SAMPLE stim=%2 t=%3 rows[d,knowsAbout,behaviour,dir]=%4", AGHT_tag, _label, _x, _rows];
        } forEach [0, 2, 5, 10];
    };
};

// Scripted stimuli, run from the debug console.
AGHT_fnc_stim = {
    params ["_kind"];
    switch (_kind) do {
        case "say3D": { player say3D ["AGHT_t08_blip", 100] };
        case "say3DObject": {
            private _can = "Land_Can_V3_F" createVehicle (player getRelPos [1, 0]);
            _can say3D ["AGHT_t08_blip", 100];
        };
        case "playSound3D": { playSound3D ["A3\Sounds_F\sfx\blip1.wss", player, false, getPosASL player, 5, 1, 200] };
    };
    [_kind] call AGHT_fnc_sample;
};

if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player };
        removeAllWeapons player;
        player addVest "V_PlateCarrier1_rgr";
        player addMagazines ["30Rnd_65x39_caseless_mag", 3];
        { player addMagazines [_x, 2] } forEach ["AGHT_mag_hook_40mm", "AGHT_mag_hook_40mm_af2", "AGHT_mag_hook_40mm_af8", "AGHT_mag_hook_40mm_danger10"];
        player addWeapon "arifle_MX_GL_F";
        player addPrimaryWeaponItem "muzzle_snds_H";
        // Every shot by the player is sampled, labelled with ammo and suppressor.
        player addEventHandler ["FiredMan", {
            params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo"];
            [format ["fire:%1:supp=%2", _ammo, (primaryWeaponItems player) select 0]] call AGHT_fnc_sample;
        }];
        [] call AGHT_fnc_setup;
        hint "AGHT ai-hearing ready";
    };
};

// Run by research/tests/run-test.ps1: drive the steps without a person.
if (hasInterface && { fileExists "aght_run.sqf" }) then { [] execVM "drive.sqf"; };
