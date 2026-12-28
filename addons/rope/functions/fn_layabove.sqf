// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [touchedASL, normal, originASL, along, options, solid, past, ignore] call agh_fnc_layAbove: the lip above a face a
// hook hit, no higher than the catch height, as [s, height, end, rays] in the plane of the throw, or [-1, 0, 0, rays]
// (lipAbove of the prototype, SPK-07). The arc never passes over it, so the trace does not see it; end is how far along
// the throw the open air under the lip reaches, where the trace ends. along is the throw's direction across the
// ground; at a throw at an angle to the face, the steps are longer by the slant, so they reach as deep behind the face
// as straight on. Under an eave or a slab that leans out over the hook by no more than 0.6 m, the lip is its edge, found
// by halving the gap between the open air and its top. A face that leans out as it rises, as the rim of
// Land_Cargo_HQ_V1_F, ends further out than the hook, on a top that may be too narrow for those steps: that is looked
// for down along the inside of the face.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_p", "_n", "_origin", "_along", "_o", "_solid", "_past", "_ign"];
private _level = _o get "level";
private _drop = _o get "drop";
private _z = _p select 2;
private _high = _z + (_o get "catchHeight");
// Where something stands over the ledge the face ends on, the look goes in under it, lower.
private _highs = [_high, _z + 0.7, _z + 0.35];
private _flat = vectorNormalized [_n select 0, _n select 1, 0];
private _slant = if (_n select 2 < -0.9) then { 1 } else { 1 / ((-(_flat vectorDotProduct _along)) max 0.25) };
private _rays = 0;
private _hit = [];
private _lip = [];
// Steps out from the hook, until nothing leans out over it.
private _backs = [0.05, 0.3, 0.6];
if (_n select 2 <= -0.5) then { _backs = [0.3, 0.6] };
{
    if (_lip isNotEqualTo []) exitWith {};
    _high = _x;
    {
        private _back = _x * _slant;
        private _out = _p vectorAdd (_along vectorMultiply -_back);
        private _outHigh = [_out select 0, _out select 1, _high];
        LAY_RAY(_hit,_out,_outHigh);
        _rays = _rays + 1;
        if (_hit isNotEqualTo []) then { continue };
        private _leans = _x > 0.05;
        private _ins = [0.03, 0.1, 0.3, 0.6];
        if (_leans && { _n select 2 < -0.05 } && { _n select 2 > -0.5 }) then {
            private _lean = (_high - _z) * -(_n select 2) / vectorMagnitude [_n select 0, _n select 1, 0];
            private _foot = _p vectorAdd (_along vectorMultiply (0.03 * _slant));
            private _head = _p vectorAdd (_along vectorMultiply ((0.03 - _lean) * _slant));
            _head set [2, _high];
            LAY_RAY(_hit,_head,_foot);
            _rays = _rays + 1;
            if (_hit isNotEqualTo []) then { _ins = [(((_hit select 0) vectorDiff _p) vectorDotProduct _along) / _slant] + _ins };
        };
        {
            private _in = _x * _slant;
            private _x0 = _p vectorAdd (_along vectorMultiply _in);
            private _top = [_x0 select 0, _x0 select 1, _high];
            LAY_RAY(_hit,_outHigh,_top);
            _rays = _rays + 1;
            // The face runs on higher than the hook reaches.
            if (_hit isNotEqualTo []) exitWith {};
            LAY_RAY(_hit,_top,_x0);
            _rays = _rays + 1;
            // A face that leans back is looked at further in.
            if (_hit isNotEqualTo [] && { ((_hit select 1) select 2) >= _level }) exitWith {
                private _h = (_hit select 0) select 2;
                private _edge = _in;
                private _open = -_back;
                if (_leans) then {
                    // Between the open air and the top over the hook lies the edge.
                    private _a = [];
                    private _b = [];
                    for "_i" from 1 to 6 do {
                        private _mid = (_open + _edge) / 2;
                        _a = _p vectorAdd (_along vectorMultiply _mid);
                        _b = [_a select 0, _a select 1, _high];
                        LAY_RAY(_hit,_b,_a);
                        _rays = _rays + 1;
                        if (_hit isEqualTo []) then { _open = _mid } else { _edge = _mid; _h = (_hit select 0) select 2 };
                    };
                    _out = _p vectorAdd (_along vectorMultiply _open);
                } else {
                    private _a = [_out select 0, _out select 1, _h - 0.02];
                    private _b = [_x0 select 0, _x0 select 1, _h - 0.02];
                    LAY_RAY(_hit,_a,_b);
                    _rays = _rays + 1;
                    if (_hit isNotEqualTo []) then { _edge = ((_hit select 0) vectorDiff _p) vectorDotProduct _along };
                };
                private _low = _out vectorAdd [0, 0, -_drop];
                LAY_RAY(_hit,_out,_low);
                _rays = _rays + 1;
                // The foot of a face that leans out below the hook is no step: the drop is looked for clear of it.
                if (_hit isNotEqualTo [] && { ((_hit select 1) select 2) < _level }) then {
                    private _off = _out vectorAdd (_along vectorMultiply (-0.3 * _slant));
                    _low = _off vectorAdd [0, 0, -_drop];
                    LAY_RAY(_hit,_off,_low);
                    _rays = _rays + 1;
                };
                // Nor is a ledge that stands out past the lip by less than the top depth: it is part of the face.
                if (_hit isNotEqualTo [] && { _h - ((_hit select 0) select 2) < _drop }) then {
                    private _off = _out vectorAdd (_along vectorMultiply (-agh_edgeTopDepth * _slant));
                    _low = _off vectorAdd [0, 0, -_drop];
                    LAY_RAY(_hit,_off,_low);
                    _rays = _rays + 1;
                };
                // A top nearer than the drop below: a step, not an edge.
                if (_hit isNotEqualTo [] && { _h - ((_hit select 0) select 2) < _drop }) exitWith {};
                private _s = (_p vectorDiff _origin) vectorDotProduct _along;
                _lip = [_s + _edge, _h, _s + _open];
            };
        } forEach _ins;
        // A throw at a slant to a narrow face, a wall's end, runs past the top behind it: that is looked for straight in,
        // and the hook holds where it touched.
        if (_lip isEqualTo [] && { _slant > 1.02 } && { !_leans }) then {
            {
                private _x0 = _p vectorAdd (_flat vectorMultiply -_x);
                private _top = [_x0 select 0, _x0 select 1, _high];
                private _free = _p vectorAdd (_flat vectorMultiply 0.05);
                private _freeHigh = [_free select 0, _free select 1, _high];
                LAY_RAY(_hit,_freeHigh,_top);
                _rays = _rays + 1;
                if (_hit isNotEqualTo []) exitWith {};
                LAY_RAY(_hit,_top,_x0);
                _rays = _rays + 1;
                if (_hit isNotEqualTo [] && { ((_hit select 1) select 2) >= _level }) exitWith {
                    private _h = (_hit select 0) select 2;
                    private _low = _free vectorAdd [0, 0, -_drop];
                    LAY_RAY(_hit,_free,_low);
                    _rays = _rays + 1;
                    if (_hit isNotEqualTo [] && { _h - ((_hit select 0) select 2) < _drop }) exitWith {};
                    private _s = (_p vectorDiff _origin) vectorDotProduct _along;
                    _lip = [_s, _h, _s - _back];
                };
            } forEach [0.03, 0.3, 0.6];
        };
        if (true) exitWith {};
    } forEach _backs;
} forEach _highs;
if (_lip isEqualTo []) then { [-1, 0, 0, _rays] } else { _lip + [_rays] }
