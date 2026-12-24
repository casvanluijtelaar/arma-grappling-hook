// @check US-076 The user, at a second client on a dedicated server, watches another player's hooks fly with their rope, catch, and lie with it after a miss
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's look with a second player, carried to M06 (DEF-07; plan/milestones/m17.md, "What only more machines show";
// US-076 criterion 4, ROPE-11, C18): a second player who watches a hook fly with its rope. p1 stands 8 m south of lip
// A of the stack of containers and, once the user has p2's window, throws and fires in a loop for 10 minutes, one every
// 10 s: the long hook at the face below lip A, which catches; the short hook at the open ground, which misses; and the
// gun's short hook at the open ground, which misses. The server takes each rope down 8 s after it went up
// (g7RopesDown of tests/_lib/backend_rope.sqf); each missed hook lies 25 s and then goes. p2 stands 15 m east of p1,
// facing north-west. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/US-076-watch-hooks-fly-from-a-second-seat`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["p1 stands below lip A with hooks and the gun; p2 stands 15 m east of p1; p1 starts its loop", {
    private _at = ["p1", _scene, 8] call (bk_gun get "stand");
    ["p2", _at vectorAdd [15, 0, 0], 300] call skd_fnc_place;
    ["server", { call (call skd_lib_backend_rope get "g7RopesDown"); true }] call skd_fnc_on;
    ["p1", {
        params ["_face", "_open"];
        bk_g7Loop = [_face, _open] spawn {
            params ["_face", "_open"];
            private _t0 = diag_tickTime;
            private _wait = { private _t = diag_tickTime; waitUntil { diag_tickTime - _t > _this } };
            private _old = [];
            while { diag_tickTime - _t0 < 600 } do {
                { deleteVehicle _x } forEach _old;
                _old = allMissionObjects "agh_hook_holder";
                [player, "agh_hook_long", _face, 20] call (call skd_lib_backend_throw get "throw");
                10 call _wait;
                [player, "agh_hook_short", _open, 45] call (call skd_lib_backend_throw get "throw");
                10 call _wait;
                [player, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm");
                [player, _open vectorAdd [6, 0, 0]] call (call skd_lib_backend_gun get "fire");
                10 call _wait;
            };
        };
        true
    }, [[_scene] call (bk_gun get "faceTarget"), (_scene get "belowA") vectorAdd [8, -16, 0]]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand on a dedicated server 15 m to the right of p1, another player, who stands below the left lip of a container stack and throws or fires a hook every 10 s for 10 minutes: a long hook that catches on the lip, a short hook that misses on the open ground ahead of you, and a hook from the grapple gun that misses there too.",
    "1. Each hook flies as the bare hook, point first, with one game rope trailing behind it from its eye, tied to it in every frame: never a hook flying ahead of its rope, never two ropes, never a rope shot off into the distance.",
    "2. A catch: the climbing rope hangs from the lip within a second, the bare hook on the lip, and the loose rope is gone.",
    "3. A miss: the hook falls and lies flat where it came down, its rope tied at its eye. Walk to it and look; how the rope lies may differ from what p1 sees, which ROPE-11 allows.",
    "4. Tell the round what you see, the frame rate while a hook flies included."
]] call skd_fnc_handOver;
