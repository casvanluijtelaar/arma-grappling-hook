// @check US-013 The grapple gun's shot carries about 50 m to players, AI hear it less than a suppressed rifle shot, and its catch and miss sounds carry 50 m and alert no AI
// @tags backend backend-m04 backend-m17 backend-gun US-013 SIG-01 ITM-04
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-013 1 and 2 for the grapple gun, SIG-01 (docs/grapple-gun.md, "Sound"). AI hear a shot by its ammo's
// audibleFire scaled by the muzzle's AmmoCoef, and scripted sounds not at all (research/tests/ai-hearing). The
// game's config as loaded: the gun's shot plays the sound set agh_snd_gun, whose shaders carry 50 m; the gun
// fits no muzzle device; agh_ammo_hook's audibleFire is below the 6.5 mm round's under the vanilla suppressor,
// as ACE has it where ACE is loaded; and the hook does no harm and makes AI take no cover where it lands. The
// catch and miss sounds carry 50 m and are played by script (agh_fnc_playSound), which no AI hears. p1 fires
// the gun at the open ground with an OPFOR rifleman 30 m behind it, facing away, a wall between them: the miss
// sound plays, and the rifleman's knowledge of p1 stays below 1 and its behaviour SAFE for 5 s.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

["the game's config: the shot carries 50 m, and AI hear it less than a suppressed rifle shot", {
    private _c = ["p1", {
        private _mode = configFile >> "CfgWeapons" >> "agh_gun" >> "agh_single";
        private _set = getArray (_mode >> "StandardSound" >> "soundSetShot");
        private _ranges = [];
        { { _ranges pushBack getNumber (configFile >> "CfgSoundShaders" >> _x >> "range") } forEach getArray (configFile >> "CfgSoundSets" >> _x >> "soundShaders") } forEach _set;
        private _rifle = getNumber (configFile >> "CfgAmmo" >> "B_65x39_Caseless" >> "audibleFire")
            * getNumber (configFile >> "CfgWeapons" >> "muzzle_snds_H" >> "ItemInfo" >> "AmmoCoef" >> "audibleFire");
        [
            _set,
            _ranges,
            compatibleItems ["agh_gun", "MuzzleSlot"],
            getNumber (configFile >> "CfgAmmo" >> "agh_ammo_hook" >> "audibleFire"),
            _rifle,
            getNumber (configFile >> "CfgAmmo" >> "agh_ammo_hook" >> "hit"),
            getNumber (configFile >> "CfgAmmo" >> "agh_ammo_hook" >> "dangerRadiusHit")
        ]
    }] call skd_fnc_on;
    ["sound set, shader ranges, muzzle items, the hook's audibleFire, the suppressed rifle's, hit, dangerRadiusHit", _c] call skd_fnc_evidence;
    _c params ["_set", "_ranges", "_muzzle", "_af", "_rifle", "_hit", "_danger"];
    [_set, "==", ["agh_snd_gun"], "the shot plays the gun's sound set"] call skd_fnc_expect;
    [_ranges, "==", [50], "its sound carries 50 m"] call skd_fnc_expect;
    [_muzzle, "==", [], "the gun fits no muzzle device"] call skd_fnc_expect;
    [_af, "<", _rifle, "AI hear the hook's shot less than a suppressed 6.5 mm shot"] call skd_fnc_expect;
    [[_hit, _danger], "==", [0, -1], "the hook does no harm and makes AI take no cover"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 fires at the open ground with a rifleman 30 m behind: the miss sound plays and the rifleman is not alerted", {
    private _stood = ["p1", _scene, 40] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "the gun is loaded", 10, [_p1]] call skd_fnc_waitUntil;
    private _ai = ["p1", {
        params ["_at"];
        private _g = createGroup [east, true];
        private _ai = _g createUnit ["O_Soldier_F", ASLToAGL _at, [], 0, "CAN_COLLIDE"];
        _ai setPosASL _at;
        _ai setDir 180;
        _g setBehaviour "SAFE";
        _ai disableAI "MOVE";
        _ai disableAI "PATH";
        _ai
    }, [_stood vectorAdd [0, -30, 0]]] call skd_fnc_on;
    [{ deleteVehicle (_this select 0) }, [_ai], "p1"] call skd_fnc_cleanup;
    // A wall 3 m behind p1 hides it from the rifleman, so that what the rifleman knows of p1 is what it heard,
    // as in research/tests/ai-hearing: in the open it sees p1 whatever it hears.
    for "_i" from -2 to 2 do {
        private _w = ["Land_Mil_WallBig_4m_F", [(_stood select 0) + _i * 4, (_stood select 1) - 3, _stood select 2], 0] call skd_fnc_create;
        _w setPosASL [(_stood select 0) + _i * 4, (_stood select 1) - 3, getTerrainHeightASL [(_stood select 0) + _i * 4, (_stood select 1) - 3]];
    };
    ["p1", { behaviour (_this select 0) isEqualTo "SAFE" && { ((_this select 0) knowsAbout (_this select 1)) < 1 } }, "the rifleman is SAFE and does not know of p1", 20, [_ai, _p1]] call skd_fnc_waitUntil;
    private _target = _stood vectorAdd [0, 20, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec", "", "_snd"];
    [_snd apply { _x select 0 }, "==", ["agh_snd_miss"], "the miss sound plays"] call skd_fnc_expect;
    private _alerted = ["p1", { behaviour (_this select 0) isNotEqualTo "SAFE" || { ((_this select 0) knowsAbout (_this select 1)) >= 1 } }, "the rifleman is alerted", 5, [_ai, _p1]] call skd_fnc_tryWaitUntil;
    ["the rifleman's behaviour and knowledge of p1", ["p1", { [behaviour (_this select 0), (_this select 0) knowsAbout (_this select 1)] }, [_ai, _p1]] call skd_fnc_on] call skd_fnc_evidence;
    [_alerted, "==", false, "the rifleman 30 m behind stays SAFE and knows little of p1"] call skd_fnc_expect;
}] call skd_fnc_step;
