// @check US-076 The user, at a client that joined late on a dedicated server, finds another player's missed hooks lying with their ropes, and watches more fly
// @tags G7 G7-m06
// @setups dedicated-late-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's look with a late joiner, carried to M06 (DEF-07; plan/milestones/m17.md, "What only more machines show";
// ROPE-11, C18, PLAT-08): a late joiner who sees missed hooks with their ropes. p1 stands 8 m south of lip A of the
// stack of containers and throws three hooks that miss: a short one onto the open ground, a long one onto the open
// ground further out, and the gun's short hook low into the face, which falls to its foot. Once each lies laid on the
// server, p2 joins and stands 10 m south of p1; then, once the user has p2's window, p1 throws a short hook at the
// open ground every 15 s for 10 minutes, each lying 25 s and then going. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-late-cba backend/g7/US-076-a-late-joiner-sees-missed-hooks-with-their-ropes`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _open = (_scene get "belowA") vectorAdd [8, -16, 0];

["p1 throws and fires three hooks that miss, and each lies laid on the server", {
    private _at = ["p1", _scene, 8] call (bk_gun get "stand");
    private _h0 = count (allMissionObjects "agh_hook_holder");
    private _low = [_scene] call (bk_gun get "faceTarget");
    _low set [2, (_scene get "ground") + 3];
    ["p1", {
        params ["_open", "_face"];
        [player, "agh_hook_short", _open, 45] call (call skd_lib_backend_throw get "throw");
        [player, "agh_hook_long", _open vectorAdd [0, -10, 0], 45] call (call skd_lib_backend_throw get "throw");
        [player, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm");
        [player, _face] call (call skd_lib_backend_gun get "fire");
        true
    }, [_open, _low], 90] call skd_fnc_on;
    ["server", {
        params ["_h0"];
        private _h = allMissionObjects "agh_hook_holder";
        count _h >= _h0 + 3 && { ({ !isNil { _x getVariable "agh_hook_laid" } } count _h) >= _h0 + 3 }
    }, "three missed hooks lie laid on the server", 30, [_h0]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2 joins and stands 10 m south of p1; p1 starts throwing again", {
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } }, "p2 is in the game", 60] call skd_fnc_waitUntil;
    ["p2", (_scene get "belowA") vectorAdd [0, -18, 0], 0] call skd_fnc_place;
    ["p1", {
        params ["_open"];
        bk_g7Loop = [_open] spawn {
            params ["_open"];
            private _t0 = diag_tickTime;
            private _wait = { private _t = diag_tickTime; waitUntil { diag_tickTime - _t > _this } };
            while { diag_tickTime - _t0 < 600 } do {
                private _h0 = allMissionObjects "agh_hook_holder";
                [player, "agh_hook_short", _open vectorAdd [4, 4, 0], 45] call (call skd_lib_backend_throw get "throw");
                25 call _wait;
                { deleteVehicle _x } forEach ((allMissionObjects "agh_hook_holder") - _h0);
                5 call _wait;
            };
        };
        true
    }, [_open]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You joined a dedicated server late. In front of you lie three hooks p1, another player, threw or fired before you joined, each missed: two on the open ground and one at the foot of the container stack's face. p1 throws one more short hook every 15 s or so, which lies 25 s and goes.",
    "1. Walk to each of the three: each lies flat with one game rope tied at its eye, never two, and no rope shoots off into the distance or to the map's corner. How its rope lies may differ from what p1 sees, which ROPE-11 allows.",
    "2. Take one with Take: the hook and its rope go together.",
    "3. Watch p1's new throws: each hook flies with its rope trailing from its eye and lies with it.",
    "4. Tell the round what you see."
]] call skd_fnc_handOver;
