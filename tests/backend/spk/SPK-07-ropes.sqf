// @check SPK-07 Ropes laid over every target of ROPE-03, a balcony, a railing, a pitched roof, a tower on legs and a wall under 0.2 m, at three spacings: none through anything solid, hooks caught, climbers faced to the wall
// @tags backend backend-m14 backend-rope SPK-07 ROPE-10 ROPE-03 PERF-06
// @setups sp-cba dedicated-hc-cba
// @timeout 1800

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-07 step 4 (plan/implementation-plan.md, section 4). The same throws every run, computed (backend_lay, "throws" and
// "fly"), are laid by agh_fnc_layAdvance as the server's queue does, at 0.25, 0.5 and 1 m between rays. A throw is
// expected to catch where it is aimed at an edge the oracle found, touches the target within 0.6 m of its aim, and the
// target is one a hook holds on. What a rope passes through is kept with the object, its thickness and whether the
// trace looks past it (a fence, a tree, what moves); through a fence or a railing thinner than 0.1 m does not count.

call skd_lib_backend_lay;
private _objs = [];
private _throws = [];
["the targets and the throws at them", {
    _objs = [bk_lay get "targets"] call (bk_lay get "row");
    private _lips = [];
    {
        _x params ["_o", "_cls", "_target"];
        private _n = _forEachIndex;
        private _bare = false;
        isNil { _lips pushBack [_cls, ([_o] call (bk_lay get "lips")) apply { [((_x select 0) select 2) - getTerrainHeightASL (_x select 0), _x select 1] }] };
        _bare = ((_lips select -1) select 1) isEqualTo [];
        private _all = [_o] call (bk_lay get "throws");
        {
            _x params ["_from", "_aim", "_up", "_what", "_lip", "_yaw"];
            private _f = [];
            isNil { _f = [_from, _aim, _up] call (bk_lay get "fly") };
            if (_f isEqualTo []) then { continue };
            private _expect = !_bare && { _what != "over" } && { (_f select 0) distance _aim < 0.6 } && { (_f select 3) isEqualTo _o } && { [_o] call agh_fnc_isEdgeHost };
            private _old = false;
            if (_expect) then { isNil { _old = ([_f select 0, _f select 2, _from, objNull, _f select 3] call agh_fnc_findEdge) select 0 } };
            _throws pushBack [_n, _from, _f, _what, _lip, _yaw, _expect, _old];
        } forEach _all;
    } forEach _objs;
    ["each target's lips: m above the ground, outward", _lips] call skd_fnc_evidence;
    ["throws", count _throws] call skd_fnc_evidence;
    [count _throws, ">=", 300, "at least 300 throws"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    private _spacing = _x;
    [format ["%1 m between rays", _spacing], {
        private _rows = _objs apply { [_x select 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] };
        private _through = [];
        private _wide = [];
        private _missed = [];
        private _off = [];
        private _noFace = [];
        private _bends = [0, 0, 0, 0, 0];
        private _sum = 0;
        private _most = 0;
        private _units = [0, 0];
        private _unitMs = [0, 0];
        private _parts = 0;
        private _fire = 0;
        {
            _x params ["_n", "_from", "_f", "_what", "_lip", "_yaw", "_expect", "_old"];
            private _id = _forEachIndex;
            isNil {
                ([_from, _f, _spacing] call (bk_lay get "lay")) params ["_l", "_ms", "_turn"];
                private _row = _rows select _n;
                private _add = { params ["_i", "_v"]; _row set [_i, (_row select _i) + _v] };
                [1, 1] call _add;
                (_l get "result") params [["_c", []], ["_spare", 0], ["_p", []]];
                if (_expect) then {
                    [2, 1] call _add;
                    if (_l get "caught") then { [3, 1] call _add } else { _missed pushBack [_id, (_rows select _n) select 0, _what, _lip, _yaw, _f select 0] };
                    if (_old) then { [4, 1] call _add };
                };
                [5, _l get "rays"] call _add;
                _row set [6, (_row select 6) max (_l get "rays")];
                [7, _ms] call _add;
                _row set [8, (_row select 8) max _ms];
                _most = _most max _turn;
                _units = [(_units select 0) + (_l get "units"), (_units select 1) max (_l get "units")];
                _unitMs = [(_unitMs select 0) + _ms, 0];
                { _sum = _sum + (_x select 0) + 2 * (_x select 1) + 3 * (_x select 2) - 3 * getTerrainHeightASL _x } forEach _c;
                private _t = [_c, _l get "past"] call (bk_lay get "through");
                private _solid = _t select { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } };
                if (_t isNotEqualTo []) then {
                    [9, 1] call _add;
                    if (_solid isNotEqualTo []) then {
                        [10, 1] call _add;
                        _through pushBack [_id, (_rows select _n) select 0, _what, _lip, _yaw, _l get "caught", _solid apply { [_x select 0, _x select 2, _x select 3] }, _c];
                    } else {
                        private _thin = _t select 0;
                        _wide pushBack [_id, (_rows select _n) select 0, _what, _lip, _yaw, _thin select 2, _thin select 3, _thin select 4];
                    };
                };
                if (([_c, _l get "past", "FIRE"] call (bk_lay get "through")) findIf { !(_x select 4) } >= 0) then { _fire = _fire + 1 };
                {
                    _parts = _parts + 1;
                    private _w = [_c, _x] call (bk_lay get "facingOff");
                    if (_w >= 0) then {
                        _off pushBack [_w, _id, (_rows select _n) select 0, _x];
                    } else { _noFace pushBack [_id, (_rows select _n) select 0, _x, _what] };
                } forEach _p;
                {
                    private _b = _x;
                    private _k = [10, 20, 45, 80, 181] findIf { _b < _x };
                    _bends set [_k, (_bends select _k) + 1];
                } forEach ([_c] call (bk_lay get "bends"));
            };
        } forEach _throws;
        _off sort false;
        private _wanted = 0;
        private _caught = 0;
        private _old = 0;
        { _wanted = _wanted + (_x select 2); _caught = _caught + (_x select 3); _old = _old + (_x select 4) } forEach _rows;
        ["target, throws, expected to catch, caught, caught by today's edge check, rays mean, rays most, trace ms mean, ms most, through anything, through something solid", _rows apply {
            private _r = +_x;
            private _k = 1 max (_r select 1);
            _r set [5, (_r select 5) / _k];
            _r set [7, (_r select 7) / _k];
            _r
        }] call skd_fnc_evidence;
        ["ropes through something solid: throw, target, aim, lip, yaw, caught, [where, model, thickness], corners", _through] call skd_fnc_evidence;
        ["ropes through a fence or something under 0.1 m: throw, target, aim, lip, yaw, model, thickness, looked past", _wide] call skd_fnc_evidence;
        ["expected to catch and did not: throw, target, aim, lip, yaw, touched", _missed] call skd_fnc_evidence;
        ["upright parts, those with no wall near them, the ten facings furthest off", [_parts, _noFace, _off select [0, 10], { (_x select 0) <= 10 } count _off, count _off]] call skd_fnc_evidence;
        ["corners by the angle they turn: under 10, 20, 45, 80 and over", _bends] call skd_fnc_evidence;
        ["ropes that meet the fire geometry", _fire] call skd_fnc_evidence;
        ["units of work a rope mean and most, most in one turn of 24, microseconds a unit, the sum of all corners", [(_units select 0) / count _throws, _units select 1, _most, (_unitMs select 0) * 1000 / (_units select 0), _sum]] call skd_fnc_evidence;
        [(count _through) / count _throws, "<=", 0.01, "at most one rope in a hundred through something solid"] call skd_fnc_expect;
        [_caught / (_wanted max 1), ">=", 0.95, "at least 95% of the landings at an edge catch"] call skd_fnc_expect;
        [_off select { (_x select 0) > 10 }, "==", [], "every facing within 10 degrees of the wall"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [0.25, 0.5, 1];
