// @check US-001 The user throws hooks at an edge, at what is no edge and at open ground, and tunes the reach
// @tags backend backend-m01 G7 US-001 US-025 THR-01 FB-02
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M01's G7, the user's in-game check (plan/milestones/m01.md; docs/milestones/m01.md, "G7, the user's
// in-game check"), looks 1 to 3. The check builds two stacked containers with a concrete wall beside them,
// and 20 m south of them a single container, a car, a soldier, a fence and a tree on open ground; it gives
// p1 a backpack with four short and four long hooks, puts p1 10 m south of the stack, facing it, and hands
// p1's window to the user. Look 4, the sounds heard from a second client, waits on DEF-07. Run it alone
// with the user at the machine: `shakedown run --setup sp-cba backend/g7/US-001-throw-at-edges-and-misses`.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = [1000, 1040] call (bk_throw get "stack");
private _x0 = _scene get "x0";
private _y0 = _scene get "y0";
private _mk = {
    params ["_cls", "_x", "_y", "_dir"];
    private _o = [_cls, [_x, _y, getTerrainHeightASL [_x, _y]], _dir] call skd_fnc_create;
    _o enableSimulationGlobal false;
    _o
};
private _wall = ["Land_CncWall4_F", _x0 + 5, _y0 - 1.5, 0] call _mk;
private _box = ["Land_Cargo20_military_green_F", _x0 - 12, _y0 - 25, 0] call _mk;
private _car = ["B_MRAP_01_F", _x0 - 4, _y0 - 25, 0] call _mk;
private _man = ["B_Soldier_F", _x0 + 4, _y0 - 25, 180] call _mk;
private _fence = ["Land_New_WiredFence_5m_F", _x0 + 12, _y0 - 25, 0] call _mk;
private _tree = createSimpleObject ["a3\plants_f\tree\t_ficusb1s_f.p3d", [0, 0, 0]];
_tree setPosATL [_x0 + 20, _y0 - 25, 0];
[{ deleteVehicle (_this select 0) }, [_tree], "server"] call skd_fnc_cleanup;

["p1 has the targets and a backpack of hooks", {
    ["p1", { !isNull (_this select 0) && { (getPosASL (_this select 0)) distance2D [(_this select 1) - 4, (_this select 2) - 25] < 1 } }, "p1 has the car", 20, [_car, _x0, _y0]] call skd_fnc_waitUntil;
    private _n = ["p1", {
        params ["_u"];
        removeBackpack _u;
        _u addBackpack "B_AssaultPack_rgr";
        for "_i" from 1 to 4 do { _u addMagazine "agh_hook_short"; _u addMagazine "agh_hook_long" };
        { _x in ["agh_hook_short", "agh_hook_long"] } count magazines _u
    }, [_p1]] call skd_fnc_on;
    [_n, "==", 8, "p1 carries four short and four long hooks"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 stands 10 m south of the stack, facing it", {
    [[_x0, (_scene get "southY") - 10, getTerrainHeightASL [_x0, (_scene get "southY") - 10]], 0] call (bk_throw get "stand");
}] call skd_fnc_step;

["p1", [
    "Two stacked green containers stand 10 m ahead, a concrete wall to their right. Select the hook with the game's throwable selection (default G) and throw.",
    "1. Throw at the top of the stack, at its face just below the lip, and at the wall. A rope hangs taut from the lip within a second of the hook touching, its coil on the ground toward you, and the catch sound plays once.",
    "2. Turn round: 15 m behind you stand a single container, a car, a soldier, a fence and a tree. Throw at each and at open ground. Each misses: the hook falls with its rope coiled with it and lies there, the miss sound plays and differs from the catch sound, and Take gives the hook back.",
    "3. On open ground throw at 45 degrees and straight up. The reach is the setting in Options, Addon options, Grappling hooks, Throwing: 15 m and 8 m by default. Tune both and tell the round the values you pick.",
    "4. The sounds carried about 50 m are heard from a second client, which waits on DEF-07."
]] call skd_fnc_handOver;
