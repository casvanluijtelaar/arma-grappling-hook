// @check ROPE-03 The edge finder's ray looks past the rope segments and bare hooks a machine with a player draws for itself
// @tags backend backend-m17 backend-rope ROPE-03 ROPE-11 US-025 M17-005
// @setups sp-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03 with ROPE-11, finding M17-005 (docs/thrown-hook.md, "The edge check"). In singleplayer the server is the
// player's machine, whose edge rays meet what it draws for itself. Above open ground, ten of the game's rope segments
// hang down one line, as a loose rope falling over an edge does, and a drawn bare hook, flying and lying, sits on it:
// agh_fnc_edgeRay down that line finds the ground, as with nothing drawn there.

["the ray down a line of drawn rope and bare hooks finds the ground", {
    private _r = ["p1", {
        private _p = (getPosASL player) vectorAdd [0, -15, 0];
        _p set [2, getTerrainHeightASL _p];
        agh_edge_ignore = player;
        private _clear = [_p vectorAdd [0, 0, 4], _p vectorAdd [0, 0, -1]] call agh_fnc_edgeRay;
        private _objs = [];
        for "_i" from 0 to 9 do {
            private _a = _p vectorAdd [0, 0, 3.2 - _i * 0.3];
            private _o = [_a] call agh_fnc_ropeObject;
            [_o, _a, _a vectorAdd [0, 0, -0.3]] call agh_fnc_ropeSegment;
            _objs pushBack _o;
        };
        _objs pushBack createSimpleObject ["\z\agh\addons\items\data\hook_bare_fly.p3d", _p vectorAdd [0, 0, 2], true];
        _objs pushBack createSimpleObject ["\z\agh\addons\items\data\hook_bare.p3d", _p vectorAdd [0, 0, 1], true];
        private _seen = lineIntersectsSurfaces [_p vectorAdd [0, 0, 4], _p vectorAdd [0, 0, -1], player, objNull, true, 16, "GEOM", "VIEW"];
        private _drawn = { !isNull (_x select 2) } count _seen;
        private _hit = [_p vectorAdd [0, 0, 4], _p vectorAdd [0, 0, -1]] call agh_fnc_edgeRay;
        { deleteVehicle _x } forEach _objs;
        agh_edge_ignore = objNull;
        [_p, _clear param [0, []], _hit param [0, []], isNull (_hit param [2, objNull]), _drawn]
    }] call skd_fnc_on;
    ["the ground below, the ray's hit with nothing drawn, its hit with the rope and hooks drawn, whether that is the terrain, the drawn objects on the line", _r] call skd_fnc_evidence;
    [_r select 4, ">=", 5, "the line meets the drawn objects"] call skd_fnc_expect;
    [_r select 3, "==", true, "the ray finds the terrain, not a drawn object"] call skd_fnc_expect;
    [abs (((_r select 2) param [2, 0]) - ((_r select 0) select 2)), "<", 0.05, "at the ground's height"] call skd_fnc_expect;
}] call skd_fnc_step;
