// @check US-050 The user hangs on a rope whose anchor is deleted, falls, and picks up its hook at the foot of the face
// @tags backend backend-m03 G7 US-050 ROPE-07
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M03's G7, a broken rope (plan/milestones/m03.md; docs/milestones/m03.md, "G7"). p1 places the long rope
// A, gets on from the foot of the face and climbs 3 m up. A scroll-menu entry of this check's own, "Test:
// break the rope", deletes the anchor as the engine or a mission script might. The user then falls, the
// rope is gone, and the hook lies at the foot of the face for the user to take with the game's "Take" or
// the inventory. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-050-a-broken-ropes-hook`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
[{ { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;

["p1 gets on from the foot of the face and climbs 3 m up", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope", 10] call skd_fnc_waitUntil;
    ["p1", { [player, "up", 3] call (call skd_lib_backend_rope get "climb"); true }, [], 30] call skd_fnc_on;
    ["p1", { player addAction ["Test: break the rope", { deleteVehicle (_this select 3) }, _this select 0, 0]; true }, [_a]] call skd_fnc_on;
}] call skd_fnc_step;

["p1", [
    "You hang 3 m up a rope on the face of a container stack.",
    "Choose Test: break the rope in the scroll menu: the anchor is deleted, as the game or a mission might.",
    "You fall as on a let go, and the rope is gone from the face.",
    "The hook falls from the lip and lies at the foot of the face. Take it with the game's Take in the scroll menu, or from the ground in the inventory.",
    "Say whether the placed hook (30 m) is then in your inventory, and whether Place hook (30 m) is offered on top of the stack (the stack's top is 18 m up; Shakedown can put you there if asked)."
]] call skd_fnc_handOver;
