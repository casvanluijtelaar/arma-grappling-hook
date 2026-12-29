// @check US-069 The user throws, fires and climbs ropes over a house with a balcony, a ledge, a pitched roof, a parapet, a staircase, a wall, a rock and a hotel, and tries what the climb lost its checks for
// @tags G7 G7-m14
// @setups sp-cba sp-altis-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The user's early look at M14 (plan/milestones/m14.md, "The order of the build", step 4): a street on VR, 45 m long, with
// all M14 lays a rope over on its two sides, three ropes up from the start, and a crate with more hooks. The user plays
// with their own keys. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-069-ropes-over-a-street`. With `--setup sp-altis-cba` the same street stands
// 36 km from the corner of a large map, for the look there (ROPE-10).

call skd_lib_backend_rope;
call skd_lib_backend_lay;
call skd_lib_backend_weapons;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
([[1200, 2580], [26800, 24580]] select (worldName == "Altis")) params ["_mx", "_my"];
private _z = getTerrainHeightASL [_mx, _my];
private _ropes = [];

["a street with a house, a ledge and a stone house to the north, a headquarters, a wall and a rock to the south", {
    private _north = [[["Land_i_House_Big_02_V1_F", "house"], ["Land_Cargo20_military_green_F", "ledge"], ["Land_i_Stone_HouseBig_V1_F", "stone house"]], _my + 20, _mx, 7] call (bk_lay get "row");
    private _south = [[["Land_Cargo_HQ_V1_F", "headquarters"], ["Land_Mil_WallBig_4m_F", "wall"], ["Land_BluntRock_wallH", "rock"]], _my - 22, _mx, 10] call (bk_lay get "row");
    // Two more lengths of wall, and two containers on the first, set back 1.6 m.
    private _wall = (_south select 1) select 0;
    {
        private _w = ["Land_Mil_WallBig_4m_F", (getPosASL _wall) vectorAdd [_x, 0, 0], 0] call skd_fnc_create;
        _w enableSimulationGlobal false;
        _w setPosASL ((getPosASL _wall) vectorAdd [_x, 0, 0]);
    } forEach [-4, 4];
    private _box = (_north select 1) select 0;
    for "_i" from 1 to 2 do {
        private _c = ["Land_Cargo20_military_green_F", (getPosASL _box) vectorAdd [0, 1.6, _i * 2.59], 0] call skd_fnc_create;
        _c enableSimulationGlobal false;
        _c setPosASL ((getPosASL _box) vectorAdd [0, 1.6, _i * 2.59]);
    };
    // What holds no hook, at the end of the street.
    ["B_MRAP_01_F", [_mx - 6, _my - 3, _z], 0] call skd_fnc_create;
    ["Land_New_WiredFence_5m_F", [_mx - 6, _my + 6, _z], 90] call skd_fnc_create;
    // A building with floors to walk through, on its own behind the headquarters.
    private _hotel = ["Land_Hotel_01_F", [_mx - 5, _my - 90, _z], 0] call skd_fnc_create;
    _hotel enableSimulationGlobal false;
    _hotel setPosASL [_mx - 5, _my - 90, getTerrainHeightASL [_mx - 5, _my - 90]];
    private _crate = ["B_supplyCrate_F", [_mx + 7, _my - 3, _z], 0] call skd_fnc_create;
    clearItemCargoGlobal _crate;
    clearMagazineCargoGlobal _crate;
    clearWeaponCargoGlobal _crate;
    clearBackpackCargoGlobal _crate;
    { _crate addMagazineCargoGlobal [_x, 8] } forEach ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"];
    { _crate addItemCargoGlobal [_x, 4] } forEach ["agh_placed_short", "agh_placed_long"];
    ["where each stands", (_north + _south) apply { [_x select 2, getPosASL (_x select 0)] }] call skd_fnc_evidence;

    // Three hooks thrown from the street: onto the roof's lip above the house's balcony, which is left of its middle, onto the top of the
    // containers over their ledge, and over the wall.
    private _throw = {
        params ["_from", "_aim"];
        _ropes pushBack ((([[[_from, [_from, _aim, true] call (bk_lay get "fly")]], 0, _p1] call (bk_lay get "land")) select 0) get "anchor");
    };
    private _mid = (getPosASL ((_north select 0) select 0)) select 0;
    private _lips = ([(_north select 0) select 0] call (bk_lay get "lips")) select { ((_x select 1) select 1) < -0.5 && { ((_x select 0) select 2) > _z + 6 } };
    private _house = (_lips select 0) select 0;
    _house set [0, _mid - 1.5];
    [[_house select 0, (_house select 1) - 13, _z + 1.6], _house vectorAdd [0, 0.5, 0]] call _throw;
    private _top = (getPosASL _box) vectorAdd [0, 1.6, 7.81];
    private _face = [(_top vectorAdd [0, -10, -0.4]), (_top vectorAdd [0, 0, -0.4])] call (bk_lay get "ray");
    private _y = (_face select 0) select 1;
    private _lip = ([[_top select 0, _y + 0.05, _z + 20], [_top select 0, _y + 0.05, _z]] call (bk_lay get "ray")) select 0;
    [[_lip select 0, _y - 12, _z + 1.6], [_lip select 0, _y + 0.5, _lip select 2]] call _throw;
    private _w = getPosASL _wall;
    [[_w select 0, _my - 12, _z + 1.6], [_w select 0, (_w select 1) - 5, _z]] call _throw;
    ["the three ropes: corners, parts", _ropes apply { [_x getVariable "agh_corners", _x getVariable "agh_parts"] }] call skd_fnc_evidence;
    { [count (_x getVariable "agh_parts"), "==", 2, "each rope has two parts to climb"] call skd_fnc_expect } forEach _ropes;
    ["p1", { (_this findIf { isNil { _x getVariable "agh_ropeDrawn" } }) < 0 }, "p1 draws the three ropes", 20, _ropes] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 with a rifle, the grapple gun loaded, a pistol in the backpack, and hooks", {
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "g7Kit");
        [_u] call (call skd_lib_backend_weapons get "kit");
        private _armed = [_u, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm");
        // Room for the ropes the user takes back, and a load that slows the climb by hand little (CLB-04).
        for "_i" from 1 to 5 do { _u removeMagazine "30Rnd_65x39_caseless_mag" };
        { _u addMagazines _x } forEach [["agh_gunhook_long", 1], ["agh_gunhook_short", 1], ["agh_hook_long", 2], ["agh_hook_short", 1]];
        (backpackContainer _u) addWeaponCargoGlobal ["hgun_P07_F", 1];
        _armed
    }, [_p1], 40] call skd_fnc_on;
    ["p1", { ["agh_gunhook_long", "agh_gunhook_short", "agh_hook_long", "agh_hook_short"] apply { private _m = _x; { (_x select 0) == _m } count magazinesAmmoFull (_this select 0) } }, "==", [2, 1, 2, 1], "p1 carries the hooks the text promises, one of them in the gun", 10, [_p1]] call skd_fnc_expectOn;
    ["p1", { [handgunWeapon (_this select 0), primaryWeapon (_this select 0), "hgun_P07_F" in (getWeaponCargo backpackContainer (_this select 0) select 0), (handgunMagazine (_this select 0)) param [0, ""], load (_this select 0) < 0.9] }, "==", ["agh_gun", "arifle_MX_ACO_pointer_F", true, "agh_gunhook_long", true], "the gun loaded, the rifle, the pistol in the backpack", 10, [_p1]] call skd_fnc_expectOn;
    ["p1", [_mx + 7, _my - 6, _z], 0] call skd_fnc_place;
}] call skd_fnc_step;

["p1", [
    "You stand in a street. In front of you: a house with a balcony, three containers with a ledge half way up, and a stone house with a pitched roof. Behind you: a headquarters with a parapet and a staircase, a wall and a rock, and behind the headquarters a hotel. To your left: a car and a fence. Ropes already hang on the house, the containers and the wall. The crate beside you holds more hooks.",
    "Containers: get on at the ground and climb. You stop at the ledge. Climb over: you stand on the ledge and are off the rope. Face the wall, get on, climb to the top and climb over. Then go down again: face the drop to get on from an edge, and slide to try that too.",
    "House: do the same from the ground up over the balcony to the roof.",
    "Wall: climb up, climb over, and get on the other side by facing it. Whether you can stand on the thin top is up to the game. Standing at the foot, you never get on the side behind the wall.",
    "Headquarters: throw a hook over the staircase at its side, climb, and climb over the handrail onto the steps. Get on again from the steps.",
    "Hotel: walk in and up its floors. Throw a hook onto its roof or a balcony, and get on the rope from the ground and from the balconies it passes: over the railing, not through a wall or a closed window.",
    "Throw a hook at the pitched roof, the parapet, a window sill and the rock, right over the house, and at open ground. Hit a wall just below its edge too. The hook makes one metal sound. Near an edge it holds on. Else it falls and lies there. Its rope then lies over what is under it, and goes through no wall, roof or rock.",
    "Hit the car and the fence: they hold no hook. It falls to the ground.",
    "Fire the grapple gun at a roof edge, get on with it in hand and climb: its motor pulls you up. Switch to the rifle: you climb by hand.",
    "On a rope push off, walk the wall both ways and let go of the key: you swing back and come to rest. Put a rope on the roof edge to the right of the balcony, and walk or swing from it onto the balcony: you stand on it, off the rope. Aim, fire and reload the rifle on the rope. For the pistol, swap it with the grapple gun from your backpack and try the same.",
    "Take the placed hooks from the crate. Place one with the scroll menu from the edge above the balcony: its rope hangs straight down and ends on the balcony, not over it. Place one on the rock: it goes on down over what you cannot stand on. Take ropes back with the scroll menu too, from the hook, the middle and the end.",
    "Say what looks or feels wrong, and where: a rope in a wall, a jump, a stop where there is no edge, a wait for a rope that is too long."
]] call skd_fnc_handOver;
