// @check US-003 The user fires the grapple gun, rides its line, hangs at the anchor, hears the shot and the dry click, and tunes the motor and the reel-in speeds
// @tags backend backend-m04 G7 US-003 US-004 US-017 US-028 GUN-02 GUN-03 ITM-04 SIG-01
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M04's G7, the user's in-game check (plan/milestones/m04.md; docs/milestones/m04.md, "G7"), looks 1 to 5. The
// check builds the stack of containers, gives p1 the grapple gun, LOADED, in hand, puts p1 14 m south of the
// stack's south face, facing it, and hands p1's window to the user. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/US-003-ride-the-grapple-gun`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");

["p1 has the grapple gun, LOADED, and stands 14 m south of the stack, facing it", {
    call (bk_gun get "armP1");
    ["p1", _scene] call (bk_gun get "stand");
}] call skd_fnc_step;

["p1", [
    "A stack of green containers stands 14 m ahead. You hold the grapple gun in the handgun slot.",
    "1. Fire at the face just below the top edge. The shot is quiet: a short mechanical sound, much quieter than a pistol, heard at about 50 m and not beyond. The hook catches with the catch sound and you hang on the line where you stood.",
    "2. The line looks attached: it runs from the hook on the edge to the gun in your hands, and moves with you. Hold the climb up key the key hint names: you move up at the motor speed, 1 m/s by default, and stop where you release it.",
    "3. Pull the trigger on the line and again while the hook is out or reeling in: you hear the dry click and nothing launches.",
    "4. Ride to the top: you hang at the anchor until you climb over, go down or let go. Climb over: the line reels into the gun, 5 m/s by default, and nothing stays on the edge. Also let go half way and fire at open ground, and watch the hook reel back.",
    "5. Tune the motor speed and the reel-in speed in Options, Addon options, Grappling hooks, Grapple gun, and tell the round the values you pick; without an answer the spec's defaults stand (1 m/s and 5 m/s)."
]] call skd_fnc_handOver;
