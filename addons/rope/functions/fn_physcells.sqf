// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [centreASL, radius] call agh_fnc_physCells: the game's world as a world of agh_fnc_physStep, [touch, cutsLip,
// data], for one rope or loose rope (C4, C18, ROPE-10). Found once per rope: the buildings, rocks, walls and
// other static objects within the radius of the centre, with the box each takes up, and the top of the highest.
// Below that top, the solid each column of AGH_PHYS_CELL across holds is found once, the first time a point of
// the rope comes into it inside an object's box, by one ray down and one ray up on the geometry LOD (the view
// LOD where a model has none), as the edge finder looks (ROPE-03): every surface the ray down meets is a top,
// every one the ray up meets an underside, and between an underside and the top above it lies solid, as under
// the ground. Players, vehicles, trees, bushes and the mod's own objects are no part of it (ROPE-10). The data
// keeps how many columns it has looked at and the ms its rays took.
#include "..\script_component.hpp"

params ["_centre", "_radius"];

private _objs = (nearestObjects [ASLToAGL _centre, [], _radius, false, true]) select {
    !(_x isKindOf "AllVehicles") && { !(_x isKindOf "agh_anchor") } && { !(_x isKindOf "agh_hook_holder") }
    && { private _m = toLower ((getModelInfo _x) select 1); _m isNotEqualTo "" && { (_m find "plants") < 0 } && { (_m find "rope.p3d") < 0 } }
};
private _boxes = [];
private _top = (_centre select 2) - 1000;
{
    (boundingBoxReal _x) params ["_lo", "_hi"];
    private _o = _x;
    private _cs = [];
    {
        _cs pushBack (_o modelToWorldWorld _x);
    } forEach [
        [_lo select 0, _lo select 1, _lo select 2], [_hi select 0, _lo select 1, _lo select 2],
        [_lo select 0, _hi select 1, _lo select 2], [_hi select 0, _hi select 1, _lo select 2],
        [_lo select 0, _lo select 1, _hi select 2], [_hi select 0, _lo select 1, _hi select 2],
        [_lo select 0, _hi select 1, _hi select 2], [_hi select 0, _hi select 1, _hi select 2]
    ];
    private _xs = _cs apply { _x select 0 };
    private _ys = _cs apply { _x select 1 };
    private _zs = _cs apply { _x select 2 };
    private _zHi = selectMax _zs;
    _boxes pushBack [(selectMin _xs) - 0.3, (selectMax _xs) + 0.3, (selectMin _ys) - 0.3, (selectMax _ys) + 0.3, _zHi + 0.3];
    _top = _top max (_zHi + 0.3);
} forEach _objs;

private _data = createHashMapFromArray [
    ["objs", _objs], ["boxes", _boxes], ["top", _top],
    ["cells", createHashMap], ["rays", 0], ["rayMs", 0]
];

// [data, x, y] call column: the column at x, y: [terrain height, [[underside, top], ...]], found once.
private _column = {
    params ["_d", "_px", "_py"];
    private _key = [floor (_px / AGH_PHYS_CELL), floor (_py / AGH_PHYS_CELL)];
    private _cells = _d get "cells";
    private _c = _cells get _key;
    if (!isNil "_c") exitWith { _c };
    private _cx = ((_key select 0) + 0.5) * AGH_PHYS_CELL;
    private _cy = ((_key select 1) + 0.5) * AGH_PHYS_CELL;
    private _ground = getTerrainHeightASL [_cx, _cy];
    private _in = (_d get "boxes") findIf { _cx > (_x select 0) && { _cx < (_x select 1) } && { _cy > (_x select 2) } && { _cy < (_x select 3) } } >= 0;
    _c = [_ground, []];
    if (_in) then {
        private _t0 = diag_tickTime;
        private _objs = _d get "objs";
        private _hiZ = (_d get "top") + 1;
        private _ok = { private _o = _x select 2; !isNull _o && { _o in _objs } };
        private _tops = ((lineIntersectsSurfaces [[_cx, _cy, _hiZ], [_cx, _cy, _ground], objNull, objNull, true, 16, "GEOM", "VIEW", false]) select _ok) apply { (_x select 0) select 2 };
        private _unders = ((lineIntersectsSurfaces [[_cx, _cy, _ground + 0.01], [_cx, _cy, _hiZ], objNull, objNull, true, 16, "GEOM", "VIEW", false]) select _ok) apply { (_x select 0) select 2 };
        _tops sort true;
        _unders sort true;
        // From the bottom up: each underside closes the solid under it at the top below it, and the lowest top
        // with no underside under it stands on the ground.
        private _solid = [];
        private _lo = _ground;
        {
            private _t = _x;
            private _u = _unders select { _x <= _t + 0.001 && { _x >= _lo - 0.001 } };
            private _bottom = if (_u isEqualTo []) then { _lo } else { selectMax _u };
            if (_t > _bottom + 0.001) then { _solid pushBack [_bottom, _t] };
            _lo = _t;
        } forEach _tops;
        _c = [_ground, _solid];
        _d set ["rays", (_d get "rays") + 2];
        _d set ["rayMs", (_d get "rayMs") + 1000 * (diag_tickTime - _t0)];
    };
    _cells set [_key, _c];
    _c
};
_data set ["column", _column];

// [data, p, from, r] call touch: where a point of radius r stands against the world: [] when it touches
// nothing, else [new position, normal]. `from`, where it was a step ago, tells the side it came from: from
// above it lies on the top, from below under the underside, from the side it is put back across the column's
// side it came through.
private _touch = {
    params ["_d", "_p", "_from", "_r"];
    _p params ["_px", "_py", "_pz"];
    private _col = if (_pz > (_d get "top") + _r) then { [getTerrainHeightASL [_px, _py], []] } else { [_d, _px, _py] call (_d get "column") };
    _col params ["_ground", "_solid"];
    private _hit = [];
    {
        _x params ["_lo", "_hi"];
        if (_pz > _lo - _r && { _pz < _hi + _r }) exitWith {
            private _fz = _from select 2;
            _hit = call {
                if (_fz >= _hi + _r - 0.001) exitWith { [[_px, _py, _hi + _r], [0, 0, 1]] };
                if (_fz <= _lo - _r + 0.001 && { _lo > _ground + 0.01 }) exitWith { [[_px, _py, _lo - _r], [0, 0, -1]] };
                private _fc = [_d, _from select 0, _from select 1] call (_d get "column");
                private _fromIn = ((_fc select 1) findIf { _fz > (_x select 0) - _r && { _fz < (_x select 1) + _r } }) >= 0;
                private _dx = (_from select 0) - _px;
                private _dy = (_from select 1) - _py;
                if (_fromIn || { abs _dx + abs _dy < 0.000001 }) exitWith { [[_px, _py, _hi + _r], [0, 0, 1]] };
                // Back across the side of the column it came through, the one its way back crosses first.
                private _x0 = (floor (_px / AGH_PHYS_CELL)) * AGH_PHYS_CELL;
                private _y0 = (floor (_py / AGH_PHYS_CELL)) * AGH_PHYS_CELL;
                private _tx = if (_dx > 0) then { (_x0 + AGH_PHYS_CELL - _px) / _dx } else { if (_dx < 0) then { (_x0 - _px) / _dx } else { 1e9 } };
                private _ty = if (_dy > 0) then { (_y0 + AGH_PHYS_CELL - _py) / _dy } else { if (_dy < 0) then { (_y0 - _py) / _dy } else { 1e9 } };
                if (_tx <= _ty) then {
                    private _nx = [-1, 1] select (_dx > 0);
                    [[[_x0 - _r, _x0 + AGH_PHYS_CELL + _r] select (_dx > 0), _py + _dy * _tx, _pz], [_nx, 0, 0]]
                } else {
                    private _ny = [-1, 1] select (_dy > 0);
                    [[_px + _dx * _ty, [_y0 - _r, _y0 + AGH_PHYS_CELL + _r] select (_dy > 0), _pz], [0, _ny, 0]]
                }
            };
        };
    } forEach _solid;
    if (_hit isNotEqualTo []) exitWith { _hit };
    if (_pz < _ground + _r) exitWith { [[_px, _py, _ground + _r], [0, 0, 1]] };
    []
};

// [data, a, b, r] call cutsLip: where a piece of rope from a to b cuts the corner of a lip: [] or [the way out,
// depth, share of b, the normal the corner holds the rope's ends by]. Its middle inside a solid that neither end
// is in is a corner the piece cuts; it is lifted off it across the piece, in the upright plane through it.
private _cuts = {
    params ["_d", "_a", "_b", "_r"];
    private _m = (_a vectorAdd _b) vectorMultiply 0.5;
    if ((_m select 2) > (_d get "top") + _r) exitWith { [] };
    ([_d, _m select 0, _m select 1] call (_d get "column")) params ["", "_solid"];
    private _i = _solid findIf { (_m select 2) > (_x select 0) && { (_m select 2) < (_x select 1) + _r } };
    if (_i < 0) exitWith { [] };
    private _hi = (_solid select _i) select 1;
    // A lip's corner: the piece reaches over the top it cuts, and neither end lies in a solid. A piece along a
    // face, under the top, is the touch's to hold off by its points.
    if (((_a select 2) max (_b select 2)) < _hi + _r - 0.001) exitWith { [] };
    private _inside = {
        params ["_p"];
        ([_d, _p select 0, _p select 1] call (_d get "column")) params ["", "_s"];
        (_s findIf { (_p select 2) > (_x select 0) - _r + 0.001 && { (_p select 2) < (_x select 1) + _r - 0.001 } }) >= 0
    };
    if (([_a] call _inside) || { [_b] call _inside }) exitWith { [] };
    private _u = _b vectorDiff _a;
    private _l = vectorMagnitude _u;
    private _uh = sqrt ((_u select 0) ^ 2 + (_u select 1) ^ 2);
    if (_l < 0.0001 || { _uh < 0.05 * _l }) exitWith { [] };
    private _nz = _uh / _l;
    private _s = -(_u select 2) / (_l * _uh);
    private _n = [(_u select 0) * _s, (_u select 1) * _s, _nz];
    private _depth = (_hi + _r - (_m select 2)) * _nz;
    if (_depth <= 0) exitWith { [] };
    [_n, _depth, 0.5, _n]
};

[_touch, _cuts, _data]
