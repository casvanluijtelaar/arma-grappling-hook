// Engine test hook-projectile. See ../README.md. Runs on every machine, server and clients.
AGHT_tag = format ["AGHT_PROJ owner=%1 server=%2 iface=%3", clientOwner, isServer, hasInterface];
AGHT_fnc_watch = compile preprocessFileLineNumbers "watch.sqf";
diag_log format ["%1 START version=%2", AGHT_tag, productVersion];

// Every machine watches every unit, local or remote, to see where Fired and the projectile events reach.
[] spawn {
    while {true} do {
        {
            if !(_x getVariable ["AGHT_watched", false]) then {
                _x setVariable ["AGHT_watched", true];
                _x addEventHandler ["FiredMan", { _this call AGHT_fnc_watch }];
            };
        } forEach allUnits;
        sleep 1;
    };
};

if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player };
        removeAllWeapons player;
        player addVest "V_PlateCarrier1_rgr";
        player addBackpack "B_AssaultPack_rgr";
        player addMagazines ["AGHT_mag_hook_grenadeSim", 5];
        player addMagazines ["AGHT_mag_hook_shellSim", 5];
        player addMagazines ["AGHT_mag_hook_40mm", 5];
        player addMagazines ["30Rnd_65x39_caseless_mag", 2];
        player addWeapon "arifle_MX_GL_F";
        hint "AGHT hook-projectile ready";
    };
};

// Run by research/tests/run-test.ps1: drive the steps without a person.
if (fileExists "aght_run.sqf") then { [] execVM "drive.sqf"; };
