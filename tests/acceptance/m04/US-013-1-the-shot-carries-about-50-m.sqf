// @check US-013-1 The grapple gun's shot plays its own sound, whose sound carries about 50 m, and the catch and miss of the gun's hook play once each where they happen
// @tags acceptance acceptance-m04 US-013 SIG-01 FB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 60
//
// US-013 criterion 1 and SIG-01, the part the game lets a script read. The gun's fire mode
// agh_single plays the sound set agh_snd_gun (docs/grapple-gun.md, "Classes"), and every sound
// shader of that set carries no further than about 50 m: its range lies within 40 to 60 m
// ("The grapple gun as a check times it", spec/04-functional-requirements.md, section 1, reads
// "about 50 m" so). Read on every machine, which load one config. That a player 50 m off hears
// the shot and one 60 m off does not is by ear, the user's in G7; a second client listening waits
// on DEF-07. The catch and miss sounds' count and place are FB-02's and US-017's checks.

{
    ([_x, {
        private _mode = configFile >> "CfgWeapons" >> "agh_gun" >> "agh_single";
        private _sets = [];
        { _sets append (getArray (_x >> "soundSetShot")) } forEach ([_mode] + ("true" configClasses _mode));
        private _shaders = getArray (configFile >> "CfgSoundSets" >> "agh_snd_gun" >> "soundShaders");
        [isClass _mode, "agh_snd_gun" in _sets, count _shaders, _shaders apply { getNumber (configFile >> "CfgSoundShaders" >> _x >> "range") }]
    }] call skd_fnc_on) params ["_isMode", "_named", "_n", "_ranges"];
    [format ["%1: [fire mode agh_single, agh_snd_gun among its shot sound sets, shaders, their ranges m]", _x], [_isMode, _named, _n, _ranges]] call skd_fnc_evidence;
    [[_isMode, _named], "==", [true, true], format ["%1: the gun's fire mode plays agh_snd_gun", _x]] call skd_fnc_expect;
    [_n, ">", 0, format ["%1: agh_snd_gun has a sound shader", _x]] call skd_fnc_expect;
    [_ranges select { _x < 40 || { _x > 60 } }, "==", [], format ["%1: every shader of the shot carries 40 to 60 m", _x]] call skd_fnc_expect;
} forEach ((call skd_fnc_machines) select { _x isNotEqualTo "hc1" });
