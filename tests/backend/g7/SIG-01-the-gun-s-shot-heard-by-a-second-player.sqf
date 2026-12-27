// @check SIG-01 The user, at a second client on a dedicated server, hears another player fire the grapple gun from near and far
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M04's look with a second player, carried to M06 (DEF-07; SIG-01, US-013): the grapple gun's shot heard by another
// player. p1 stands 8 m south of lip A of the stack of containers and, once the user has p2's window, fires the gun,
// loaded again before each shot, at the face below lip A every 15 s for 10 minutes; each shot catches, and the server
// takes each rope down 8 s after it went up (g7RopesDown of tests/_lib/backend_rope.sqf). p2 stands 30 m south of the
// stack, facing it. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba --sound p2 backend/g7/SIG-01-the-gun-s-shot-heard-by-a-second-player`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["p1 stands below lip A with the gun and starts firing; p2 stands 30 m south of the stack, facing it", {
    ["p1", _scene, 8] call (bk_gun get "stand");
    ["p2", (_scene get "belowA") vectorAdd [0, -30, 0], 0] call skd_fnc_place;
    ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "p1 holds the loaded gun", 10, [_p1]] call skd_fnc_waitUntil;
    ["server", { call (call skd_lib_backend_rope get "g7RopesDown"); true }] call skd_fnc_on;
    ["p1", {
        params ["_face"];
        bk_g7Loop = [_face] spawn {
            params ["_face"];
            private _t0 = diag_tickTime;
            private _wait = { private _t = diag_tickTime; waitUntil { diag_tickTime - _t > _this } };
            while { diag_tickTime - _t0 < 600 } do {
                if ((player ammo "agh_gun") == 0) then { [player, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") };
                [player, _face] call (call skd_lib_backend_gun get "fire");
                15 call _wait;
            };
        };
        true
    }, [[_scene] call (bk_gun get "faceTarget")]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand about 30 m south of a container stack on a dedicated server. p1, another player, stands below its left lip and fires the grapple gun at the face every 15 s for 10 minutes; each hook catches on the lip.",
    "1. Listen from here: do you hear each shot, the gun's own sound, and the catch on the lip after it?",
    "2. Walk nearer and further, from about 10 m to 80 m: SIG-01 says the shot is heard up to about 50 m away and not beyond. Does it fade so, and sound the same as when you fire the gun yourself?",
    "3. Tell the round what you hear."
]] call skd_fnc_handOver;
