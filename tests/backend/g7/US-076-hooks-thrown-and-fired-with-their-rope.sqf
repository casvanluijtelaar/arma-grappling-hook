// @check US-076 The user throws and fires hooks and judges the loose rope in flight, the catch, the misses on the ground, at a wall and on a roof, and the bare hook in flight, on the lip and lying
// @tags G7 G7-m17
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's G7 (plan/milestones/m17.md, "Exit criteria"), the hooks' part: the stack of containers, and 12 m east of
// it a single container, a low flat roof. p1 stands 10 m south of the stack with three short and three long hooks
// and the grapple gun, empty, in the handgun slot. The user throws and fires and looks. Run it alone with the user
// at the machine: `shakedown run --setup sp-cba backend/g7/US-076-hooks-thrown-and-fired-with-their-rope`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["a low roof beside the stack, and p1 with hooks and the gun, empty", {
    private _ground = _scene get "ground";
    private _roof = ["Land_Cargo20_military_green_F", [1012, 1040, _ground], 0] call skd_fnc_create;
    _roof enableSimulationGlobal false;
    ["p1", [1003, 1030, _ground], 0] call skd_fnc_place;
    ["p1", {
        params ["_u"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        { _u addMagazines [_x, 3] } forEach ["agh_hook_short", "agh_hook_long"];
        _u addWeapon "agh_gun";
        _u removeHandgunItem (handgunMagazine _u param [0, ""]);
        true
    }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["p1", [
    "The stack of containers is ahead of you, 18 m high; a single container, a low flat roof, stands to its right. You carry three short (15 m) and three long (30 m) hooks and the grapple gun, empty, in your handgun slot.",
    "1. Throw a short hook at the wall of the single container: the hook flies as the bare hook, point first, with a rope behind it along its path that comes down behind it. It hits the wall, falls and lies flat with its rope. Does the rope look thrown?",
    "2. Take the hook back with Take: the hook and its rope go together.",
    "3. Throw a long hook onto the single container's roof so it lands short of the far edge and misses: the hook lies on the roof, and its rope runs back over the roof's edge and down beside it.",
    "4. Throw a long hook so it catches the edge of that roof: the rope on the edge takes the loose rope's place with no gap and no double, and the bare hook sits on the lip, its prongs over the edge and its rope going down the face.",
    "5. Throw a short hook at open ground far beyond 15 m: the rope runs out at its length, the hook falls there and lies flat with its rope, and the rest of the rope is not left coiled where you threw from.",
    "6. Load a long hook into the gun: drag it onto the gun in the inventory, and once with the reload key after a shot. The gun's weapon info shows Grappling hook (30 m); a short hook runs out of rope at 15 m and falls. Fire it at the open ground, then at the stack's top edge, and at the roof's: the same bare hook and rope at the gun's speed.",
    "7. Retrieve a rope the gun put up and load the hook you get back into the gun.",
    "8. Tell the round what you see, the frame rate while a rope flies included."
]] call skd_fnc_handOver;
