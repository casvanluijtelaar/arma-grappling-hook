// @check US-076 The user throws and fires hooks and judges the game's loose rope in flight, the catch, the misses on the ground, at a wall and on a roof, and the bare hook in flight, on the lip and lying
// @tags G7 G7-m17
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's G7 (plan/milestones/m17.md, "Exit criteria"), the hooks' part: the stack of containers, and 12 m east of
// it a single container, a low flat roof. p1 stands 10 m south of the stack with two short and two long hooks
// to throw, two short and two long gun hooks, and the grapple gun, empty, in the handgun slot. The user throws and fires and looks. Run it alone with the user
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
        // A light kit: no rifle, no vest and nothing in the uniform, so p1 has room to take back what they throw and fire
        // (the user's look of 2026-12-21, where the rifleman's kit and a Bergen put p1 at 101 % of the most a soldier
        // carries, and the game offered no Take for a hook that did not fit). A Bergen, as the eight hooks weigh 404 and
        // an assault pack holds 160; no other hook left from an earlier run.
        removeAllWeapons _u;
        removeVest _u;
        { _u removeItemFromUniform _x } forEach uniformItems _u;
        removeBackpackGlobal _u;
        _u addBackpackGlobal "B_Bergen_mcamo_F";
        { _u removeMagazines _x } forEach ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"];
        _u addWeapon "agh_gun";
        _u removeHandgunItem (handgunMagazine _u param [0, ""]);
        // Into the backpack's cargo, which loads nothing into the empty gun.
        (backpackContainer _u) addMagazineCargoGlobal ["agh_gunhook_short", 2];
        (backpackContainer _u) addMagazineCargoGlobal ["agh_gunhook_long", 2];
        { _u addMagazines [_x, 2] } forEach ["agh_hook_short", "agh_hook_long"];
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", {
        params ["_u"];
        // magazinesAmmoFull, as magazines leaves out the thrown hook the game holds ready in its Throw muzzle.
        private _all = (magazinesAmmoFull _u) apply { _x select 0 };
        handgunWeapon _u isEqualTo "agh_gun" && { (_u ammo "agh_gun") == 0 }
            && { ({ _x == "agh_hook_short" } count _all) == 2 } && { ({ _x == "agh_hook_long" } count _all) == 2 }
            && { ({ _x == "agh_gunhook_short" } count _all) == 2 } && { ({ _x == "agh_gunhook_long" } count _all) == 2 }
    }, "p1 carries the empty gun, two of each thrown hook and two of each gun hook", 10, [_p1]] call skd_fnc_waitUntil;
    private _load = ["p1", { load (_this select 0) }, [_p1]] call skd_fnc_on;
    ["p1's load, a share of the most a soldier carries", _load] call skd_fnc_evidence;
    [_load, "<", 0.75, "p1 carries a light kit"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1", [
    "The stack of containers is ahead of you, 18 m high; a single container, a low flat roof, stands to its right. You carry a light kit: two short (15 m) and two long (30 m) hooks to throw, two short and two long gun hooks, and the grapple gun, empty, in your handgun slot, and no rifle or vest, so what you throw or fire fits back in when you take it. A hook that does not fit in your inventory is one the game offers no Take for.",
    "1. Throw a short hook at the wall of the single container: the hook flies as the bare hook, point first, trailing the game's own rope, which swings and falls behind it by the game's physics. It hits the wall, falls and lies flat, the rope tied at its eye lying where the game drops it. Does the rope look thrown?",
    "2. Take the hook back with Take: the hook and its rope go together.",
    "3. Throw a long hook onto the single container's roof so it lands short of the far edge and misses: the hook lies on the roof with its rope. The game's rope meets the ground, not buildings, so its free part may hang through the roof to the ground: judge whether that is acceptable for a loose rope.",
    "4. Throw a long hook so it catches the edge of that roof: the climbing rope on the edge takes the loose rope's place, and the bare hook sits on the lip, its prongs over the edge and its rope going down the face.",
    "5. Throw a short hook at open ground as far as you can: it leaves at the launch speed setting, 14 m/s, and thrown at 45 degrees comes down about 20 m away; it flies its whole throw, the rope does not stop it, and it lies flat where it comes down with all its rope, nothing left where you threw from. Before you take it, stand at the hook, then along its rope, then at the rope's free end, and at each press the inventory key and open the scroll menu: the inventory shows the hook's own holder or the empty ground, never the rope or something without a name, and the scroll menu offers Take for the hook and nothing for the rope. Then take it back with Take.",
    "6. Cycle your throwables: they show only the hooks to throw, never a gun hook. Load a long gun hook into the gun: drag it onto the gun in the inventory, and once with the reload key after a shot. The gun's weapon info shows Grapple gun hook (30 m); a gun hook fired at nothing flies on at the gun's launch speed, 31.3 m/s, until it comes down, about 100 m away when fired at 45 degrees, and lies there with its rope. Fire it at the open ground, then at the stack's top edge, and at the roof's: the pistol's shot with no throw, the hook leaving at once with the same bare hook and game rope as a throw, at the gun's speed. A catch hangs the rope from the lip as a throw's does, and you are tied to nothing: walk to it and get on. The gun hooks' pictures in the inventory show a bare hook with a tail of rope.",
    "7. Retrieve a rope the gun put up, and pick up a gun hook that missed: each gives back a gun hook, which you load into the gun.",
    "8. Tell the round what you see, the frame rate while a rope flies included."
]] call skd_fnc_handOver;
