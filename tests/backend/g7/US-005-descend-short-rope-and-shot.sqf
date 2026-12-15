// @check US-005 The user places a short rope at the edge they stand on, goes down it to its end, carries a heavy load up, and is shot at on it
// @tags backend backend-m02 G7 US-005 US-024 US-020 CLB-04 CLB-05 CLB-07 PLC-02
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M02's G7 (plan/milestones/m02.md, exit criteria; docs/milestones/m02.md, "G7"): p1 stands on the top of
// the stack of seven containers (docs/testing.md), 0.6 m in from its south lip, with the short placed hook,
// whose 15 m rope ends 3.5 m above the ground, and a heavy backpack to drop or keep. An enemy rifleman of
// low skill stands 60 m south, held in place, to shoot at p1 on the rope. Run it alone with the user at the
// machine: `shakedown run --setup sp-cba backend/g7/US-005-descend-short-rope-and-shot`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["p1 stands at the lip with the short placed hook and a heavy backpack", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", {
        params ["_u"];
        removeBackpack _u;
        _u addBackpack "B_Carryall_khk";
        [_u, ["agh_placed_short"]] call (call skd_lib_backend_rope get "give");
        for "_i" from 1 to 30 do { _u addItemToBackpack "30Rnd_65x39_caseless_mag" };
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0, "Place hook (15 m)"] call (call skd_lib_backend_rope get "offered") }, "Place hook (15 m) is offered", 10, [_p1]] call skd_fnc_waitUntil;
    private _grp = createGroup [east, true];
    private _e = _grp createUnit ["O_Soldier_F", [1000, 1040 - 60, 0], [], 0, "CAN_COLLIDE"];
    _e setSkill 0.1;
    _e disableAI "MOVE";
    _e setDir 0;
}] call skd_fnc_step;

["p1", [
    "You stand at the lip of an 18.5 m container stack with a short placed hook (15 m) and a heavy backpack.",
    "Place hook (15 m) in the scroll menu, then Get on rope: you start at the top, holding on just below the lip.",
    "Climb down: the rope ends above the ground and you stop at its end. Hold there; let go to drop the last few metres.",
    "An enemy rifleman 60 m south shoots at you on the rope: hit, you stay on; knocked down, you fall.",
    "Get on again from the ground and climb up with the backpack: slower than without it. Drop it and compare.",
    "At the top, wait as long as you like, then climb over (Ctrl+C) into a crouch."
]] call skd_fnc_handOver;
