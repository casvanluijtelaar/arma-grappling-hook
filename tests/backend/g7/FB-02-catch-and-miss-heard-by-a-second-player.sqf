// @check FB-02 The user, at a second client about 50 m away on a dedicated server, hears another player's hooks catch and miss
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M01's look with a second player, carried to M06 (DEF-07; plan/milestones/m01.md, "G7 results"): the catch and miss
// sounds of FB-02 heard from a second client about 50 m away. p1 stands 6 m south of lip A of the stack of containers
// and, once the user has p2's window, throws in a loop for 10 minutes: the long hook at the face below lip A, which
// catches, and 10 s later the short hook at the open ground, which misses; the server takes each rope down 8 s after it
// went up (g7RopesDown of tests/_lib/backend_rope.sqf), and each missed hook goes once the next miss has left. p2 stands 50 m south of the stack, facing it.
// Run it alone with the user at the machine: `shakedown run --setup dedicated-two-cba --sound p2 backend/g7/FB-02-catch-and-miss-heard-by-a-second-player`.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["p1 stands below lip A and starts throwing; p2 stands 50 m south of the stack, facing it", {
    ["p1", _scene, 6] call (bk_gun get "stand");
    ["p2", (_scene get "belowA") vectorAdd [0, -50, 0], 0] call skd_fnc_place;
    private _face = [_scene] call (bk_gun get "faceTarget");
    ["server", { call (call skd_lib_backend_rope get "g7RopesDown"); true }] call skd_fnc_on;
    ["p1", {
        params ["_face", "_open"];
        bk_g7Loop = [_face, _open] spawn {
            params ["_face", "_open"];
            private _t0 = diag_tickTime;
            private _wait = { private _t = diag_tickTime; waitUntil { diag_tickTime - _t > _this } };
            while { diag_tickTime - _t0 < 600 } do {
                [player, "agh_hook_long", _face, 20] call (call skd_lib_backend_throw get "throw");
                10 call _wait;
                private _old = allMissionObjects "agh_hook_holder";
                [player, "agh_hook_short", _open, 45] call (call skd_lib_backend_throw get "throw");
                { deleteVehicle _x } forEach _old;
                10 call _wait;
            };
        };
        true
    }, [_face, (_scene get "belowA") vectorAdd [8, -14, 0]]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand about 50 m south of a container stack on a dedicated server. p1, another player, stands below its left lip and throws hooks for 10 minutes: every 20 s a long hook at the face, which catches on the lip, and 10 s later a short hook at the open ground to the right, which misses.",
    "1. Listen from here: do you hear each catch and each miss once, as two different sounds (FB-02)?",
    "2. Walk nearer and further, from about 10 m to 80 m: SIG-01 says each is heard up to about 50 m away and not beyond. Does it fade so?",
    "3. Tell the round what you hear."
]] call skd_fnc_handOver;
