// @check ROPE-03 A hook on the patrol tower's roof catches at the eave below its lip, and one that grazes its open window's sill flies on
// @tags backend backend-m17 backend-throw ROPE-03 US-025 M17-005
// @setups sp-cba dedicated-hc-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03 and US-025 criterion 3, finding M17-005 (docs/thrown-hook.md, "The edge check"). Land_Cargo_Patrol_V1_F
// stands at [1100, 3000] on VR, straight, with its simulation off. The server's edge check:
// - a hook on the roof 0.36 m behind its west lip, thrown from the west and falling: the eave below the roof's lip
//   rises toward its own lip, and the hook is dragged down the step onto it and catches at the eave's lip, out past
//   the roof's lip;
// - a hook thrown level from the north, reported 0.02 m above the sill of the north window, which the geometry LOD
//   leaves open, 0.04 m before the sill's back edge: its arrival meets no surface within 1 m, and it is a miss.

private _pt = ["Land_Cargo_Patrol_V1_F", [1100, 3000, 0], 0] call skd_fnc_create;
_pt enableSimulationGlobal false;
_pt setDir 0;
_pt setPosATL [1100, 3000, 0];
["server", { ((getPosATL (_this select 0)) select 1) > 2999 }, "the tower stands", 10, [_pt]] call skd_fnc_waitUntil;

["a hook on the roof is dragged down onto the eave and catches at its lip", {
    private _r = ["server", {
        params ["_o"];
        private _b = getPosASL _o;
        private _p = _b vectorAdd [-2.639, -0.996, 6.663];
        ([_p, [1, 0, -0.3], _p vectorAdd [-7, 0, -1.5], _o] call (call skd_lib_backend_lay get "catch")) + [_b]
    }, [_pt]] call skd_fnc_on;
    ["the decision", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the roof's touch has an edge (ROPE-03)"] call skd_fnc_expect;
    private _b = _r select 3;
    [((_r select 2) select 0) - (_b select 0), "<", -3.1, "the lip is the eave's, out past the roof's lip"] call skd_fnc_expect;
}] call skd_fnc_step;

["a level hook that grazes the open window's sill flies on and misses", {
    private _r = ["server", {
        params ["_o"];
        private _b = getPosASL _o;
        private _p = _b vectorAdd [-1, 2.459, 5.2857];
        [_p, [0, -1, -0.06], _b vectorAdd [-1.233, 7.63, 5.1422], _o] call (call skd_lib_backend_lay get "catch")
    }, [_pt]] call skd_fnc_on;
    ["the decision", _r] call skd_fnc_evidence;
    [_r select 0, "==", false, "the grazing touch is on no surface (ROPE-03)"] call skd_fnc_expect;
}] call skd_fnc_step;
