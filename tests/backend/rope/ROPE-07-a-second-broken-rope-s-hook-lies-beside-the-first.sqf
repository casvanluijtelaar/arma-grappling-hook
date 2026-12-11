// @check ROPE-07 A broken rope's hook that would fall onto a missed hook lying at the foot of the face is laid beside it, and both lie out from the face
// @tags backend backend-m03 backend-rope ROPE-07 US-050 M03-001
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-07, US-050 3, finding M03-001 (docs/multiplayer.md, "A broken rope"). p1 places the long rope A on the
// stack's lip, and a script on the server deletes its anchor: its hook lies at the foot of the face, out over
// the drop. p1 places the long rope A again at the same lip, and its anchor is destroyed: its hook is laid
// beside the first, not dropped onto it. Both lie on the ground at the foot, out from the face, 1.4 m apart or more,
// each with its placed hook.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
[{ { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;

// [holder, lip] call _out: how far the missed hook lies out from the face, along the rope's facing, 180.
private _out = {
    params ["_h", "_lip"];
    ((getPosASL _h) vectorDiff _lip) vectorDotProduct [0, -1, 0]
};
// [count, ground] call _rest: whether that many missed hooks lie at rest on the ground.
private _rest = {
    params ["_n", "_ground"];
    private _h = allMissionObjects "agh_hook_holder";
    count _h == _n && { _h findIf { vectorMagnitude velocity _x >= 0.05 || { ((getPosASL _x) select 2) - _ground >= 1 } } < 0 }
};

private _lip = [];
["rope A's anchor is deleted: its hook lies at the foot of the face", {
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    _lip = getPosASL _a;
    deleteVehicle _a;
    ["server", _rest, "the first hook comes to rest on the ground", 20, [1, _scene get "ground"]] call skd_fnc_waitUntil;
    [[(allMissionObjects "agh_hook_holder") select 0, _lip] call _out, ">", 0.4, "the first hook lies out from the face"] call skd_fnc_expect;
}] call skd_fnc_step;

["rope A again, its anchor destroyed: its hook lies beside the first, both out from the face", {
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    _a setDamage 1;
    ["server", _rest, "both hooks come to rest on the ground", 20, [2, _scene get "ground"]] call skd_fnc_waitUntil;
    private _hs = allMissionObjects "agh_hook_holder";
    ["the missed hooks: position, items, out from the face", _hs apply { [getPosASL _x, itemCargo _x, [_x, _lip] call _out] }] call skd_fnc_evidence;
    {
        [itemCargo _x, "==", ["agh_placed_long"], "each missed hook holds a placed hook"] call skd_fnc_expect;
        [[_x, _lip] call _out, ">", 0.1, "each lies out from the face, not in the wall"] call skd_fnc_expect;
    } forEach _hs;
    [(_hs select 0) distance2D (_hs select 1), ">=", 1.4, "the two lie apart"] call skd_fnc_expect;
}] call skd_fnc_step;
