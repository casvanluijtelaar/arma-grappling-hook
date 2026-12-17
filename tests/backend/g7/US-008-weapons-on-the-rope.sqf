// @check US-008 The user climbs a rope with a rifle and a pistol, switches between them, turns, aims, fires, reloads and climbs over, and judges every rope state from the climber's seat
// @tags backend backend-m05 G7 US-008 CLB-01 CLB-03 CLB-08 CLB-09 CTL-02 PLAT-04
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M05's G7, the user's in-game check (plan/milestones/m05.md; docs/milestones/m05.md, "G7"), from the climber's
// seat: the demo of M05. The check builds the stack of containers with a placed long rope on it, gives p1 an
// MX and a P07 with spare magazines, the MX in hand, stands p1 at the foot of the rope, and puts two AI
// targets, which do not fire, 30 m south. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-008-weapons-on-the-rope`.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["a long rope on the stack, p1 at its foot with the MX in hand and the P07, two targets 30 m south", {
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0, primaryWeapon (_this select 0)] call (call skd_lib_backend_weapons get "take") }, [_p1], 20] call skd_fnc_on;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["server", {
        params ["_at"];
        private _g = createGroup [east, true];
        {
            private _t = _g createUnit ["O_Soldier_F", ASLToAGL (_at vectorAdd _x), [], 0, "CAN_COLLIDE"];
            _t disableAI "ALL";
            _t setCaptive true;
            _t setDir 0;
        } forEach [[-3, -30, 0], [3, -30, 0]];
        true
    }, [_scene get "belowA"]] call skd_fnc_on;
}] call skd_fnc_step;

["p1", [
    "A long rope hangs down the stack of containers in front of you. You hold an MX and carry a P07. Two targets stand 30 m behind you.",
    "1. Get on the rope. You hang from it at your hip, feet on the wall, the MX still up. Climb up and down, slide, walk the wall left and right, push off and swing: you walk on the wall, the MX stays up in your hands, and no move snaps into the next.",
    "1a. Climb up at the default speed: your steps keep up with the climb, a fast climb that looks as fast as it moves. Then drop the backpack and climb again, and pick it up: the climb's pace follows its speed.",
    "1b. On the rope, in each move and holding still, open the scroll menu with the mouse wheel: it opens, and offers the rope's actions, Let go of the rope among them. Choose Let go of the rope near the ground once.",
    "2. Switch to the P07 and back with your own weapon keys, holding still and while you climb: the switch plays and you stay on the rope.",
    "3. Look up and down with the mouse, holding still, climbing up and down and sliding. Turn with the mouse to both sides, holding still and in each move: your feet stay on the wall and keep walking it, your hips and upper body turn, and the turn comes to rest softly at about 120 degrees to each side. Your body never goes into the containers. Keep turning against the limit, then turn back: nothing jumps. Look at it in third person too. Push off and turn all the way round, to the targets: your legs hang, and back at the wall you come round and your feet go onto it.",
    "4. Aim down the sights with the MX and with the P07, fire at the targets from a push off and to your side from the wall, and reload each, holding still, on the move and turned to the limit. Firing and reloading work as standing still; you stay on the rope.",
    "5. Climb to the top and climb over: you go up over the edge into a crouch, holding the weapon you last held.",
    "6. Get on again, switch weapons and let go near the ground, and climb down to the ground: each time you hold the weapon you last held.",
    "7. Tell the round what you see in each pose, and whether any move snaps."
]] call skd_fnc_handOver;
