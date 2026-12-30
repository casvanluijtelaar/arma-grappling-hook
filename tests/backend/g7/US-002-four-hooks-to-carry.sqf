// @check US-002 The user fires the 40mm round from two launchers over a marked range, by their own weapon key and right after a load, and sees "Place hook" come and go at an edge
// @tags G7 G7-m07
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The user's look at the two points of M07 (plan/milestones/m07.md, exit criteria, "G7"; docs/milestones/m07.md, "The
// user's look"): on VR a marked range for the 40mm round, two stacked containers, a low wall and a crate with both rifles.
// No other scene has the range. It makes few objects and loads no Arsenal, so the game's clock runs on as it starts.
// The user plays with their own keys. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-002-four-hooks-to-carry`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _mx = 1200;
private _my = 2500;
private _z = getTerrainHeightASL [_mx, _my];
private _still = {
    params ["_class", "_pos", ["_dir", 0]];
    private _o = [_class, _pos, _dir] call skd_fnc_create;
    _o enableSimulationGlobal false;
    _o setPosASL _pos;
    _o
};

["two containers and a low wall to the north, and a marked range to the south", {
    { ["Land_Cargo20_military_green_F", [_mx + 6, _my + 15, _z + _x * 2.59]] call _still } forEach [0, 1];
    ["Land_CncBarrierMedium4_F", [_mx - 8, _my + 12, _z]] call _still;
    ["Land_Cargo20_military_green_F", [_mx + 8, _my - 50, _z]] call _still;
    // The range: a cone each 10 m and a barrel at 50 m, each with its distance over it on p1's screen.
    private _marks = [];
    for "_d" from 10 to 60 step 10 do {
        private _o = [["RoadCone_F", "Land_BarrelEmpty_F"] select (_d == 50), [_mx, _my - _d, _z]] call _still;
        _marks pushBack [_o, format ["%1 m", _d]];
    };
    ["p1", { (_this findIf { isNull (_x select 0) }) < 0 }, "p1 has the range", 30, _marks] call skd_fnc_waitUntil;
    ["p1", {
        bk_marks = _this;
        bk_marksEh = addMissionEventHandler ["Draw3D", {
            { drawIcon3D ["", [1, 1, 1, 1], (_x select 0) modelToWorldVisual [0, 0, 1.2], 0, 0, 0, _x select 1, 2, 0.04] } forEach bk_marks;
        }];
        true
    }, _marks] call skd_fnc_on;
    [{ removeMissionEventHandler ["Draw3D", missionNamespace getVariable ["bk_marksEh", -1]] }, [], "p1"] call skd_fnc_cleanup;

    private _crate = ["B_supplyCrate_F", [_mx + 4, _my + 2, _z], 0] call skd_fnc_create;
    clearItemCargoGlobal _crate;
    clearMagazineCargoGlobal _crate;
    clearWeaponCargoGlobal _crate;
    clearBackpackCargoGlobal _crate;
    { _crate addMagazineCargoGlobal [_x, 8] } forEach ["agh_hook_short", "agh_hook_long", "agh_40mm", "1Rnd_HE_Grenade_shell"];
    _crate addWeaponCargoGlobal ["arifle_Katiba_GL_F", 1];
}] call skd_fnc_step;

["p1 with the MX 3GL loaded with the round, two more, and a hook of each length", {
    [["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "g7Kit");
        private _gl = [_u, "arifle_MX_GL_F", "GL_3GL_F"] call (call skd_lib_backend_gun get "armLauncher");
        { _u addMagazine _x } forEach ["agh_hook_short", "agh_hook_long", "agh_40mm", "agh_40mm"];
        // The rifle in hand and not its launcher, so the first press of the weapon key goes to it.
        _u selectWeapon ["arifle_MX_GL_F", "arifle_MX_GL_F", "Single"];
        _gl
    }, [_p1], 60] call skd_fnc_on, "==", true, "the launcher is loaded"] call skd_fnc_expect;
    ["p1", { ["agh_hook_short", "agh_hook_long", "agh_40mm"] apply { private _m = _x; { _x == _m } count magazines (_this select 0) } }, "==", [1, 1, 2], "p1 carries what the text promises", 10, [_p1]] call skd_fnc_expectOn;
    ["p1", [_mx, _my, _z], 180] call skd_fnc_place;
}] call skd_fnc_step;

["p1", [
    "In front of you a range with a cone each 10 m and a barrel at 50 m. Behind you two stacked containers and a low wall. The crate holds the Katiba with its launcher, more rounds and hooks, and the game's own grenades to compare. You carry the MX with its launcher loaded, two more rounds, and a hook of 15 m and of 30 m.",
    "Press F: does it go from the rifle to the launcher with the round in it, as it does with the game's grenade?",
    "Fire it at 45 degrees. Is it the launcher that fires, with its own sound and kick, and no throw? Does it land at about 50 m, where you aimed?",
    "Load the next round and fire the very moment you can. Does it still go where you aim?",
    "Do the same with the Katiba from the crate.",
    "The sight: with the mark of 400 m aim at the cone of 40 m, and with the mark of 200 m a little short of the cone of 20 m. Does the round come down there? Is that good enough to aim by?",
    "Place hook: open the scroll menu here on the open ground. It must not be there, nor at the low wall, which is no drop to hang a rope from. Throw a hook onto the containers and climb up. Does it come when you reach an edge, soon enough, and go when you walk away? Does it come where you would not expect it, or stay away where you would?",
    "Say what looks or feels wrong, and where."
]] call skd_fnc_handOver;
