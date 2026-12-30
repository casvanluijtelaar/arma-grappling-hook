// @check SIG-01 A hook that hits has no explosion sound and no camera shake: the hooks' ammunition, thrown, the gun's and the 40mm round's, sets none of its grenade parent's
// @tags backend backend-m17 backend-items SIG-01 THR-01 GL-01 US-076
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SIG-01 (docs/thrown-hook.md, "Items"), the user's G7 look at US-076 of 2026-12-19: a hook that hit shook the screen
// as an explosion does. The hook's ammunition agh_ammo_hook, whose child the 40mm round's agh_ammo_40mm is, is a child of the 40mm grenade G_40mm_HE, whose explosion
// sound sets, hit sounds and camera shakes the game plays where it hits and fires. Read on p1, where they play: the
// hook's ammunition has no explosion sound set, no explosion sound effect, no hit sound, and every camera shake at
// power 0, where its parent's shakes are not. Whether a sound plays is not readable by script; the user hears it.

{
private _r = ["p1", {
    private _a = configFile >> "CfgAmmo" >> (_this select 0);
    private _p = configFile >> "CfgAmmo" >> "G_40mm_HE";
    [
        getArray (_a >> "SoundSetExplosion"),
        getText (_a >> "explosionSoundEffect"),
        getArray (_a >> "multiSoundHit"),
        (getArray (_a >> "soundHit")) param [0, ""],
        ["CamShakeExplode", "CamShakeHit", "CamShakeFire", "CamShakePlayerFire"] apply { getNumber (_a >> _x >> "power") },
        ["CamShakeExplode", "CamShakeHit"] apply { getNumber (_p >> _x >> "power") }
    ]
}, [_x]] call skd_fnc_on;
[_x + ": the explosion sound sets, explosion effect, hit sounds, first hit sound, camera shake powers; its parent's explode and hit shakes", _r] call skd_fnc_evidence;
[_x + " plays no explosion and shakes no camera", {
    [_r select 0, "==", [], "no explosion sound set"] call skd_fnc_expect;
    [_r select 1, "==", "", "no explosion sound effect"] call skd_fnc_expect;
    [_r select 2, "==", [], "no hit sounds"] call skd_fnc_expect;
    [_r select 3, "==", "", "the hit sound is silent"] call skd_fnc_expect;
    [_r select 4, "==", [0, 0, 0, 0], "every camera shake has power 0"] call skd_fnc_expect;
    [(_r select 5) findIf { _x > 0 }, ">=", 0, "its parent's shakes are not 0, so the hook's own entries are what hold"] call skd_fnc_expect;
}] call skd_fnc_step;
} forEach ["agh_ammo_hook", "agh_ammo_40mm"];
