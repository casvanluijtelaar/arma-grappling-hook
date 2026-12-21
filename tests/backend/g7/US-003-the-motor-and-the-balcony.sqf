// @check US-003 The user fires the grapple gun at an edge, rides the motor up seated in the harness, switches to the main weapon with their own key, slides down as a fast-roper, sees the feet brake a released walk, swings onto a balcony and steps off the rope there, and cannot climb through it
// @tags G7 G7-m17
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's G7 (plan/milestones/m17.md, "Exit criteria"), the motor and the balcony: the stack of containers with a placed
// long rope at lip A; a balcony, a container against the stack's south face 5.4 m up, its west end 1 m east of that
// rope, as backend/climb/CLB-16-a-swing-onto-a-balcony-takes-the-climber-off-the-rope builds it; and p1 on the ground 10 m south of the stack with an MX, the grapple gun
// loaded with a long gun hook and a second one. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-003-the-motor-and-the-balcony`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";

["a balcony on the stack with a long rope beside it, and p1 10 m south of it", {
    private _onTop = _scene get "onTopA";
    private _bx = (_onTop select 0) + 4;
    private _faceY = 1040 - 1.24;
    private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
    _balcony enableSimulationGlobal false;
    _balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
    ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
    ["p1", [1000, 1030, _ground], 0] call skd_fnc_place;
}] call skd_fnc_step;

["p1 with an MX and the grapple gun loaded with a long gun hook, and a second one", {
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_weapons get "kit");
        private _armed = [_u, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm");
        _u addMagazine "agh_gunhook_long";
        _armed
    }, [_p1], 30] call skd_fnc_on;
    ["p1", {
        params ["_u"];
        currentWeapon _u isEqualTo "agh_gun" && { handgunMagazine _u isEqualTo ["agh_gunhook_long"] } && { ({ _x == "agh_gunhook_long" } count magazines _u) == 1 }
    }, "p1 holds the gun loaded with a long gun hook and carries a second", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1", [
    "You stand 10 m south of the stack, the grapple gun in hand and loaded with a long gun hook, a second long gun hook and an MX on you. On the stack a long rope hangs at the left lip, and a balcony stands out from the stack's face to its right.",
    "1. Fire the gun at the stack's top edge: the rope hangs from the lip down the face as a thrown hook's does, and you are tied to nothing.",
    "2. Walk to the wall under that rope and get on with the gun in hand. Climb up with the climb-up key: the motor hauls you up at its speed in a pose of its own, as a soldier rides a powered ascender: sat in the harness under the rope, knees bent and lower legs hanging, your feet together either side of the rope below the seat and off the face, not a hand-over-hand climb. Let go of the key: you hold still where you stopped, with no bob.",
    "3. Halfway up, press your own key for the primary weapon (1 by default), holding still and while the motor climbs: the switch plays and you have the MX, and you climb on hand over hand, at the hand speed. Press your key for the sidearm (2): the gun comes back and the motor takes you on. Climb over at the top.",
    "4. Get on the gun's rope again from the top and slide down with the slide key: you slide as a fast-roper does, upright under your hands, your legs together below the hip and the rope running between your boots, off the face. Stop the slide halfway down and the feet go back onto the wall.",
    "5. Go to the long rope at the left lip, get on, climb down to the height of the balcony and walk the wall away from the balcony with your move keys as far as it goes, then let go of the key: your feet on the face brake the swing, and you swing back under the top, past it a little at most, and hold still within a swing or two.",
    "6. Walk the wall toward the balcony: you walk a little slower the more you carry, by half your load. Push off toward the balcony: your feet come down on its floor and you stand on it off the rope, as at the rope's foot, and the rope stays hanging where it was. Walk about the balcony: nothing holds you. Try the same from a climb straight down onto it.",
    "7. Load the second gun hook and fire it over the balcony at the stack's top edge above it: the rope runs straight down through the balcony. Get on it at the ground below and climb up: you stop with your head under the balcony's floor, and never climb through it.",
    "8. Tell the round what you see."
]] call skd_fnc_handOver;
