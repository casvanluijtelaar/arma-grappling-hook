// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [trace, budget] call agh_fnc_layStep: goes on with a trace (agh_fnc_layNew) for about that many units of work, a
// unit being a ray with the script around it, and returns the units it took (SPK-07; the prototype's layAlong with
// its recursion written out as a stack, so that a frame can stop anywhere). Its phases:
//   begin     the surface under the flight's end
//   stretch   rays down from the arc every spacing, and between each two neighbours: the gap halved where the height
//             jumps, else a ray from hit to hit, and where it is blocked rays down at both sides of what stands there
//   catch     the profile simplified and the lip a hook at its end is dragged back to, which then ends it
//   before    with mustCatch, the stretch from the thrower up to what was looked at for the catch
//   corners   simplified, pulled taut, laid to its length from the hook, and its upright parts found
//   faces     a level ray into the face of each upright part, for the way a climber faces
//   done      result is [] with no rope, else [corners ASL from the hook on, length left over, parts], a part being
//             [first, last, facing, found]: indexes into the corners, the direction out over the drop in degrees and
//             whether a ray met the face; without one it is the way of the throw
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_t", "_budget"];
private _o = _t get "opts";
(_t get "plane") params ["_ox", "_oy", "_ux", "_uy"];
(_t get "arc") params ["_touch", "_height", "_m", "_k"];
private _ign = _t get "ign";
private _solid = _t get "solid";
private _past = _t get "past";
private _used = 0;
private _rays = 0;
private _hit = [];
private _from = [];
private _to = [];

// s call _down: the first surface under the arc there, [s, height]. One ray.
private _down = {
    private _x0 = _ox + _ux * _this;
    private _y0 = _oy + _uy * _this;
    private _d = _touch - _this;
    private _z = if (_d < 0) then { _height max (_t get "endZ") } else { _height - _d * (_m + _k * _d) };
    _from = [_x0, _y0, _z];
    _to = [_x0, _y0, (_z min (getTerrainHeightASL [_x0, _y0])) - 1];
    LAY_RAY(_hit,_from,_to);
    _rays = _rays + 1;
    [_this, if (_hit isEqualTo []) then { getTerrainHeightASL [_x0, _y0] } else { (_hit select 0) select 2 }]
};

private _going = true;
while { _going && { _used < _budget } } do {
    switch (_t get "phase") do {
        case "begin": {
            private _span = _t get "span";
            private _x0 = _ox + _ux * _span;
            private _y0 = _oy + _uy * _span;
            private _z = _t get "endZ";
            _from = [_x0, _y0, _z];
            _to = [_x0, _y0, (_z min (getTerrainHeightASL [_x0, _y0])) - 1];
            LAY_RAY(_hit,_from,_to);
            _rays = _rays + 1;
            _used = _used + 1;
            private _end = [_span, if (_hit isEqualTo []) then { _z } else { (_hit select 0) select 2 }];
            private _near = _t get "near";
            // start, end, how many spacings, how many are done
            _t set ["part", [_near, _end, (ceil ((_span - _near) / (_o get "spacing"))) max 1, -1]];
            _t set ["phase", "stretch"];
        };
        case "stretch": {
            private _profile = _t get "profile";
            private _stack = _t get "stack";
            private _part = _t get "part";
            _part params ["_start", "_end", "_n", "_i"];
            private _whole = (_end select 0) - _start;
            private _edge = _o get "edge";
            private _jump = _o get "jump";
            private _nudge = _o get "nudge";
            private _link = _o get "link";
            private _refine = _o get "refine";
            private _more = true;
            while { _more && { _used < _budget } } do {
                private _r0 = _rays;
                if (_stack isNotEqualTo []) then {
                    private _e = _stack deleteAt (count _stack - 1);
                    // A point goes into the profile; a gap, [point, point, depth], is looked into. What belongs in it is
                    // put on the stack last point first, so it comes off in order.
                    if (count _e == 2) exitWith { _profile pushBack _e };
                    _e params ["_a", "_b", "_depth"];
                    _a params ["_as", "_ah"];
                    _b params ["_bs", "_bh"];
                    private _ds = _bs - _as;
                    private _dh = abs (_bh - _ah);
                    if (_ds <= _edge || { _depth > LAY_DEPTH }) exitWith {};
                    if (_dh > _jump && { _dh > LAY_STEEP * _ds }) exitWith {
                        if (!_refine) exitWith {};
                        private _mid = ((_as + _bs) / 2) call _down;
                        _stack pushBack [_mid, _b, _depth + 1];
                        _stack pushBack _mid;
                        _stack pushBack [_a, _mid, _depth + 1];
                    };
                    if (!_link) exitWith {};
                    private _pa = [_ox + _ux * _as, _oy + _uy * _as, _ah + LAY_LIFT];
                    private _pb = [_ox + _ux * _bs, _oy + _uy * _bs, _bh + LAY_LIFT];
                    LAY_RAY(_hit,_pa,_pb);
                    _rays = _rays + 1;
                    if (_hit isEqualTo []) exitWith {};
                    // Something stands between them. Its near face is where this ray stopped, its far face where the one
                    // back does.
                    private _nearS = (((_hit select 0) select 0) - _ox) * _ux + (((_hit select 0) select 1) - _oy) * _uy;
                    LAY_RAY(_hit,_pb,_pa);
                    _rays = _rays + 1;
                    private _farS = if (_hit isEqualTo []) then { _nearS } else { (((_hit select 0) select 0) - _ox) * _ux + (((_hit select 0) select 1) - _oy) * _uy };
                    private _found = [];
                    private _last = _as;
                    {
                        if (_x > _last + _nudge / 2 && { _x < _bs }) then {
                            _found pushBack (_x call _down);
                            _last = _x;
                        };
                    } forEach [_nearS - _nudge, _nearS + _nudge, _farS - _nudge, _farS + _nudge];
                    private _inner = _found findIf { (_x select 0) >= _nearS };
                    for "_q" from (count _found - 1) to 0 step -1 do {
                        _stack pushBack (_found select _q);
                        if (_inner >= 0 && { _q == _inner + 1 } && { ((_found select _q) select 0) <= _farS }) then {
                            _stack pushBack [_found select _inner, _found select _q, _depth + 1];
                        };
                    };
                } else {
                    if (_i < 0) exitWith {
                        _profile pushBack (_start call _down);
                        _i = 0;
                    };
                    if (_i >= _n) exitWith { _more = false };
                    _i = _i + 1;
                    private _next = if (_i < _n) then { (_start + _whole * _i / _n) call _down } else { _end };
                    _stack pushBack _next;
                    _stack pushBack [_profile select -1, _next, 0];
                };
                _used = _used + _rays - _r0;
            };
            _part set [3, _i];
            if (!_more) then {
                private _tail = _t get "tail";
                if (_tail isNotEqualTo []) exitWith {
                    // The stretch before the catch ends on the first point of what was looked at for it.
                    _profile deleteAt (count _profile - 1);
                    _profile append _tail;
                    _t set ["simple", []];
                    _t set ["phase", "corners"];
                };
                private _lip = _t get "lip";
                if (_lip isNotEqualTo []) then {
                    _profile pushBack [((_end select 0) + _nudge) max (_lip select 0), _lip select 1];
                    _t set ["phase", "corners"];
                } else { _t set ["phase", "catch"] };
            };
        };
        case "catch";
        case "corners": {
            private _profile = _t get "profile";
            private _st = _t get "simple";
            if (_st isEqualTo []) then {
                private _keep = _profile apply { false };
                _keep set [0, true];
                _keep set [count _keep - 1, true];
                _st = [_profile, _keep, [[0, count _profile - 1]], [], _o get "tolerance"];
                _t set ["simple", _st];
            };
            if ((_st select 2) isNotEqualTo [] || { (_st select 3) isNotEqualTo [] }) exitWith {
                _used = _used + ((([_st, ((_budget - _used) max 1) * LAY_LOOKS] call agh_fnc_laySimplify) / LAY_LOOKS) max 1);
            };
            private _keep = _st select 1;
            private _at = [];
            { if (_x) then { _at pushBack _forEachIndex } } forEach _keep;
            private _corners = _at apply { _profile select _x };
            // What is left takes a while that goes with the corners, so it begins only in a frame with room for it.
            private _need = ceil ((count _corners) * ([LAY_UNITS_LIP, LAY_UNITS_LAY] select ((_t get "phase") isEqualTo "corners")));
            if (_used > 0 && { _used + _need > _budget }) exitWith { _going = false };
            _used = _used + _need;
            if ((_t get "phase") isEqualTo "catch") exitWith {
                private _lip = [_corners, _o] call agh_fnc_layLip;
                if (_lip >= 0) then {
                    _t set ["caught", true];
                    _profile resize ((_at select _lip) + 1);
                };
                _t set ["simple", []];
                if (_lip < 0 && { _t get "mustCatch" }) exitWith { _t set ["phase", "done"] };
                private _near = _t get "near";
                private _first = _t get "first";
                if (_near <= _first) exitWith { _t set ["phase", "corners"] };
                _t set ["tail", _profile];
                _t set ["profile", []];
                _t set ["part", [_first, _profile select 0, (ceil ((_near - _first) / (_o get "spacing"))) max 1, -1]];
                _t set ["phase", "stretch"];
            };
            _corners = [_corners, _o get "standDepth", _o get "bridge"] call agh_fnc_layTaut;
            reverse _corners;
            ([_corners, _o get "length"] call agh_fnc_layLength) params ["_laid", "_spare"];
            _t set ["laid", _laid];
            _t set ["spare", _spare];
            _t set ["climbs", [_laid] call agh_fnc_layClimbs];
            _t set ["parts", []];
            _t set ["phase", "faces"];
        };
        case "faces": {
            private _laid = _t get "laid";
            private _climbs = _t get "climbs";
            private _parts = _t get "parts";
            if (count _parts >= count _climbs) exitWith {
                _t set ["result", [_laid apply { [_ox + _ux * (_x select 0), _oy + _uy * (_x select 0), _x select 1] }, _t get "spare", _parts]];
                _t set ["phase", "done"];
            };
            (_climbs select (count _parts)) params ["_i", "_j"];
            (_laid select _i) params ["", "_ih"];
            (_laid select _j) params ["", "_jh"];
            // The face is on the hook's side of a part that hangs down from the hook, on the thrower's of one that goes
            // down the far side of something.
            private _in = [-1, 1] select (_ih > _jh);
            private _facing = [];
            {
                private _h = (_ih min _jh) + abs (_ih - _jh) * _x;
                // Where the rope is at that height.
                private _q = _i + 1;
                while { _q < _j && { (((_laid select _q) select 1) > _h) isEqualTo (_ih > _h) } } do { _q = _q + 1 };
                (_laid select (_q - 1)) params ["_as", "_ah"];
                (_laid select _q) params ["_bs", "_bh"];
                private _s = _as + (_bs - _as) * ([0, (_h - _ah) / (_bh - _ah)] select (abs (_bh - _ah) > 0.001));
                _from = [_ox + _ux * (_s - _in * 0.3), _oy + _uy * (_s - _in * 0.3), _h];
                _to = [_ox + _ux * (_s + _in * 0.8), _oy + _uy * (_s + _in * 0.8), _h];
                LAY_RAY(_hit,_from,_to);
                _rays = _rays + 1;
                _used = _used + 1;
                if (_hit isNotEqualTo [] && { abs ((_hit select 1) select 2) < 0.7 }) exitWith { _facing = _hit select 1 };
                // Half way up first; last just under the top, where a part that hangs free of everything below it leaves
                // the edge of a balcony or a roof.
            } forEach [0.5, 0.25, 0.75, 0.9, 1 - 0.1 / abs (_ih - _jh), 1 - 0.04 / abs (_ih - _jh)];
            private _found = _facing isNotEqualTo [];
            if (!_found) then { _facing = [-_in * _ux, -_in * _uy, 0] };
            _parts pushBack [_i, _j, (((_facing select 0) atan2 (_facing select 1)) + 360) mod 360, _found];
        };
        default { _going = false };
    };
};
_t set ["rays", (_t get "rays") + _rays];
_used
