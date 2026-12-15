// @check CLB-15 The rope a climber hangs on, running through the room above a lip, leaves the room clear
// @tags backend backend-m04 backend-climb CLB-15 CLB-08 US-070 M02-008
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-15, CLB-08, finding M02-008 (docs/climbing.md, "Climbing over and stepping off"). p1 hangs on the long
// rope A with 6 m of rope above its hands. A room is checked above a lip the room's depth less 0.16 m further
// out than the rope and 0.5 m above the hands, facing the face, so the rope runs up through the room and nothing else is in it,
// the face 0.15 m beyond its back: the room is clear. In singleplayer the machine that checks the room also
// draws the rope, as at a sill below the anchor, where the rope runs down through the room's front.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face and hangs with 6 m of rope above its hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above its hands"] call skd_fnc_expect;
}] call skd_fnc_step;

["the room above a lip the rope runs up through is clear", {
    private _r = ["p1", {
        params ["_u"];
        private _hands = agh_climb_hold get "hands";
        // The rope's facing is 180, out is -y: the rope hangs 0.31 m off the face, so a lip the room's depth less
        // 0.16 m further out than the rope, 0.5 m above the hands, has the face 0.15 m beyond the room's back.
        private _lip = _hands vectorAdd [0, -(agh_roomDepth - 0.16), 0.5];
        private _rope = (lineIntersectsSurfaces [_lip vectorAdd [0, 0, 0.6], (_lip vectorAdd [0, agh_roomDepth, 0.6]), _u, objNull, true, 4, "GEOM", "VIEW"])
            apply { (getModelInfo (_x select 2)) select 0 };
        [[_lip, 0, _u] call agh_fnc_roomCheck, _rope]
    }, [_p1]] call skd_fnc_on;
    ["the room check, and what a ray across the room meets", _r] call skd_fnc_evidence;
    [(_r select 1) select 0, "==", "rope.p3d", "the rope runs through the room"] call skd_fnc_expect;
    [(_r select 0) select 0, "==", true, "the room is clear"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
