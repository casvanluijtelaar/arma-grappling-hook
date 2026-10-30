// Engine test vanilla-config-values. See README.md.
// Paste into the debug console (or execVM this file) on a vanilla game with only the aght_t08 addon loaded.
// Writes every property, inherited ones included, of the listed classes to the RPT and to the clipboard.
private _targets = [
    ["CfgAmmo", ["G_40mm_HE", "B_65x39_Caseless", "B_556x45_Ball", "B_9x21_Ball", "GrenadeHand", "GrenadeHand_stone", "SmokeShell", "AGHT_ammo_hook_grenadeSim", "AGHT_ammo_hook_shellSim"]],
    ["CfgMagazines", ["HandGrenade", "1Rnd_HE_Grenade_shell", "30Rnd_65x39_caseless_mag", "30Rnd_556x45_Stanag", "AGHT_mag_gunhook"]],
    ["CfgWeapons", ["Throw", "muzzle_snds_H", "muzzle_snds_M", "muzzle_snds_L", "muzzle_snds_B", "hgun_P07_F", "AGHT_gun_A", "AGHT_gun_B"]],
    ["CfgMagazineWells", ["UGL_40x36", "CBA_40mm_M203", "CBA_40mm_EGLM"]],
    ["CfgVehicles", ["GroundWeaponHolder", "GroundWeaponHolder_Scripted", "WeaponHolderSimulated", "WeaponHolderSimulated_Scripted"]]
];

private _out = [format ["AGHT_CFG version=%1", productVersion]];
private _fnc_dump = {
    params ["_cfg", "_path", "_out", "_fnc_dump"];
    {
        private _name = format ["%1>>%2", _path, configName _x];
        if (isClass _x) then {
            [_x, _name, _out, _fnc_dump] call _fnc_dump;
        } else {
            private _v = if (isNumber _x) then { getNumber _x } else { if (isText _x) then { getText _x } else { getArray _x } };
            _out pushBack format ["AGHT_CFG %1 = %2", _name, _v];
        };
    } forEach configProperties [_cfg, "true", true];
};

{
    _x params ["_root", "_classes"];
    {
        private _cfg = configFile >> _root >> _x;
        if (isClass _cfg) then {
            private _parents = [];
            private _p = inheritsFrom _cfg;
            while { !isNull _p } do { _parents pushBack configName _p; _p = inheritsFrom _p; };
            _out pushBack format ["AGHT_CFG CLASS %1>>%2 parents=%3", _root, _x, _parents];
            [_cfg, format ["%1>>%2", _root, _x], _out, _fnc_dump] call _fnc_dump;
        } else {
            _out pushBack format ["AGHT_CFG MISSING %1>>%2", _root, _x];
        };
    } forEach _classes;
} forEach _targets;

{ diag_log _x } forEach _out;
copyToClipboard (_out joinString endl);
hint format ["AGHT_CFG: %1 lines to RPT and clipboard", count _out];
