// @check SPK-10 The user sees a throw, a miss on a roof, a held rope swinging and settling, and compares them with the prototype at the same settings
// @tags backend backend-m17 G7 SPK-10 ROPE-09 ROPE-11
// @setups sp-cba
// @timeout 900

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-10's look (plan/implementation-plan.md, section 4, "Pass", the last bar). Builds the scene of
// skd_lib_backend_rope with the long rope up on the stack, gives the user both thrown hooks and the grapple
// gun with a thrown hook in it, stands them at the foot of the face and hands over. Holding back at the
// rope's end on foot is not built (SPK-10 step 4), so it is not in this look. Run it alone with the user at
// the machine, with the prototype open beside it (`npm start` in prototypes/rope/):
// `shakedown run --setup sp-cba backend/g7/SPK-10-rope-physics`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
// The rope's physics is off in the build until the user settles SPK-10's fallbacks; this check turns it on
// on every machine and off again however it ends.
{
    [_x, { agh_physLive = true; true }] call skd_fnc_on;
    [{ agh_physLive = false }, [], _x] call skd_fnc_cleanup;
} forEach (call skd_fnc_machines);
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
[{ { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;

["the user stands at the foot of the face with both thrown hooks and the gun", {
    ["p1", (_scene get "belowA") vectorAdd [0, -8, 0], 0] call skd_fnc_place;
    ["p1", {
        params ["_u"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        { _u addMagazine _x } forEach ["agh_hook_short", "agh_hook_long", "agh_hook_short", "agh_hook_long"];
        _u addWeapon "agh_gun";
        _u removeHandgunItem "agh_gun_hook";
        _u addWeaponItem ["agh_gun", ["agh_hook_short", 1], true];
        true
    }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["p1", [
    "The rope now runs on the prototype's physics (SPK-09) in the game. Open the prototype beside it: npm start in prototypes/rope/.",
    "Throw a hook (G) onto the top of the container stack in front of you, and one short of it so it misses; watch the rope trail from the hook in the air and fall.",
    "Throw one onto the flat top of the stack away from the edge: it misses, and its rope should lie on the top and hang over the edge it crosses.",
    "Fire the gun (it holds a thrown hook) at the stack's top.",
    "Get on the long rope that hangs on the face (scroll menu), climb, slide, walk along the wall, push off, hold still and let go: the rope below you should swing and settle within 5 s.",
    "Say whether the throw, the miss and the held rope feel as the prototype does at the same settings. The frame rate may drop: the spike measured the cost over the bar."
]] call skd_fnc_handOver;
