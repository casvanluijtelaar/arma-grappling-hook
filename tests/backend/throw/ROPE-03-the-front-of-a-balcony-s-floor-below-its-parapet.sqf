// @check ROPE-03 A hook that touches the front of a balcony's floor finds the lip on the parapet's top at every height up to the catch height, judged to 0.05 m, and none from lower
// @tags backend backend-m06 backend-throw ROPE-03 US-025 M06-017
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03 and finding M06-017 (docs/thrown-hook.md, "The edge finder"). Land_i_House_Big_02_V1_F stands on VR facing
// north; the parapet of its balconies stands about 0.93 m above their floor's front edge. On the geometry LOD the floor
// stands 1 cm out from the parapet and a slit of some 3 mm lies between them, and the engine reports a hook's touch
// on the front some centimetres behind it, so an arrival can meet the floor's top on that centimetre or go into the
// slit. The server's edge check runs on touches of the front at every 2 mm of its height, arriving falling, level and
// rising, straight on and 45 degrees either side. Every touch with the parapet's top at most 1.05 m above finds the lip
// on it: the catch height, 1 m, judged to 0.05 m, less 5 mm for what the check itself measures. From 1.07 m down none does.

private _house = ["Land_i_House_Big_02_V1_F", [130, 130, getTerrainHeightASL [130, 130]], 0] call skd_fnc_create;
_house enableSimulationGlobal false;
private _o = getPosASL _house;

{
    _x params ["_name", "_way"];
    [format ["touches of the front of the %1 balcony's floor", _name], {
        // The front as a hook meets it, 0.96 m below about where the parapet's top is, and the parapet's top there.
        private _z = (_o select 2) + 4.52;
        private _ray = {
            params ["_a", "_b", "_lods"];
            (lineIntersectsSurfaces ([_a, _b, objNull, objNull, true, 1] + _lods)) param [0, []]
        };
        private _front = [[_o select 0, (_o select 1) + _way * 9, _z - 0.96], [_o select 0, _o select 1, _z - 0.96], ["FIRE", "GEOM"]] call _ray;
        [_front isNotEqualTo [], "==", true, "a hook meets the front of the floor"] call skd_fnc_expect;
        private _y = (_front select 0) select 1;
        private _geom = [[_o select 0, (_o select 1) + _way * 9, _z - 0.5], [_o select 0, _o select 1, _z - 0.5], ["GEOM", "VIEW"]] call _ray;
        private _in = ((_geom select 0) select 1) - _way * 0.03;
        private _top = (([[_o select 0, _in, _z + 1], [_o select 0, _in, _z - 3], ["GEOM", "VIEW"]] call _ray) select 0) select 2;
        ["the front's y and the parapet's front and top, from the house", [_y - (_o select 1), _in - (_o select 1), _top - (_o select 2)]] call skd_fnc_evidence;
        [_top - (_o select 2), "~=", [4.52, 0.05], "the parapet's top"] call skd_fnc_expect;
        private _missed = [];
        private _caught = [];
        private _n = 0;
        {
            private _up = _x;
            {
                private _a = vectorNormalized [_x, -_way, _up];
                // How much higher or lower the arrival met the front of the geometry LOD than the reported touch.
                for "_mm" from 936 to 1110 step 2 do {
                    private _p = [_o select 0, _y, _top - _mm / 1000];
                    ([_p, _a, _p vectorDiff (_a vectorMultiply 6), _house] call (call skd_lib_backend_lay get "catch")) params ["_found", "_why", "_lip"];
                    private _low = _mm / 1000 + 0.1 * abs _up;
                    private _high = _mm / 1000 - 0.1 * abs _up;
                    if (_low <= 1.045) then {
                        _n = _n + 1;
                        if (!_found || { abs ((_lip param [2, 0]) - _top) > 0.05 }) then { _missed pushBack [_up, _x, _mm, _why, _lip] };
                    };
                    if (_high >= 1.07 && { _found }) then { _caught pushBack [_up, _x, _mm, _lip] };
                };
            } forEach [-1, 0, 1];
        } forEach [-0.5, -0.2, 0, 0.05];
        ["touches with the parapet's top within reach", _n] call skd_fnc_evidence;
        [_missed, "==", [], "every touch within reach finds the lip on the parapet's top, [rise, side, mm below the top, reason, lip]"] call skd_fnc_expect;
        [_caught, "==", [], "no touch from lower finds an edge, [rise, side, mm below the top, lip]"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [["south", -1], ["north", 1]];
