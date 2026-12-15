// @check ROPE-05 The user sees the long rope down the face of a container stack from as far as the stack shows
// @tags backend backend-m00 G7 ROPE-05
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M00's G7, the user's second look at ROPE-05 (plan/milestones/m00.md, "G7 results";
// docs/milestones/m00.md, "The user's second look"). p1 places the long rope at the south lip of the
// container stack; the check waits until p1 draws it with every object taken as a feature, then puts p1
// 150 m south of the stack, facing it, and hands p1's window to the user. Run it alone with the user at
// the machine: `shakedown run --setup sp-cba backend/g7/ROPE-05-rope-seen-far`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 draws the rope, every object a feature", {
    [_a, ["p1"]] call (bk_rope get "expectDrawn");
    ["p1", {
        (call (call skd_lib_backend_rope get "drawnFar")) params ["_n", "_near", "_other"];
        [_n > 0, _near, _other]
    }, "==", [true, 0, 0], "objects drawn, none refused as a feature, all of the rope model"] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 stands 150 m south of the stack, facing it", {
    private _line = ([_a] call agh_fnc_ropeLine) select 0;
    private _x0 = _line select 0;
    private _y0 = (_line select 1) - 150;
    ["p1", [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 0] call skd_fnc_place;
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
}] call skd_fnc_step;

["p1", [
    "A 30 m rope hangs down the south face of the green container stack straight ahead, 150 m away.",
    "Walk toward the stack. The rope shows as a thin line down the face from as far as you can see the stack, faint far off.",
    "It never pops into view near 20 m: it is there before you get that close.",
    "Far off it is drawn with fewer, longer pieces, which may show it up to about twice as thick as near. Judge whether it reads as a rope and not a bar.",
    "Watch it at about 120 m, 60 m, 30 m and 15 m, where it changes to shorter pieces: a step you see there, a flicker or a gap, is worth naming.",
    "Hold the right mouse button to zoom: the rope shows farther away too.",
    "The rope lies coiled on the ground at the foot of the face."
]] call skd_fnc_handOver;
