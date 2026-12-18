// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [blocks] call agh_fnc_physBlocks: the world of the rope prototype (prototypes/rope/src/physics/world.js) as a
// world of agh_fnc_physStep, [touch, cutsLip, blocks]: flat ground at z = 0 and upright blocks, each
// [x0, x1, y0, y1, z0, z1], whose climbed face is y = y1 and whose top is z = z1. It is what SPK-10's port
// check steps the prototype's scenes in; the game's own world is agh_fnc_physCells.
#include "..\script_component.hpp"

params ["_blocks"];

// [blocks, p, from, r] call touch: where a point of radius r stands against the world: [] when it touches
// nothing, else [new position, normal]. `from` is where it was a step ago, which tells the side it came from.
private _touch = {
    params ["_bs", "_p", "_from", "_r"];
    _p params ["_px", "_py", "_pz"];
    private _hit = [];
    {
        _x params ["_x0", "_x1", "_y0", "_y1", "_z0", "_z1"];
        if (_px > _x0 - _r && { _px < _x1 + _r } && { _py > _y0 - _r } && { _py < _y1 + _r } && { _pz < _z1 + _r } && { _pz > _z0 - _r }) exitWith {
            private _out = _y1 + _r - _py;
            private _up = _z1 + _r - _pz;
            private _left = _px - (_x0 - _r);
            private _right = _x1 + _r - _px;
            // The face it came from, else the nearest one.
            _hit = call {
                if ((_from select 1) >= _y1 + _r - 0.001) exitWith { [[_px, _y1 + _r, _pz], [0, 1, 0]] };
                if ((_from select 2) >= _z1 + _r - 0.001) exitWith { [[_px, _py, _z1 + _r], [0, 0, 1]] };
                private _least = _out min _up min _left min _right;
                if (_least == _out) exitWith { [[_px, _y1 + _r, _pz], [0, 1, 0]] };
                if (_least == _up) exitWith { [[_px, _py, _z1 + _r], [0, 0, 1]] };
                if (_least == _left) exitWith { [[_x0 - _r, _py, _pz], [-1, 0, 0]] };
                [[_x1 + _r, _py, _pz], [1, 0, 0]]
            };
        };
    } forEach _bs;
    if (_hit isNotEqualTo []) exitWith {
        if (((_hit select 0) select 2) < _r) then { (_hit select 0) set [2, _r] };
        _hit
    };
    if (_pz < _r) exitWith { [[_px, _py, _r], [0, 0, 1]] };
    []
};

// [blocks, a, b, r] call cutsLip: where a piece of rope from a to b cuts the corner of a lip: [] or [the way
// out, depth, share of b, the normal the corner holds the rope's ends by].
private _cuts = {
    params ["_bs", "_a", "_b", "_r"];
    private _res = [];
    {
        _x params ["_x0", "_x1", "", "_y1", "", "_z1"];
        private _cy = _y1 + _r;
        private _cz = _z1 + _r;
        private _aOver = (_a select 1) < _cy && { (_a select 2) >= _cz - 0.02 };
        private _bOver = (_b select 1) < _cy && { (_b select 2) >= _cz - 0.02 };
        private _aDown = (_a select 2) < _cz && { (_a select 1) >= _cy - 0.02 };
        private _bDown = (_b select 2) < _cz && { (_b select 1) >= _cy - 0.02 };
        if (((_aOver && _bDown) || { _bOver && _aDown }) && { ((_a select 0) min (_b select 0)) < _x1 } && { ((_a select 0) max (_b select 0)) > _x0 }) then {
            private _uy = (_b select 1) - (_a select 1);
            private _uz = (_b select 2) - (_a select 2);
            private _l = sqrt (_uy * _uy + _uz * _uz);
            if (_l > 0.0001) then {
                private _ny = -_uz / _l;
                private _nz = _uy / _l;
                if (_ny + _nz < 0) then { _ny = -_ny; _nz = -_nz };
                private _depth = (_cy - (_a select 1)) * _ny + (_cz - (_a select 2)) * _nz;
                if (_depth > 0) then {
                    private _t = ((((_cy - (_a select 1)) * _uy + (_cz - (_a select 2)) * _uz) / (_l * _l)) max 0) min 1;
                    // Rope that bends right at the corner presses on it half way between the top and the face.
                    private _near = ((_t min (1 - _t)) * _l) < AGH_PHYS_CORNER;
                    _res = [[0, _ny, _nz], _depth, _t, [[0, _ny, _nz], [0, sqrt 0.5, sqrt 0.5]] select _near];
                };
            };
        };
        if (_res isNotEqualTo []) exitWith {};
    } forEach _bs;
    _res
};

[_touch, _cuts, _blocks]
