// @check ROPE-03 A hook on a balcony floor just behind its parapet has an edge, from straight on and 45 degrees either side
// @tags backend backend-m01 backend-throw ROPE-03 US-025 M01-005
// @setups sp-cba dedicated-hc-cba
// @timeout 30

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03 part 1 and finding M01-005 (docs/thrown-hook.md, "The edge finder"). Land_i_House_Big_02_V1_F
// stands on VR facing north; each balcony has a floor 0.93 m below a parapet about 0.1 m thick. The catch of the
// laid rope (backend_lay, "catch") runs on the landings the acceptance check reported: the hook touched the floor 0.1 m to 0.15 m
// behind the parapet, arriving low over it, at about 9 degrees down, straight on and 45 degrees either side.
// Such a ray along the arrival begins beyond the parapet, or inside it, and the hook lies on less of the floor
// in front of it than the top depth. Every landing finds the lip on the parapet's top; the open ground in
// front of the house finds none.

private _house = ["Land_i_House_Big_02_V1_F", [130, 130, getTerrainHeightASL [130, 130]], 0] call skd_fnc_create;
_house enableSimulationGlobal false;
private _o = getPosASL _house;
[_o select 2, "~=", [5, 0.05], "the house stands on VR's ground"] call skd_fnc_expect;
// The landings, relative to the house: [touched, arrival, origin], with the lip's height above the house's
// position, 4.52 m, the parapet's top.
private _rel = {
    params ["_p"];
    [(_p select 0) - 130 + (_o select 0), (_p select 1) - 130 + (_o select 1), (_p select 2) - 5 + (_o select 2)]
};
private _landings = [
    ["south, straight on", [130.005, 124.25, 8.59], [-0.541, 11.919, -1.972], [130.235, 119.189, 8.464]],
    ["south, from the west", [129.919, 124.281, 8.59], [8.048, 8.808, -1.972], [126.503, 120.541, 8.464]],
    ["south, from the east", [130.088, 124.289, 8.59], [-8.812, 8.044, -1.972], [133.83, 120.873, 8.464]],
    ["north, straight on", [129.995, 136.909, 8.59], [0.536, -11.918, -1.963], [129.767, 141.967, 8.461]],
    ["north, from the east", [130.081, 136.878, 8.59], [-8.043, -8.81, -1.963], [133.495, 140.617, 8.46]],
    ["north, from the west", [129.911, 136.87, 8.59], [8.807, -8.047, -1.963], [126.174, 140.285, 8.461]]
];

["every landing on a balcony floor just behind the parapet finds the lip on the parapet's top", {
    private _wrong = [];
    {
        _x params ["_name", "_p", "_a", "_origin"];
        ([[_p] call _rel, _a, [_origin] call _rel] call (call skd_lib_backend_lay get "catch")) params ["_found", "_why", "_lip"];
        if (!_found || { abs ((_lip param [2, 0]) - ((_o select 2) + 4.52)) > 0.05 }) then { _wrong pushBack [_name, _why, _lip] };
    } forEach _landings;
    [_wrong, "==", [], "every landing finds an edge at the parapet's top, [landing, reason, lip]"] call skd_fnc_expect;
}] call skd_fnc_step;

["landings straight on, every 0.005 m from 0.1 m to 0.6 m behind the south parapet, each find the lip", {
    // The walk steps 0.1 m; the parapet is 0.08 m thick with a ledge of the floor in front of it, so on some
    // landings two probes find the floor either side of it (r-20261209-103655-17, 0.29 m behind).
    private _wrong = [];
    for "_y" from 124.28 to 124.78 step 0.005 do {
        ([[[130, _y, 8.59]] call _rel, [-0.541, 11.919, -1.972], [[130.235, 119.189, 8.464]] call _rel] call (call skd_lib_backend_lay get "catch")) params ["_found", "_why", "_lip"];
        if (!_found || { abs ((_lip param [2, 0]) - ((_o select 2) + 4.52)) > 0.05 }) then { _wrong pushBack [_y, _why, _lip] };
    };
    [_wrong, "==", [], "every landing finds an edge at the parapet's top, [y, reason, lip]"] call skd_fnc_expect;
}] call skd_fnc_step;

["a hook on the open ground in front of the house finds no edge", {
    private _p = [[130, 141, 5]] call _rel;
    _p set [2, getTerrainHeightASL _p];
    ([_p, [0, -0.7, -0.7], [[130, 146, 6.5]] call _rel] call (call skd_lib_backend_lay get "catch")) params ["_found"];
    [_found, "==", false, "open ground has no edge"] call skd_fnc_expect;
}] call skd_fnc_step;
