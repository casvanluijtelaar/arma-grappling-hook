// @check US-002 The user throws and places one hook, hangs 100 m of rope from a tower with the grapple gun, fires the 40mm round from two launchers over a marked range, looks at a rope on a low wall and round a corner, and opens an Arsenal
// @tags G7 G7-m07
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The user's look at M07 (plan/milestones/m07.md, exit criteria, "G7"): on VR a tower, a marked range for the 40mm round,
// a low wall with a rope of 100 m over it, most of it in its coil, a container stack with a rope at its corner, a crate and
// an Arsenal box. The street of US-069 is M14's look at how a rope lies over buildings and has none of these but its wall.
// The user plays with their own keys. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-002-four-hooks-to-carry`.

call skd_lib_backend_rope;
call skd_lib_backend_lay;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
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

["a tower to the north, a stack and a low wall beside it, and a marked range to the south", {
    ["Land_MultistoryBuilding_01_F", [_mx, _my + 60, _z]] call _still;
    { ["Land_Cargo20_military_green_F", [_mx + 25, _my + 15, _z + _x * 2.59]] call _still } forEach [0, 1];
    ["Land_CncBarrierMedium4_F", [_mx - 20, _my + 12, _z]] call _still;
    // The range: a cone each 10 m and a barrel at 50 m, each with its distance over it on p1's screen.
    private _marks = [];
    for "_d" from 10 to 100 step 10 do {
        private _o = [["RoadCone_F", "Land_BarrelEmpty_F"] select (_d == 50), [_mx, _my - 10 - _d, _z]] call _still;
        _marks pushBack [_o, format ["%1 m", _d]];
    };
    ["Land_Cargo20_military_green_F", [_mx + 8, _my - 50, _z]] call _still;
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
    { _crate addMagazineCargoGlobal [_x, 8] } forEach ["agh_hook_short", "agh_hook_long", "agh_gunhook_long", "agh_40mm"];
    { _crate addWeaponCargoGlobal [_x, 1] } forEach ["arifle_Katiba_GL_F", "arifle_MX_GL_F"];
    private _arsenal = ["B_supplyCrate_F", [_mx - 4, _my + 2, _z], 0] call skd_fnc_create;
    ["p1", { ["AmmoboxInit", [_this select 0, true]] spawn BIS_fnc_arsenal; true }, [_arsenal]] call skd_fnc_on;

    // Two ropes of 100 m to look at up close: over the low wall, and from the stack's lip by its corner.
    private _ropes = [
        [[_mx - 20, _my + 2, _z + 1.6], [_mx - 20, _my + 15, _z]],
        [[_mx + 28, _my + 2, _z + 1.6], [_mx + 27.7, _my + 14.4, _z + 5.18]]
    ] apply {
        _x params ["_from", "_aim"];
        ((([[[_from, [_from, _aim, true] call (bk_lay get "fly")]], 0, _p1, "agh_gunhook_long"] call (bk_lay get "land")) select 0) get "anchor")
    };
    [(_ropes select 0) getVariable "agh_corners" findIf { abs ((_x select 2) - _z - 1) < 0.6 }, ">=", 0, "the first rope lies over a wall about 1 m high"] call skd_fnc_expect;
    ["the two ropes: length, corners", _ropes apply { [_x getVariable "agh_length", _x getVariable "agh_corners"] }] call skd_fnc_evidence;
    ["p1", { (_this findIf { isNil { _x getVariable "agh_ropeDrawn" } }) < 0 }, "p1 draws both", 20, _ropes] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 with the MX 3GL loaded with the round, the grapple gun loaded, and a hook of each length", {
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "g7Kit");
        private _gun = [_u, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm");
        private _gl = [_u, "arifle_MX_GL_F", "GL_3GL_F"] call (call skd_lib_backend_gun get "armLauncher");
        { _u addMagazine _x } forEach ["agh_hook_short", "agh_hook_long", "agh_40mm"];
        [_gun, _gl]
    }, [_p1], 60] call skd_fnc_on params ["_gun", "_gl"];
    [[_gun, _gl], "==", [true, true], "both are loaded"] call skd_fnc_expect;
    ["p1", { ["agh_hook_short", "agh_hook_long", "agh_40mm"] apply { private _m = _x; { _x == _m } count magazines (_this select 0) } }, "==", [1, 1, 1], "p1 carries what the text promises", 10, [_p1]] call skd_fnc_expectOn;
    ["p1", [_mx, _my, _z], 0] call skd_fnc_place;
}] call skd_fnc_step;

["p1", [
    "In front of you a tower, to its right two stacked containers, to the left a low wall. Behind you a range with a cone each 10 m and a barrel at 50 m. The crate on your right holds all four hooks and two rifles with launchers. The box on your left is an Arsenal.",
    "One hook: throw the 15 m hook onto the containers, climb up, take the rope back, and place the same hook at the edge with the scroll menu to go down.",
    "Grapple gun: walk to about 30 m from the tower and fire at the edge of its roof, 40 m up. Is the 100 m of rope right? Climb it by motor, let go at the ground, take the rope back: you get the round back.",
    "40 mm round: turn round and fire the MX's launcher down the range at 45 degrees. It lands at about 50 m. Aim with the launcher's sight at a cone and see how far off it lands. Do the same with the Katiba from the crate. Is that good enough, or must the sight be right?",
    "Fire a round at the container beside the 50 m barrel, see its rope, and take it back.",
    "Up close: the rope over the low wall with its coil, and the one at the containers' corner. Walk round them. Is the braid right, are there joints or gaps?",
    "Arsenal: find the two hooks under the throwables, the round of the gun with the gun in hand, and the 40 mm round with a launcher. Are there four and no more? Look at names, weights and pictures.",
    "Say what looks or feels wrong, and where."
]] call skd_fnc_handOver;
