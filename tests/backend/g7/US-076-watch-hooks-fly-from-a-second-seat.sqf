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
// 10 s: the long hook at the face below lip A, which catches; the short hook at the open ground 9 m left of p1 and 10 m
// on, which misses; and the gun's short hook at the open ground 9 m right and 12 m on, which misses. p1 carries nothing
// else to throw (g7Kit of tests/_lib/backend_rope.sqf), and the loop ends if p1 dies or leaves where it stands
// (g7Holds). The server takes each rope down 8 s after it went up (g7RopesDown); each missed hook lies 20 to 30 s and
// then goes. p2 stands 15 m east of p1, facing north-west. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/US-076-watch-hooks-fly-from-a-second-seat`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _p1 = ["p1"] call skd_fnc_player;

["p1 stands below lip A with hooks and the gun and nothing else to throw; p2 stands 15 m east of p1; p1 starts its loop", {
    private _at = ["p1", _scene, 8] call (bk_gun get "stand");
    private _left = ["p1", { [_this select 0] call (call skd_lib_backend_rope get "g7Kit") }, [_p1]] call skd_fnc_on;
    [_left, "==", [], "p1 carries nothing to throw but what the loop gives"] call skd_fnc_expect;
    ["p2", _at vectorAdd [15, 0, 0], 300] call skd_fnc_place;
    ["server", { call (call skd_lib_backend_rope get "g7RopesDown"); true }] call skd_fnc_on;
    // The misses land in front of p1, either side of the stack: the thrown hook 9 m left and 10 m on, the gun's 9 m right
    // and 12 m on, on the open ground p2 looks across.
    private _thrownMiss = _at vectorAdd [-9, 10, 0];
    _thrownMiss set [2, getTerrainHeightASL _thrownMiss];
    private _gunMiss = _at vectorAdd [9, 12, 0];
    _gunMiss set [2, getTerrainHeightASL _gunMiss];
    ["p1", {
        params ["_face", "_thrownMiss", "_gunMiss", "_at"];
        if (!isNil "bk_g7Loop") then { terminate bk_g7Loop };
        bk_g7Loop = [player, _face, _thrownMiss, _gunMiss, _at] spawn {
            params ["_u", "_face", "_thrownMiss", "_gunMiss", "_at"];
            private _holds = { [_u, _at] call (call skd_lib_backend_rope get "g7Holds") };
            private _t0 = diag_tickTime;
            private _wait = { private _t = diag_tickTime; waitUntil { diag_tickTime - _t > _this } };
            private _old = [];
            while { diag_tickTime - _t0 < 600 && { call _holds } } do {
                { deleteVehicle _x } forEach _old;
                _old = allMissionObjects "agh_hook_holder";
                [_u, "agh_hook_long", _face, 20] call (call skd_lib_backend_throw get "throw");
                10 call _wait;
                if !(call _holds) exitWith {};
                [_u, "agh_hook_short", _thrownMiss, 45] call (call skd_lib_backend_throw get "throw");
                10 call _wait;
                if !(call _holds) exitWith {};
                [_u, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm");
                [_u, _gunMiss] call (call skd_lib_backend_gun get "fire");
                10 call _wait;
            };
        };
        true
    }, [[_scene] call (bk_gun get "faceTarget"), _thrownMiss, _gunMiss, _at]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand on a dedicated server 15 m to the right of p1, another player, who stands below the left lip of a container stack and throws or fires a hook every 10 s for 10 minutes: a long hook that catches on the lip, a short hook that misses on the open ground left of the stack, and a hook from the grapple gun that misses on the open ground right of it, in front of you.",
    "1. Each hook flies as the bare hook, point first, with one game rope trailing behind it from its eye, tied to it in every frame: never a hook flying ahead of its rope, never two ropes, never a rope shot off into the distance.",
    "2. A catch: the climbing rope hangs from the lip within a second, the bare hook on the lip, and the loose rope is gone.",
    "3. A miss: the hook falls and lies flat where it came down, its rope tied at its eye. Walk to it and look; how the rope lies may differ from what p1 sees, which ROPE-11 allows.",
    "4. Tell the round what you see, the frame rate while a hook flies included."
]] call skd_fnc_handOver;
