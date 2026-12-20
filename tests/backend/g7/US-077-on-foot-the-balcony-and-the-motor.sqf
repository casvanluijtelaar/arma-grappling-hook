// @check US-077 The user fires the grapple gun from a roof 20 m off, walks tied, is held back and caught, rides the motor up, swings onto a balcony and stands on it tied, and climbs by hand and by motor
// @tags G7 G7-m17
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's G7 (plan/milestones/m17.md, "Exit criteria"), the rope on foot and the motor: the stack of containers with
// a placed long rope at lip A; a balcony, a container against the stack's south face 5.4 m up, its west end 1 m
// east of that rope, as backend/climb/CLB-16 builds it; and 20 m south of the stack a roof of two stacked
// containers, on which p1 stands with an MX, the grapple gun loaded with a long gun hook and a second one. Run it
// alone with the user at the machine: `shakedown run --setup sp-cba backend/g7/US-077-on-foot-the-balcony-and-the-motor`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";

["a balcony on the stack with a long rope beside it, and a roof of two containers 20 m south", {
    private _onTop = _scene get "onTopA";
    private _bx = (_onTop select 0) + 4;
    private _faceY = 1040 - 1.24;
    private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
    _balcony enableSimulationGlobal false;
    _balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
    ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
    private _low = ["Land_Cargo20_military_green_F", [1000, 1018, _ground], 0] call skd_fnc_create;
    _low enableSimulationGlobal false;
    private _bb = boundingBoxReal _low;
    private _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
    private _high = ["Land_Cargo20_military_green_F", (getPosASL _low) vectorAdd [0, 0, _h], 0] call skd_fnc_create;
    _high enableSimulationGlobal false;
    _high setPosASL ((getPosASL _low) vectorAdd [0, 0, _h]);
    ["p1", [1000, 1018, _ground + 2 * _h + 0.1], 0] call skd_fnc_place;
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
    "You stand on a roof of two containers, 20 m south of the stack, the grapple gun in hand and loaded with a long gun hook, a second long gun hook and an MX on you. On the stack a long rope hangs at the left lip, and a balcony stands out from the stack's face to its right.",
    "1. Fire the gun at the stack's top edge: you are tied to the rope's end at once, standing where you stood, the rope running from the lip to your hip.",
    "2. Walk back across the roof until the rope holds you: you stop at its length as at a wall, with no jerk, slide or bounce. Walk about at that length.",
    "3. Step off the roof's edge: the rope catches you and you hang from it, unhurt.",
    "4. Climb up with the climb-up key: the motor takes you up at its speed; climb over at the top.",
    "5. Go to the long rope at the left lip, get on, climb down to the height of the balcony and push off toward it: your feet come down on its floor and you stand up on it still tied, with no slide, jitter or sinking into the floor. Walk to its back until the rope holds you, step back to the edge, and climb down onto the rope again. Try the same from a climb straight down onto it.",
    "6. On that rope, climb with the gun in hand and then with the MX: by motor and by hand, each as you expect.",
    "7. Tell the round what you see."
]] call skd_fnc_handOver;
