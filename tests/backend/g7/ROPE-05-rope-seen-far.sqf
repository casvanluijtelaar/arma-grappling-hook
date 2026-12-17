// @check ROPE-05 The user sees the long rope as thick as the game's own rope at every distance it shows from
// @tags backend backend-m00 G7 ROPE-05
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M00's G7, the user's look at ROPE-05 (plan/milestones/m00.md, "G7 results"). p1 places the long rope at the
// south lip of the container stack; the check waits until p1 draws it with every object the game's rope
// segment model at its own size, then puts p1 40 m south of the stack, facing it, and hands p1's window to the
// user. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/ROPE-05-rope-seen-far`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 draws the rope, every object the rope model at its own size", {
    [_a, ["p1"]] call (bk_rope get "expectDrawn");
    ["p1", {
        (call (call skd_lib_backend_rope get "drawnAs")) params ["_n", "_refused", "_other", "_scaled"];
        [_n > 0, _refused, _other, _scaled]
    }, "==", [true, 0, 0, 0], "objects drawn, none refused as a feature, all of the rope model, none scaled"] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 stands 40 m south of the stack, facing it", {
    private _line = ([_a] call agh_fnc_ropeLine) select 0;
    private _x0 = _line select 0;
    private _y0 = (_line select 1) - 40;
    ["p1", [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 0] call skd_fnc_place;
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
}] call skd_fnc_step;

["p1", [
    "A 30 m rope hangs down the south face of the green container stack straight ahead, 40 m away. You do not see it from here.",
    "Walk toward the stack. The rope comes into view about 20 m away, a bit farther while you hold the right mouse button to zoom.",
    "From where it comes into view until you stand at it, it is as thick as the game's own rope and never thicker from farther away.",
    "The rope lies coiled on the ground at the foot of the face."
]] call skd_fnc_handOver;
