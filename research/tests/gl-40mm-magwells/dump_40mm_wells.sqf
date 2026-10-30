// Logs every weapon muzzle that looks like a 40mm launcher, with its magazine wells.
// Paste into the Eden or in-mission debug console and press LOCAL EXEC. Output goes to the RPT, lines start with AGHT_GL.
// A muzzle counts as a launcher when one of its wells, or one of its magazines' ammo, names 40mm, UGL, VOG, GL or EGLM.

private _isGlWell = {
    private _n = toUpper _this;
    ("40" in _n) || {"UGL" in _n} || {"VOG" in _n} || {"3GL" in _n} || {"EGLM" in _n}
};

private _probes = ["1Rnd_HE_Grenade_shell", "AGHT_mag_hook_40mm"]; // vanilla single round; topic 8 test round (UGL_40x36 only), if @aght_t08 is loaded
private _count = 0;

{
    private _weaponCfg = _x;
    private _weapon = configName _weaponCfg;
    {
        private _muzzle = _x;
        private _muzzleCfg = [_weaponCfg >> _muzzle, _weaponCfg] select (_muzzle == "this");
        private _wells = getArray (_muzzleCfg >> "magazineWell");
        private _mags = getArray (_muzzleCfg >> "magazines");
        private _looksGl = (_wells findIf {_x call _isGlWell}) > -1 || {
            (_mags findIf {
                private _ammo = getText (configFile >> "CfgMagazines" >> _x >> "ammo");
                (configFile >> "CfgAmmo" >> _ammo) isKindOf ["G_40mm_HE", configFile >> "CfgAmmo"]
            }) > -1
        };
        if (_looksGl) then {
            private _compatible = compatibleMagazines [_weapon, _muzzle];
            private _fits = _probes apply {[_x, _x in _compatible]};
            diag_log text format ["AGHT_GL|%1|%2|%3|mod=%4|wells=%5|takes=%6|nMags=%7",
                _weapon, _muzzle, getText (_weaponCfg >> "displayName"), configSourceMod _weaponCfg, _wells, _fits, count _compatible];
            _count = _count + 1;
        };
    } forEach (getArray (_weaponCfg >> "muzzles"));
} forEach ("getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'type') in [1, 2, 4]}" configClasses (configFile >> "CfgWeapons"));

// The wells themselves: which magazines each 40mm well holds, per contributing addon.
{
    private _well = configName _x;
    if (_well call _isGlWell) then {
        {
            diag_log text format ["AGHT_GL_WELL|%1|%2|%3", _well, configName _x, getArray _x];
        } forEach configProperties [_x, "isArray _x", true];
    };
} forEach ("true" configClasses (configFile >> "CfgMagazineWells"));

diag_log text format ["AGHT_GL_DONE|%1 muzzles|%2", _count, productVersion];
hint format ["AGHT_GL: %1 launcher muzzles logged to RPT", _count];
