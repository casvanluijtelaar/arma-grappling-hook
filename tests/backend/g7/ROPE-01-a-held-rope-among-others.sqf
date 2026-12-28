// @check ROPE-01 The user climbs, swings and turns on a rope that hangs among others and looks at how it is drawn
// @tags G7 G7-m06
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M06's look at a held rope as it is drawn among other ropes (plan/milestones/m06.md, "Exit criteria"; docs/placed-rope.md,
// "How the rope is drawn"): while a rope is held its hanging part is drawn with other objects than at rest. Seven long
// ropes hang 0.6 m apart on the south face of the stack of seven containers, p1's the middle one. p1 gets on from the
// foot of the face and hangs 10 m below the top; the check waits until p1 rests there and hands p1's window to the user.
// Behind p1, on open ground, there is room to throw: p1 carries two long hooks, for the loose rope's look (ROPE-11). Run
// it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/ROPE-01-a-held-rope-among-others`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = objNull;

["seven long ropes hang 0.6 m apart", {
    private _ropes = ["server", {
        params ["_x0", "_topZ"];
        private _out = [];
        for "_i" from -3 to 3 do {
            _out pushBack ([[_x0 + _i * 0.6, 1038.76, _topZ], 180, agh_ropeLengthLong, "agh_placed_long", "placed"] call (call skd_lib_backend_rope get "put"));
        };
        _out
    }, [(_scene get "belowA") select 0, _scene get "topZ"]] call skd_fnc_on;
    ["p1", { count (agh_rope_list select { !isNull _x }) == 7 }, "p1 lists the seven ropes", 30] call skd_fnc_waitUntil;
    _a = _ropes select 3;
}] call skd_fnc_step;

["p1 gets on the middle one from the foot of the face and hangs 10 m below the top, at rest", {
    ["p1", {
        params ["_u"];
        if (backpack _u isEqualTo "") then { _u addBackpackGlobal "B_AssaultPack_rgr" };
        { _u removeMagazines _x } forEach ["agh_hook_short", "agh_hook_long"];
        _u addMagazines ["agh_hook_long", 2];
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs 10 m below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1", [
    "You hang 10 m below the top of the middle one of seven ropes, 0.6 m apart, on a container stack. While you are on your rope the game draws its hanging part with other objects than when it is free: look for anything that gives that away.",
    "1. Hold still and look up and down your rope: one rope, taut from the lip to your hip and straight down below it, as thick and of the same colour as the six beside it, with no gap at your hip and no second rope behind it. In the third-person view too.",
    "2. Climb up and down, then slide: the rope stays at your hip, with no flicker and no lag behind you.",
    "3. Walk the wall to both sides and let yourself swing back, past the other ropes: yours swings with you in one line, theirs hang still. Does the frame rate stay as it is when you hang still?",
    "4. Push off from the wall and swing out: the rope slants from the lip to your hip and hangs straight down below it, the whole swing.",
    "5. Turn with the mouse: on the wall, as far as it goes to each side, and pushed off, all the way round. The rope stays at your hip and does not turn, jump or flicker.",
    "6. Let go near the ground: your rope hangs straight down the face again, once, like the others, with its coil at the foot. Get on again and off again: no part of a rope is left behind or missing.",
    "7. On the ground, walk 8 m out and throw a long hook at the foot of the wall below the ropes, then one over open ground: the loose rope behind it has a segment for each metre. Does it still look like a thrown rope in flight, and lying on the ground? The hook flies point first with the rope at its eye.",
    "8. Tell the round what you see."
]] call skd_fnc_handOver;
