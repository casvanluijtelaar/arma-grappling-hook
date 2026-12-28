// @check SPK-07 The user looks at ropes laid over a roof, a balcony, a parapet, a pitched roof, a wall, a container, two towers and a rock, and throws hooks that leave one
// @tags G7 G7-m14
// @setups sp-cba sp-altis-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The look of SPK-07 (plan/implementation-plan.md, section 4) and the first of M14's G7: the scene is backend_lay's
// "look", which backend/spk/SPK-07-look-scene shows builds. The laid rope is on (agh_lay_live), so every hook the user
// throws leaves one, which can be retrieved from anywhere along it and not climbed.
// Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/SPK-07-ropes-over-the-targets`, and with `--setup sp-altis-cba` for the same row
// 36 km from the corner of a large map, where the engine holds a position to 2 mm.

call skd_lib_backend_lay;
["the targets in a row, each with ropes laid over it", {
    (call (bk_lay get "look")) params ["_objs", "_landings"];
    [{ isNull (_x getOrDefault ["anchor", objNull]) } count _landings, "==", 0, "every landing left a rope"] call skd_fnc_expect;
    private _at = getPosASL (_objs select 0 select 0);
    ["p1", [(_at select 0), (_at select 1) - 18, getTerrainHeightASL _at], 0] call skd_fnc_place;
    private _u = ["p1"] call skd_fnc_player;
    ["p1", {
        params ["_u"];
        // A light kit and a Bergen, which holds seven long hooks, so one taken back fits in.
        removeAllWeapons _u;
        removeVest _u;
        { _u removeItemFromUniform _x } forEach uniformItems _u;
        removeBackpackGlobal _u;
        _u addBackpackGlobal "B_Bergen_mcamo_F";
        _u removeMagazines "agh_hook_long";
        _u addMagazines ["agh_hook_long", 6];
        true
    }, [_u]] call skd_fnc_on;
    // magazinesAmmoFull, as magazines leaves out the thrown hook the game holds ready in its Throw muzzle.
    ["p1", { ({ (_x select 0) == "agh_hook_long" } count magazinesAmmoFull (_this select 0)) == 6 }, "p1 carries the six long hooks the text promises", 10, [_u]] call skd_fnc_waitUntil;
    ["p1's load, a share of the most a soldier carries", ["p1", { load (_this select 0) }, [_u]] call skd_fnc_on] call skd_fnc_evidence;
}] call skd_fnc_step;
["p1", [
    "Nine targets stand in a row to your right: a shop with a flat roof, a house with a balcony, a headquarters with a parapet, a pitched stone house, a compound wall, a cargo tower, a container, a patrol tower on legs and a rock. Each has up to three ropes, laid by the mod for a hook that landed there.",
    "1. Walk along the row and round each target. Look at every rope: it lies on roofs, balconies and ground and hangs straight down from edges, as a rope would that was thrown there and pulled tight.",
    "2. Look for a rope that goes through a wall, a roof, a floor or a rock, that hangs in the air where it should lie on something, or that bends where nothing is under it.",
    "3. Look at the hooks: one caught lies over the edge it holds on to, one that missed lies on the ground or roof with its rope leading off over what is between.",
    "4. You carry six long hooks in a backpack, and no rifle or vest. Select the hook with the game's throwable selection (default G) and throw it at anything here: at a roof's edge, under a balcony, over the wall and right over a house. A second or so after your hook lies still, its rope is laid. Judge how long that takes and whether the rope lies where you threw it. The loose rope that flies with the hook goes as the laid one shows.",
    "5. These ropes cannot be climbed yet. Take one back with Retrieve rope in the scroll menu, from its hook, its middle and its end. Tell the round what you see, and which target and rope it is at."
]] call skd_fnc_handOver;
