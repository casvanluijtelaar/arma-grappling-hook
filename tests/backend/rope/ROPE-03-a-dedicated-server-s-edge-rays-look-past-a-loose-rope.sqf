// @check ROPE-03 A dedicated server's edge rays look past the game's rope of a loose rope lying on the surface they probe
// @tags backend backend-m06 backend-rope ROPE-03 ROPE-11 M06-002
// @setups dedicated-hc-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03 with ROPE-11, finding M06-002 (docs/thrown-hook.md, "The edge finder"). The engine puts a loose rope on
// every machine, a dedicated server too, which moves its free end itself; when a hook touches, its rope lies by the
// touched point and back over the lip it came over, where the server's edge finder walks and probes. On the server, a
// loose rope's end, the mod's agh_loose_end, with the game's rope of 10 m, falls onto open ground and lies there:
// agh_fnc_edgeRay straight down through each of its segments, from 1 m above it to 1 m below the ground, finds the
// ground under it, as with no rope there.

["the server's ray down through each segment of a loose rope lying on the ground finds the ground", {
    private _r = ["server", {
        params ["_u"];
        private _p = (getPosASL _u) vectorAdd [0, -20, 0];
        _p set [2, (getTerrainHeightASL _p) + 2];
        private _end = createVehicle ["agh_loose_end", ASLToATL _p, [], 0, "CAN_COLLIDE"];
        _end allowDamage false;
        _end setPosASL _p;
        private _rope = ropeCreate [_end, [0, 0, 0], 10];
        private _t = diag_tickTime;
        waitUntil { (diag_tickTime - _t > 4 && { vectorMagnitude velocity _end < 0.05 }) || { diag_tickTime - _t > 15 } };
        agh_edge_ignore = _u;
        private _rays = 0;
        private _met = 0;
        private _ground = 0;
        private _worst = 0;
        {
            private _s = getPosASL _x;
            private _a = _s vectorAdd [0, 0, 1];
            private _b = [_s select 0, _s select 1, (getTerrainHeightASL _s) - 1];
            _rays = _rays + 1;
            private _seen = lineIntersectsSurfaces [_a, _b, _u, objNull, true, 16, "GEOM", "VIEW"];
            if ((_seen findIf { (_x select 2) in ropeSegments _rope }) >= 0) then { _met = _met + 1 };
            private _hit = [_a, _b] call agh_fnc_edgeRay;
            private _off = abs (((_hit param [0, [0, 0, -1e9]]) select 2) - getTerrainHeightASL _s);
            _worst = _worst max _off;
            if (isNull (_hit param [2, objNull]) && { _off < 0.05 }) then { _ground = _ground + 1 };
        } forEach ropeSegments _rope;
        agh_edge_ignore = objNull;
        private _models = [];
        { _models pushBackUnique ((getModelInfo _x) select 0) } forEach ropeSegments _rope;
        ropeDestroy _rope;
        deleteVehicle _end;
        [hasInterface, _rays, _met, _ground, _worst, _models]
    }, [["p1"] call skd_fnc_player], 30] call skd_fnc_on;
    ["the server has a player, rays cast, rays that meet a segment, rays that find the ground, worst height off the ground m, the segments' models", _r] call skd_fnc_evidence;
    [_r select 0, "==", false, "the server is dedicated and draws nothing"] call skd_fnc_expect;
    [_r select 1, ">=", 10, "the rope lies in segments"] call skd_fnc_expect;
    [_r select 2, ">=", 1, "the rays meet the rope's segments"] call skd_fnc_expect;
    [_r select 3, "==", _r select 1, "every ray finds the ground under the rope"] call skd_fnc_expect;
}] call skd_fnc_step;
